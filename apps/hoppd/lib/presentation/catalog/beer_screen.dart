import 'package:design_system/design_system.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hoppd/app/config.dart';
import 'package:hoppd/app/failure_messages.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/catalog/beer_bloc.dart';

/// One verified beer at `/beers/<id>` (UC-CAT-03).
class BeerScreen extends StatelessWidget {
  const new({required this.beerId, this.showClose = false, super.key});

  final String beerId;
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey(beerId),
      create: (context) =>
          BeerBloc(catalog: context.read<CatalogRepository>(), beerId: beerId)
            ..add(const BeerStarted()),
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
        child: BlocBuilder<BeerBloc, BeerState>(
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
                        onPressed: () => context.go('/'),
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
                      BeerLoaded(:final beer) => _LoadedBeer(beer: beer),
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

class _LoadedBeer extends StatelessWidget {
  const new({required this.beer});

  final CatalogBeerDetail beer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).toLanguageTag();
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);
    Config? config;
    try {
      config = context.read<Config>();
    } on ProviderNotFoundException {
      config = null;
    }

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
          child: HoppdPhoto(image: _imageFor(beer, config)),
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
    final abv = HoppdFact(name: l10n.beerAbv, value: _abvLabel(beer.abv));
    final ibu = beer.ibu == null
        ? null
        : HoppdFact(name: l10n.beerIbu, value: _ibuLabel(beer.ibu!));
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

String _abvLabel(double abv) {
  final text = abv == abv.roundToDouble()
      ? abv.toInt().toString()
      : abv.toString();
  return '$text%';
}

String _ibuLabel(double ibu) {
  return ibu == ibu.roundToDouble() ? ibu.toInt().toString() : ibu.toString();
}

ImageProvider? _imageFor(CatalogBeerDetail beer, Config? config) {
  final name = beer.imageName;
  if (name == null || config == null) return null;
  return NetworkImage(
    '${config.supabaseUrl}/storage/v1/object/public/catalog/beers/$name.webp',
  );
}
