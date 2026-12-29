import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_stars.dart';
import 'package:flutter/material.dart';

/// A vessel, its average and its counts.
class HoppdVesselAverage extends StatelessWidget {
  const new({
    required this.vessel,
    required this.countsText,
    required this.average,
    required this.averageText,
    required this.semanticLabel,
    super.key,
  });

  final String vessel;
  final String countsText;
  final double average;
  final String averageText;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);

    return Padding(
      padding: EdgeInsets.only(top: spacing.space8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(vessel, style: typography.bodyStrong),
                Text(
                  countsText,
                  style: typography.note.copyWith(color: colors.textMuted),
                ),
              ],
            ),
          ),
          HoppdStars(
            score: average,
            scoreText: averageText,
            semanticLabel: semanticLabel,
          ),
        ],
      ),
    );
  }
}
