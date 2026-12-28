import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_star.dart';
import 'package:flutter/material.dart';

/// One star and an overall average with two decimals.
class HoppdAverage extends StatelessWidget {
  const new({
    required this.scoreText,
    required this.semanticLabel,
    this.large = false,
    super.key,
  });

  final String scoreText;
  final String semanticLabel;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);
    final starSize = large ? spacing.averageStar : spacing.smallStar;
    final textStyle = (large ? typography.screenTitle : typography.bodyStrong)
        .copyWith(
          color: colors.text,
          fontFeatures: HoppdTypography.tabularFigures,
        );

    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            HoppdStar(fill: HoppdStarFill.full, size: starSize),
            SizedBox(width: spacing.space8),
            Text(scoreText, style: textStyle),
          ],
        ),
      ),
    );
  }
}
