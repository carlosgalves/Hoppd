import 'package:design_system/design_system.dart';
import 'package:domain/accounts.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hoppd/app/after_sign_in.dart';
import 'package:hoppd/app/failure_messages.dart';
import 'package:hoppd/app/rate_beer.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/catalog/beer_bloc.dart';
import 'package:hoppd/presentation/catalog/beer_image.dart';
import 'package:hoppd/presentation/catalog/beer_numbers.dart';
import 'package:hoppd/presentation/catalog/beer_ratings.dart';
import 'package:hoppd/presentation/catalog/catalog_ratings.dart';

/// One verified beer at `/beers/<id>` (UC-CAT-03).
class BeerScreen extends StatelessWidget {
  const new({
    required this.beerId,
    this.showClose = false,
    this.rateWhenLoaded = false,
    super.key,
  });

  final String beerId;
  final bool showClose;

  /// They chose to rate it before signing in (R-ACC-19).
  final bool rateWhenLoaded;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey(beerId),
      create: (context) => BeerBloc(
        catalog: context.read<CatalogRepository>(),
        ratings: context.read<RatingRepository>(),
        accounts: context.read<AccountRepository>(),
        beerId: beerId,
        rateWhenLoaded: rateWhenLoaded,
      )..add(const BeerStarted()),
      child: _BeerView(showClose: showClose),
    );
  }
}

class _BeerView extends StatelessWidget {
  const new({required this.showClose});

  final bool showClose;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final l10n = AppLocalizations.of(context);

    return Title(
      title: l10n.beerTitle,
      color: HoppdColors.of(context).text,
      child: SafeArea(
        child: BlocConsumer<BeerBloc, BeerState>(
          listenWhen: (_, current) =>
              current is BeerLoaded && current.prompt != BeerPrompt.none,
          listener: (context, state) =>
              _openPrompt(context, state as BeerLoaded),
          builder: (context, state) {
            return Padding(
              padding: EdgeInsets.all(HoppdWindow.sideMargin(width)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showClose)
                    Align(
                      alignment: Alignment.centerRight,
                      child: HoppdIconButton(
                        icon: Icons.close,
                        label: l10n.beerClose,
                        // Home or Search, whichever is under the beer.
                        onPressed: () => context.pop(),
                      ),
                    ),
                  Expanded(
                    child: switch (state) {
                      BeerLoading() => HoppdLoading(label: l10n.beerLoading),
                      BeerFailed(:final failure) => HoppdFailed(
                        title: l10n.beerFailedTitle,
                        message: failure is NoConnection
                            ? l10n.beerFailedMessage
                            : failureMessage(failure, l10n),
                        tryAgainLabel: l10n.commonTryAgain,
                        onTryAgain: () =>
                            context.read<BeerBloc>().add(const BeerRetried()),
                        reference: failure is Unexpected
                            ? failure.reference
                            : null,
                      ),
                      BeerNotAvailable() => HoppdNothingToShow(
                        title: l10n.beerNotAvailableTitle,
                        message: l10n.beerNotAvailableMessage,
                        actionLabel: l10n.beerSearchBeers,
                        onAction: () => context.go('/search'),
                      ),
                      BeerLoaded() => _LoadedBeer(state: state),
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

Future<void> _openPrompt(BuildContext context, BeerLoaded state) async {
  final bloc = context.read<BeerBloc>()..add(const BeerPromptShown());
  switch (state.prompt) {
    case BeerPrompt.none:
      return;
    case BeerPrompt.signIn:
      context.go(signInToRate(from: '/beers/${state.beer.id}'));
    case BeerPrompt.rate:
      final outcome = await openRateBeer(context, state.beer);
      if (bloc.isClosed) return;
      switch (outcome) {
        case RateBeerOutcome.left:
          return;
        case RateBeerOutcome.saved:
          bloc.add(const BeerRated());
          CatalogRatings.maybeOf(context)?.changed();
        case RateBeerOutcome.beerNotAvailable:
          bloc.add(const BeerRetried());
      }
  }
}

class _LoadedBeer extends StatelessWidget {
  const new({required this.state});

  final BeerLoaded state;

  @override
  Widget build(BuildContext context) {
    final beer = state.beer;
    final hasOwnRating = state.hasOwnRating;
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).toLanguageTag();
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);
    final style = beer.styleName(language);
    final classification = style == null
        ? beer.familyName(language)
        : '${beer.familyName(language)} / $style';
    final description = beer.description(language);
    final original = beer.originalName;

    return ListView(
      children: [
        SizedBox(
          height: 240,
          child: HoppdPhoto(image: beerImage(context, beer.imageName)),
        ),
        SizedBox(height: spacing.space24),
        Text(beer.displayName, style: typography.screenTitle),
        if (original != null && original.isNotEmpty) ...[
          SizedBox(height: spacing.space8),
          Text(
            original,
            style: typography.body.copyWith(color: colors.textMuted),
          ),
        ],
        SizedBox(height: spacing.space12),
        Text(_breweryLine(beer, l10n), style: typography.body),
        SizedBox(height: spacing.space8),
        Text(classification, style: typography.body),
        SizedBox(height: spacing.space24),
        Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: HoppdMainButton(
              label: hasOwnRating ? l10n.beerRateAgain : l10n.beerRate,
              onPressed: () =>
                  context.read<BeerBloc>().add(const BeerRateChosen()),
            ),
          ),
        ),
        SizedBox(height: spacing.space24),
        _BeerFacts(beer: beer, language: language),
        if (beer.vessels.isNotEmpty) ...[
          SizedBox(height: spacing.space24),
          Text(l10n.beerVessels, style: typography.sectionTitle),
          SizedBox(height: spacing.space12),
          Wrap(
            spacing: spacing.space8,
            runSpacing: spacing.space8,
            children: [
              for (final vessel in beer.vessels)
                HoppdTag(label: vessel.name(language)),
            ],
          ),
        ],
        if (beer.propertyTags.isNotEmpty) ...[
          SizedBox(height: spacing.space24),
          Text(l10n.beerTags, style: typography.sectionTitle),
          SizedBox(height: spacing.space12),
          Wrap(
            spacing: spacing.space8,
            runSpacing: spacing.space8,
            children: [
              for (final tag in beer.propertyTags)
                HoppdTag(label: tag.name(language)),
            ],
          ),
        ],
        if (description != null) ...[
          SizedBox(height: spacing.space24),
          Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Text(description, style: typography.body),
            ),
          ),
        ],
        SizedBox(height: spacing.space24),
        BeerRatings(state: state),
      ],
    );
  }
}

class _BeerFacts extends StatelessWidget {
  const new({required this.beer, required this.language});

  final CatalogBeerDetail beer;
  final String language;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final abv = HoppdFact(
      name: l10n.beerAbv,
      value: formatAbv(beer.abv, language),
    );
    final ibu = beer.ibu == null
        ? null
        : HoppdFact(name: l10n.beerIbu, value: formatIbu(beer.ibu!, language));
    final country = HoppdFact(
      name: l10n.beerCountry,
      value: beer.countryName(language),
      leading: HoppdFlag(countryCode: beer.countryCode),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(spacing.cornerControl),
      ),
      child: Padding(
        padding: EdgeInsets.all(spacing.space16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // A flag and a country name such as Portugal need more than a
            // third of a 320 px window (NFR-31).
            final stackCountry = constraints.maxWidth < 280;
            if (stackCountry) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: abv),
                      if (ibu != null) Expanded(child: ibu),
                    ],
                  ),
                  SizedBox(height: spacing.space16),
                  country,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: abv),
                if (ibu != null) Expanded(child: ibu),
                Expanded(child: country),
              ],
            );
          },
        ),
      ),
    );
  }
}

String _breweryLine(CatalogBeerDetail beer, AppLocalizations l10n) {
  if (beer.collaborators.isEmpty) return beer.brewery.displayName;
  final others = beer.collaborators
      .map((brewery) => brewery.displayName)
      .join(', ');
  return l10n.beerBrewedWith(beer.brewery.displayName, others);
}
