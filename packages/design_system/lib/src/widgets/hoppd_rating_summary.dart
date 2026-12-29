import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_average.dart';
import 'package:design_system/src/widgets/hoppd_stars.dart';
import 'package:flutter/material.dart';

/// One named average in a rating summary.
class HoppdScoreLine extends StatelessWidget {
  const new({
    required this.name,
    required this.score,
    required this.scoreText,
    required this.semanticLabel,
    super.key,
  });

  final String name;
  final double score;
  final String scoreText;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);

    return Padding(
      padding: EdgeInsets.only(top: spacing.space8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              style: typography.body.copyWith(color: colors.textMuted),
            ),
          ),
          HoppdStars(
            score: score,
            scoreText: scoreText,
            semanticLabel: semanticLabel,
          ),
        ],
      ),
    );
  }
}

/// The four averages, and how many ratings they come from.
class HoppdRatingSummary extends StatelessWidget {
  const new({
    required this.overall,
    required this.overallText,
    required this.overallLabel,
    required this.countsText,
    required this.lines,
    this.emptyTitle,
    this.emptyMessage,
    super.key,
  });

  final double overall;
  final String overallText;
  final String overallLabel;
  final String countsText;
  final List<HoppdScoreLine> lines;
  final String? emptyTitle;
  final String? emptyMessage;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);

    if (emptyTitle != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emptyTitle!, style: typography.bodyStrong),
          if (emptyMessage != null) ...[
            SizedBox(height: spacing.space4),
            Text(
              emptyMessage!,
              style: typography.body.copyWith(color: colors.textMuted),
            ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              overallText,
              style: typography.screenTitle.copyWith(
                fontFeatures: HoppdTypography.tabularFigures,
              ),
            ),
            SizedBox(width: spacing.space12),
            HoppdStars(
              score: overall,
              scoreText: '',
              semanticLabel: overallLabel,
            ),
          ],
        ),
        SizedBox(height: spacing.space4),
        Text(
          countsText,
          style: typography.note.copyWith(color: colors.textMuted),
        ),
        ...lines,
      ],
    );
  }
}
