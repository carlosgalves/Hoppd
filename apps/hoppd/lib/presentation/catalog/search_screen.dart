import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:domain/accounts.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hoppd/app/config.dart';
import 'package:hoppd/app/failure_messages.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/catalog/beer_numbers.dart';
import 'package:hoppd/presentation/catalog/card_ratings.dart';
import 'package:hoppd/presentation/catalog/catalog_ratings.dart';
import 'package:hoppd/presentation/catalog/home_screen.dart';
import 'package:hoppd/presentation/catalog/search_bloc.dart';

/// Keeps one search for the results and for the beer opened beside them.
class SearchScope extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return BlocProvider(
      create: (context) => SearchBloc(
        catalog: context.read<CatalogRepository>(),
        views: context.read<CatalogViewStore>(),
        ratings: context.read<RatingRepository>(),
        accounts: context.read<AccountRepository>(),
      )..add(SearchStarted(isWide: _isWide(width))),
      child: child,
    );
  }
}

/// Search: verified beers and breweries by name (UC-CAT-01, 1f). It needs a
/// [SearchScope] above it.
class SearchScreen extends StatefulWidget {
  const new({this.besideOpenBeer = false, super.key});

  /// When a beer is open beside the results, they are one column of low cards.
  final bool besideOpenBeer;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final _text = TextEditingController(
    text: context.read<SearchBloc>().state.query,
  );
  bool? _wasWide;
  CatalogRatings? _ratings;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ratings = CatalogRatings.maybeOf(context);
    if (!identical(ratings, _ratings)) {
      _ratings?.removeListener(_refreshRatings);
      _ratings = ratings;
      _ratings?.addListener(_refreshRatings);
    }
    final isWide = _isWide(MediaQuery.sizeOf(context).width);
    // SearchStarted already carries the first width.
    if (_wasWide != null && _wasWide != isWide) {
      context.read<SearchBloc>().add(SearchWindowChanged(isWide: isWide));
    }
    _wasWide = isWide;
  }

  void _refreshRatings() {
    context.read<SearchBloc>().add(const SearchRatingsRefresh());
  }

  bool get _isShown => ModalRoute.of(context)?.isCurrent ?? true;

  @override
  void dispose() {
    _ratings?.removeListener(_refreshRatings);
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final l10n = AppLocalizations.of(context);

    final page = SafeArea(
      child: BlocListener<SearchBloc, SearchState>(
        listenWhen: (previous, current) =>
            current is SearchLoaded &&
            ((current.beerToOpen != null &&
                    (previous is! SearchLoaded ||
                        previous.beerToOpen != current.beerToOpen)) ||
                (current.breweryToOpen != null &&
                    (previous is! SearchLoaded ||
                        previous.breweryToOpen != current.breweryToOpen))),
        listener: (context, state) {
          // The results under an open beer hear the same search.
          if (!_isShown) return;
          final loaded = state as SearchLoaded;
          context.read<SearchBloc>().add(const SearchPlaceOpened());
          // Pushed, not gone to, so that they open over the results.
          final beerId = loaded.beerToOpen;
          if (beerId != null) {
            final address = '/beers/$beerId';
            // Beside an open beer, the new one takes its place, so that Close
            // still returns to the results.
            if (widget.besideOpenBeer) {
              context.replace(address);
            } else {
              unawaited(context.push(address));
            }
            return;
          }
          final breweryId = loaded.breweryToOpen;
          if (breweryId != null) {
            unawaited(context.push('/breweries/$breweryId'));
          }
        },
        child: Padding(
          padding: EdgeInsets.all(HoppdWindow.sideMargin(width)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HoppdSearchField(
                key: const Key('search-kept-state'),
                label: l10n.searchFieldLabel,
                clearLabel: l10n.searchClear,
                controller: _text,
                onChanged: (value) =>
                    context.read<SearchBloc>().add(SearchTextChanged(value)),
              ),
              SizedBox(height: HoppdSpacing.of(context).space16),
              Expanded(
                child: BlocConsumer<SearchBloc, SearchState>(
                  listenWhen: (previous, current) =>
                      previous.query != current.query,
                  // Typed beside an open beer: the results under it follow.
                  listener: (context, state) {
                    if (!_isShown) _text.text = state.query;
                  },
                  builder: (context, state) {
                    return switch (state) {
                      SearchBeforeTyping() => HoppdNothingToShow(
                        title: l10n.searchBeforeTitle,
                        message: l10n.searchBeforeMessage,
                      ),
                      SearchLoading() => HoppdLoading(
                        label: l10n.searchLoading,
                      ),
                      SearchNothingFound(:final query) => HoppdNothingToShow(
                        title: l10n.searchNothingTitle(query.trim()),
                        message: l10n.searchNothingMessage,
                      ),
                      SearchFailed(:final failure) => HoppdFailed(
                        title: l10n.searchFailedTitle,
                        message: failure is NoConnection
                            ? l10n.searchFailedMessage
                            : failureMessage(failure, l10n),
                        tryAgainLabel: l10n.commonTryAgain,
                        onTryAgain: () => context.read<SearchBloc>().add(
                          const SearchRetried(),
                        ),
                        reference: failure is Unexpected
                            ? failure.reference
                            : null,
                      ),
                      SearchLoaded() => _LoadedSearch(
                        state: state,
                        width: width,
                        besideOpenBeer: widget.besideOpenBeer,
                      ),
                    };
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // Nested beer and brewery pages sit above Search. Reading isCurrent
    // rebuilds this screen when it is shown again, so the tab title returns.
    // Beside an open beer, the title is the beer's.
    if (!widget.besideOpenBeer && (ModalRoute.of(context)?.isCurrent ?? true)) {
      return Title(
        title: l10n.navigationSearch,
        color: HoppdColors.of(context).text,
        child: page,
      );
    }
    return page;
  }
}

class _LoadedSearch extends StatelessWidget {
  const new({
    required this.state,
    required this.width,
    required this.besideOpenBeer,
  });

  final SearchLoaded state;
  final double width;
  final bool besideOpenBeer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final spacing = HoppdSpacing.of(context);
    Config? config;
    try {
      config = context.read<Config>();
    } on ProviderNotFoundException {
      config = null;
    }

    final showBreweries =
        state.kind != CatalogSearchKind.beers && state.breweryCount > 0;
    final showBeers =
        state.kind != CatalogSearchKind.breweries && state.beerCount > 0;
    final breweries = state.kind == CatalogSearchKind.all
        ? state.previewBreweries
        : state.breweries;

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 400) {
          context.read<SearchBloc>().add(const SearchMoreAsked());
        }
        return false;
      },
      child: CustomScrollView(
        key: const PageStorageKey('search-results'),
        slivers: [
          SliverToBoxAdapter(
            child: _KindChoices(state: state, l10n: l10n),
          ),
          if (showBreweries) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: spacing.space16),
                child: Text(
                  l10n.searchBreweriesHeading,
                  style: HoppdTypography.of(context).sectionTitle,
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.only(top: spacing.space12),
              sliver: SliverList.separated(
                itemCount: breweries.length,
                separatorBuilder: (_, _) => SizedBox(height: spacing.space12),
                itemBuilder: (context, index) {
                  final brewery = breweries[index];
                  return HoppdBreweryCard(
                    key: Key('brewery-${brewery.id}'),
                    name: brewery.displayName,
                    country: brewery.countryName(language),
                    countryCode: brewery.countryCode.toLowerCase(),
                    beerCount: l10n.searchBeerCount(brewery.beerCount),
                    image: _breweryImage(brewery, config),
                    onPressed: () => context.read<SearchBloc>().add(
                      SearchBreweryChosen(brewery.id),
                    ),
                  );
                },
              ),
            ),
            if (state.kind == CatalogSearchKind.all &&
                state.breweryCount > catalogSearchBreweryPreview)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: spacing.space12),
                  child: HoppdLink(
                    label: l10n.searchSeeAllBreweries(state.breweryCount),
                    onPressed: () => context.read<SearchBloc>().add(
                      const SearchKindChosen(CatalogSearchKind.breweries),
                    ),
                    corner: spacing.cornerControl,
                    child: Text(
                      l10n.searchSeeAllBreweries(state.breweryCount),
                      style: HoppdTypography.of(context).bodyStrong,
                    ),
                  ),
                ),
              ),
          ],
          if (showBeers) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: spacing.space16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.searchBeersHeading,
                        style: HoppdTypography.of(context).sectionTitle,
                      ),
                    ),
                    HoppdIconButton(
                      icon: state.view == CatalogView.grid
                          ? Icons.view_agenda_outlined
                          : Icons.grid_view,
                      label: state.view == CatalogView.grid
                          ? l10n.homeShowAsList
                          : l10n.homeShowAsGrid,
                      onPressed: () => context.read<SearchBloc>().add(
                        const SearchViewToggled(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.only(top: spacing.space12),
              sliver: _SearchBeerSliver(
                beers: state.beers,
                scores: state.scores,
                ownOverall: state.ownOverall,
                view: state.view,
                width: width,
                language: language,
                config: config,
                underAll: state.kind == CatalogSearchKind.all,
                besideOpenBeer: besideOpenBeer,
              ),
            ),
          ],
          if (state.isLoadingMore)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: spacing.space16),
                child: HoppdLoading(label: l10n.searchLoading),
              ),
            ),
          if (state.loadMoreFailure != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: spacing.space16),
                child: HoppdFailed(
                  title: l10n.searchFailedTitle,
                  message: l10n.searchLoadMoreFailed,
                  tryAgainLabel: l10n.commonTryAgain,
                  onTryAgain: () =>
                      context.read<SearchBloc>().add(const SearchRetried()),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _KindChoices extends StatelessWidget {
  const new({required this.state, required this.l10n});

  final SearchLoaded state;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final spacing = HoppdSpacing.of(context);
    return Wrap(
      spacing: spacing.space8,
      runSpacing: spacing.space8,
      children: [
        HoppdChoice(
          label: l10n.searchAll,
          isChosen: state.kind == CatalogSearchKind.all,
          onPressed: () => context.read<SearchBloc>().add(
            const SearchKindChosen(CatalogSearchKind.all),
          ),
        ),
        if (state.beerCount > 0)
          HoppdChoice(
            label: l10n.searchBeers(state.beerCount),
            isChosen: state.kind == CatalogSearchKind.beers,
            onPressed: () => context.read<SearchBloc>().add(
              const SearchKindChosen(CatalogSearchKind.beers),
            ),
          ),
        if (state.breweryCount > 0)
          HoppdChoice(
            label: l10n.searchBreweries(state.breweryCount),
            isChosen: state.kind == CatalogSearchKind.breweries,
            onPressed: () => context.read<SearchBloc>().add(
              const SearchKindChosen(CatalogSearchKind.breweries),
            ),
          ),
      ],
    );
  }
}

class _SearchBeerSliver extends StatelessWidget {
  const new({
    required this.beers,
    required this.scores,
    required this.ownOverall,
    required this.view,
    required this.width,
    required this.language,
    required this.config,
    required this.underAll,
    required this.besideOpenBeer,
  });

  final List<CatalogBeer> beers;
  final Map<String, BeerScores> scores;
  final Map<String, double> ownOverall;
  final CatalogView view;
  final double width;
  final String language;
  final Config? config;
  final bool underAll;
  final bool besideOpenBeer;

  @override
  Widget build(BuildContext context) {
    final columns = besideOpenBeer
        ? 1
        : searchColumnCount(
            width: width,
            view: view,
            textScale: MediaQuery.textScalerOf(context).scale(1),
            underAll: underAll,
          );
    final form = besideOpenBeer
        ? HoppdBeerCardForm.low
        : homeCardForm(width: width, view: view);
    final spacing = HoppdSpacing.of(context);

    Widget card(CatalogBeer beer) {
      final ratings = cardRatings(
        l10n: AppLocalizations.of(context),
        language: language,
        scores: scores[beer.id],
        ownOverall: ownOverall[beer.id],
      );
      return HoppdBeerCard(
        key: Key('beer-${beer.id}'),
        name: beer.displayName,
        brewery: beer.breweryName,
        style: beer.styleNameEnglish == null
            ? null
            : beer.classification(language),
        family: beer.classification(language),
        abv: formatAbv(beer.abv, language),
        countryCode: beer.countryCode.toLowerCase(),
        country: beer.countryName(language),
        image: _beerImage(beer, config),
        form: form,
        everyoneLabel: ratings == null
            ? null
            : AppLocalizations.of(context).ratingEveryone,
        everyoneText: ratings?.everyoneText,
        everyoneSemanticLabel: ratings?.everyoneSemanticLabel,
        youLabel: ratings?.youText == null
            ? null
            : AppLocalizations.of(context).ratingYou,
        youText: ratings?.youText,
        youSemanticLabel: ratings?.youSemanticLabel,
        onPressed: () =>
            context.read<SearchBloc>().add(SearchBeerChosen(beer.id)),
      );
    }

    if (columns == 1) {
      return SliverList.separated(
        itemCount: beers.length,
        separatorBuilder: (_, _) => SizedBox(height: spacing.space12),
        itemBuilder: (context, index) => card(beers[index]),
      );
    }

    final rows = (beers.length / columns).ceil();
    return SliverList.separated(
      itemCount: rows,
      separatorBuilder: (_, _) => SizedBox(height: spacing.space12),
      itemBuilder: (context, row) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var column = 0; column < columns; column++) ...[
              if (column > 0) SizedBox(width: spacing.space12),
              Expanded(
                child: row * columns + column < beers.length
                    ? card(beers[row * columns + column])
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// How many columns Search uses for the list or the grid.
int searchColumnCount({
  required double width,
  required CatalogView view,
  required double textScale,
  required bool underAll,
}) {
  if (underAll &&
      view == CatalogView.grid &&
      HoppdWindow.sizeOf(width) == HoppdWindowSize.large) {
    return 5;
  }
  return homeColumnCount(width: width, view: view, textScale: textScale);
}

bool _isWide(double width) {
  final size = HoppdWindow.sizeOf(width);
  return size == HoppdWindowSize.expanded || size == HoppdWindowSize.large;
}

ImageProvider? _beerImage(CatalogBeer beer, Config? config) {
  final name = beer.imageName;
  if (name == null || config == null) return null;
  return NetworkImage(
    '${config.supabaseUrl}/storage/v1/object/public/catalog/beers/$name.webp',
  );
}

ImageProvider? _breweryImage(CatalogBrewery brewery, Config? config) {
  final name = brewery.imageName;
  if (name == null || config == null) return null;
  return NetworkImage(
    '${config.supabaseUrl}/storage/v1/object/public/catalog/breweries/$name.webp',
  );
}
