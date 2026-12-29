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
import 'package:hoppd/presentation/catalog/home_bloc.dart';
import 'package:hoppd/presentation/start/account_session_actions.dart';

/// Home: every verified beer, by name (UC-CAT-01).
class HomeScreen extends StatelessWidget {
  const new({this.besideOpenBeer = false, super.key});

  /// When a beer is open beside Home, the list is one column of low cards.
  final bool besideOpenBeer;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return BlocProvider(
      create: (context) => HomeBloc(
        catalog: context.read<CatalogRepository>(),
        views: context.read<CatalogViewStore>(),
        ratings: context.read<RatingRepository>(),
        accounts: context.read<AccountRepository>(),
      )..add(HomeStarted(isWide: _isWide(width))),
      child: _HomeView(besideOpenBeer: besideOpenBeer),
    );
  }
}

class _HomeView extends StatefulWidget {
  const new({required this.besideOpenBeer});

  final bool besideOpenBeer;

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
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
    if (_wasWide == isWide) return;
    _wasWide = isWide;
    context.read<HomeBloc>().add(HomeWindowChanged(isWide: isWide));
  }

  void _refreshRatings() {
    context.read<HomeBloc>().add(const HomeRatingsRefresh());
  }

  @override
  void dispose() {
    _ratings?.removeListener(_refreshRatings);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final l10n = AppLocalizations.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final layoutWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : width;
        return Title(
          // Beside an open beer, the tab has the beer's title.
          title: widget.besideOpenBeer ? l10n.beerTitle : l10n.navigationHome,
          color: HoppdColors.of(context).text,
          child: SafeArea(
            child: BlocListener<HomeBloc, HomeState>(
              listenWhen: (previous, current) =>
                  current is HomeLoaded &&
                  current.beerToOpen != null &&
                  (previous is! HomeLoaded ||
                      previous.beerToOpen != current.beerToOpen),
              listener: (context, state) {
                final id = (state as HomeLoaded).beerToOpen;
                if (id == null) return;
                context.read<HomeBloc>().add(const HomeBeerOpened());
                context.go('/beers/$id');
              },
              child: BlocBuilder<HomeBloc, HomeState>(
                builder: (context, state) {
                  return Padding(
                    padding: EdgeInsets.all(HoppdWindow.sideMargin(width)),
                    child: switch (state) {
                      HomeLoading() => HoppdLoading(label: l10n.homeLoading),
                      HomeEmpty() => _EmptyHome(l10n: l10n),
                      HomeFailed(:final failure) => HoppdFailed(
                        title: l10n.homeFailedTitle,
                        message: failure is NoConnection
                            ? l10n.homeFailedMessage
                            : failureMessage(failure, l10n),
                        tryAgainLabel: l10n.commonTryAgain,
                        onTryAgain: () =>
                            context.read<HomeBloc>().add(const HomeRetried()),
                        reference: failure is Unexpected
                            ? failure.reference
                            : null,
                      ),
                      HomeLoaded() => _LoadedHome(
                        state: state,
                        width: layoutWidth,
                        besideOpenBeer: widget.besideOpenBeer,
                      ),
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyHome extends StatelessWidget {
  const new({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const PageStorageKey('home-beers'),
      children: [
        HoppdNothingToShow(
          title: l10n.homeEmptyTitle,
          message: l10n.homeEmptyMessage,
        ),
        const AccountSessionActions(),
      ],
    );
  }
}

class _LoadedHome extends StatelessWidget {
  const new({
    required this.state,
    required this.width,
    required this.besideOpenBeer,
  });

  final HomeLoaded state;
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

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 400 && state.hasMore) {
          context.read<HomeBloc>().add(const HomeMoreAsked());
        }
        return false;
      },
      child: CustomScrollView(
        key: const PageStorageKey('home-beers'),
        slivers: [
          SliverToBoxAdapter(
            child: _HomeHeading(state: state, l10n: l10n),
          ),
          SliverPadding(
            padding: EdgeInsets.only(top: spacing.space16),
            sliver: _BeerSliver(
              beers: state.beers,
              scores: state.scores,
              ownOverall: state.ownOverall,
              view: besideOpenBeer ? CatalogView.list : state.view,
              width: width,
              language: language,
              config: config,
              besideOpenBeer: besideOpenBeer,
            ),
          ),
          if (state.isLoadingMore)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: spacing.space16),
                child: HoppdLoading(label: l10n.homeLoading),
              ),
            ),
          if (state.loadMoreFailure != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: spacing.space16),
                child: HoppdFailed(
                  title: l10n.homeFailedTitle,
                  message: l10n.homeLoadMoreFailed,
                  tryAgainLabel: l10n.commonTryAgain,
                  onTryAgain: () =>
                      context.read<HomeBloc>().add(const HomeRetried()),
                ),
              ),
            ),
          const SliverToBoxAdapter(child: AccountSessionActions()),
        ],
      ),
    );
  }
}

class _HomeHeading extends StatelessWidget {
  const new({required this.state, required this.l10n});

  final HomeLoaded state;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final typography = HoppdTypography.of(context);
    final showingGrid = state.view == CatalogView.grid;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.homeAllBeers, style: typography.sectionTitle),
              Text(
                l10n.homeBeerCount(state.totalCount),
                style: typography.note,
              ),
            ],
          ),
        ),
        HoppdIconButton(
          icon: showingGrid ? Icons.view_agenda_outlined : Icons.grid_view,
          label: showingGrid ? l10n.homeShowAsList : l10n.homeShowAsGrid,
          onPressed: () =>
              context.read<HomeBloc>().add(const HomeViewToggled()),
        ),
      ],
    );
  }
}

class _BeerSliver extends StatelessWidget {
  const new({
    required this.beers,
    required this.scores,
    required this.ownOverall,
    required this.view,
    required this.width,
    required this.language,
    required this.config,
    required this.besideOpenBeer,
  });

  final List<CatalogBeer> beers;
  final Map<String, BeerScores> scores;
  final Map<String, double> ownOverall;
  final CatalogView view;
  final double width;
  final String language;
  final Config? config;
  final bool besideOpenBeer;

  @override
  Widget build(BuildContext context) {
    final columns = besideOpenBeer
        ? 1
        : homeColumnCount(
            width: width,
            view: view,
            textScale: MediaQuery.textScalerOf(context).scale(1),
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
        image: _imageFor(beer, config),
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
        onPressed: () => context.read<HomeBloc>().add(HomeBeerChosen(beer.id)),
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

/// How many columns Home uses for the list or the grid.
int homeColumnCount({
  required double width,
  required CatalogView view,
  required double textScale,
}) {
  final size = HoppdWindow.sizeOf(width);
  if (view == CatalogView.list) {
    return size == HoppdWindowSize.medium ? 2 : 1;
  }
  if (size == HoppdWindowSize.compact && textScale >= 1.5) {
    return 1;
  }
  return switch (size) {
    HoppdWindowSize.compact => 2,
    HoppdWindowSize.medium => 3,
    HoppdWindowSize.expanded => 3,
    HoppdWindowSize.large => 4,
  };
}

/// The beer card form for the current window and view.
HoppdBeerCardForm homeCardForm({
  required double width,
  required CatalogView view,
}) {
  if (view == CatalogView.list) return HoppdBeerCardForm.low;
  return HoppdWindow.sizeOf(width) == HoppdWindowSize.compact
      ? HoppdBeerCardForm.small
      : HoppdBeerCardForm.tall;
}

bool _isWide(double width) {
  final size = HoppdWindow.sizeOf(width);
  return size == HoppdWindowSize.expanded || size == HoppdWindowSize.large;
}

ImageProvider? _imageFor(CatalogBeer beer, Config? config) {
  final name = beer.imageName;
  if (name == null || config == null) return null;
  return NetworkImage(
    '${config.supabaseUrl}/storage/v1/object/public/catalog/beers/$name.webp',
  );
}
