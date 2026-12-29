import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_link.dart';
import 'package:design_system/src/widgets/hoppd_stars.dart';
import 'package:flutter/material.dart';

/// One of the User's ratings: overall score, date, vessel and the three scores.
class HoppdOwnRating extends StatelessWidget {
  const new({
    required this.overall,
    required this.overallText,
    required this.overallLabel,
    required this.whenText,
    required this.scoresText,
    required this.editLabel,
    this.vesselText,
    this.onEdit,
    super.key,
  });

  final double overall;
  final String overallText;
  final String overallLabel;
  final String whenText;
  final String? vesselText;
  final String scoresText;
  final String editLabel;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);
    final when = vesselText == null ? whenText : '$whenText, $vesselText';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              overallText,
              style: typography.bodyStrong.copyWith(
                fontFeatures: HoppdTypography.tabularFigures,
              ),
            ),
            SizedBox(width: spacing.space8),
            HoppdStars(
              score: overall,
              scoreText: '',
              semanticLabel: overallLabel,
            ),
            const Spacer(),
            HoppdLink(
              label: editLabel,
              onPressed: onEdit,
              corner: spacing.cornerSmall,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: spacing.space8,
                  vertical: spacing.space12,
                ),
                child: Text(
                  editLabel,
                  style: typography.bodyStrong.copyWith(
                    color: colors.link,
                    decoration: TextDecoration.underline,
                    decorationColor: colors.link,
                  ),
                ),
              ),
            ),
          ],
        ),
        Text(when, style: typography.note.copyWith(color: colors.textMuted)),
        SizedBox(height: spacing.space4),
        Text(
          scoresText,
          style: typography.note.copyWith(color: colors.textMuted),
        ),
      ],
    );
  }
}
