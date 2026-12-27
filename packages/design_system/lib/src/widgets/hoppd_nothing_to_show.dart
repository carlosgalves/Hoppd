import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_button.dart';
import 'package:design_system/src/widgets/hoppd_empty_glass.dart';
import 'package:flutter/material.dart';

/// An empty glass, what happened, and one button that helps.
class HoppdNothingToShow extends StatelessWidget {
  const new({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HoppdEmptyGlass(),
        SizedBox(height: spacing.space24),
        Text(title, style: typography.sectionTitle),
        SizedBox(height: spacing.space8),
        Text(message, style: typography.body.copyWith(color: colors.textMuted)),
        if (actionLabel != null && onAction != null) ...[
          SizedBox(height: spacing.space24),
          HoppdSecondButton(
            label: actionLabel!,
            onPressed: onAction,
            expand: false,
          ),
        ],
      ],
    );
  }
}
