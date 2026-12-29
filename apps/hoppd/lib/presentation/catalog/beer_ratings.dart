import 'package:design_system/design_system.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hoppd/app/failure_messages.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/catalog/beer_bloc.dart';
import 'package:hoppd/presentation/catalog/beer_numbers.dart';

/// The averages of a beer: loading, empty, failed, or loaded with vessels.
class BeerRatings extends StatelessWidget {
  const new({required this.state, super.key});

  final BeerLoaded state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).toLanguageTag();
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final size = HoppdWindow.sizeOf(width);
    final wide =
        size == HoppdWindowSize.expanded || size == HoppdWindowSize.large;

    final section = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.beerRatings, style: typography.sectionTitle),
        SizedBox(height: spacing.space12),
        switch (state.ratingsStatus) {
          BeerRatingsStatus.loading => HoppdLoading(
            label: l10n.ratingAveragesLoading,
          ),
          BeerRatingsStatus.empty => HoppdRatingSummary(
            overall: 0,
            overallText: '',
            overallLabel: '',
            countsText: '',
            lines: const [],
            emptyTitle: l10n.ratingNoRatingsYet,
            emptyMessage: l10n.ratingBeFirstToRate,
          ),
          BeerRatingsStatus.failed => HoppdFailed(
            title: l10n.ratingAveragesFailedTitle,
            message: switch (state.ratingsFailure) {
              NoConnection() => l10n.ratingAveragesFailedMessage,
              final failure? => failureMessage(failure, l10n),
              null => l10n.ratingAveragesFailedMessage,
            },
            tryAgainLabel: l10n.commonTryAgain,
            onTryAgain: () =>
                context.read<BeerBloc>().add(const BeerRatingsRetried()),
            reference: state.ratingsFailure is Unexpected
                ? (state.ratingsFailure! as Unexpected).reference
                : null,
          ),
          BeerRatingsStatus.loaded => _LoadedRatings(
            state: state,
            language: language,
          ),
        },
      ],
    );

    if (!wide) return section;

    // In a wide window the averages stay on the left; the right waits for
    // reviews.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: section),
        const Expanded(child: SizedBox.shrink()),
      ],
    );
  }
}

class _LoadedRatings extends StatelessWidget {
  const new({required this.state, required this.language});

  final BeerLoaded state;
  final String language;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = HoppdSpacing.of(context);
    final scores = state.scores!;
    final overallText = formatAverage(scores.overall, language);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HoppdRatingSummary(
          overall: scores.overall,
          overallText: overallText,
          overallLabel: l10n.ratingOverallAverage(overallText),
          countsText: ratingCounts(
            l10n,
            ratingCount: scores.ratingsCount,
            peopleCount: scores.ratersCount,
          ),
          lines: [
            _line(l10n, l10n.ratingAroma, scores.aroma, language),
            _line(l10n, l10n.ratingTaste, scores.taste, language),
            _line(l10n, l10n.ratingAftertaste, scores.aftertaste, language),
          ],
        ),
        if (state.vesselScores.isNotEmpty) ...[
          SizedBox(height: spacing.space12),
          HoppdLink(
            label: state.vesselAveragesOpen
                ? l10n.ratingHideVesselAverages
                : l10n.ratingShowVesselAverages,
            onPressed: () =>
                context.read<BeerBloc>().add(const BeerVesselAveragesToggled()),
            corner: spacing.cornerSmall,
            child: Text(
              state.vesselAveragesOpen
                  ? l10n.ratingHideVesselAverages
                  : l10n.ratingShowVesselAverages,
              style: HoppdTypography.of(context).bodyStrong.copyWith(
                color: HoppdColors.of(context).link,
                decoration: TextDecoration.underline,
                decorationColor: HoppdColors.of(context).link,
              ),
            ),
          ),
          if (state.vesselAveragesOpen)
            for (final vessel in state.vesselScores)
              HoppdVesselAverage(
                vessel: _vesselName(vessel, state.vessels, language, l10n),
                countsText: ratingCounts(
                  l10n,
                  ratingCount: vessel.ratingsCount,
                  peopleCount: vessel.ratersCount,
                ),
                average: vessel.overall,
                averageText: formatAverage(vessel.overall, language),
                semanticLabel: l10n.ratingNamedAverage(
                  _vesselName(vessel, state.vessels, language, l10n),
                  formatAverage(vessel.overall, language),
                ),
              ),
        ],
      ],
    );
  }

  HoppdScoreLine _line(
    AppLocalizations l10n,
    String name,
    double score,
    String language,
  ) {
    final text = formatAverage(score, language);
    return HoppdScoreLine(
      name: name,
      score: score,
      scoreText: text,
      semanticLabel: l10n.ratingNamedAverage(name, text),
    );
  }
}

String _vesselName(
  VesselScores scores,
  List<Vessel> vessels,
  String language,
  AppLocalizations l10n,
) {
  final id = scores.vesselId;
  if (id == null) return l10n.ratingNotSpecified;
  for (final vessel in vessels) {
    if (vessel.id == id) return vessel.name(language);
  }
  return l10n.ratingNotSpecified;
}
