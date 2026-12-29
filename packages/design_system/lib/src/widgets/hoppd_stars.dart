import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_star.dart';
import 'package:flutter/material.dart';

/// Five small stars that show a score, with the exact number beside them.
class HoppdStars extends StatelessWidget {
  const new({
    required this.score,
    required this.scoreText,
    required this.semanticLabel,
    super.key,
  });

  final double score;
  final String scoreText;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);

    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 5; i++) ...[
              if (i > 0) SizedBox(width: spacing.space4),
              HoppdStar(
                fill: hoppdStarFill(index: i, score: score),
                size: spacing.smallStar,
              ),
            ],
            if (scoreText.isNotEmpty) ...[
              SizedBox(width: spacing.space8),
              Text(
                scoreText,
                style: typography.bodyStrong.copyWith(
                  fontFeatures: HoppdTypography.tabularFigures,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
