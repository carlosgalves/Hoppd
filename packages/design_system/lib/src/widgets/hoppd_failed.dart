import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_button.dart';
import 'package:design_system/src/widgets/hoppd_empty_glass.dart';
import 'package:flutter/material.dart';

/// Looks like nothing to show, with what happened, Try again, and a reference
/// for unexpected errors.
class HoppdFailed extends StatelessWidget {
  const new({
    required this.title,
    required this.message,
    required this.tryAgainLabel,
    required this.onTryAgain,
    this.reference,
    this.extraActionLabel,
    this.onExtraAction,
    super.key,
  });

  final String title;
  final String message;
  final String tryAgainLabel;
  final VoidCallback onTryAgain;
  final String? reference;
  final String? extraActionLabel;
  final VoidCallback? onExtraAction;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);
    final body = reference == null ? message : '$message $reference';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HoppdEmptyGlass(),
        SizedBox(height: spacing.space24),
        Text(title, style: typography.sectionTitle),
        SizedBox(height: spacing.space8),
        Text(body, style: typography.body.copyWith(color: colors.textMuted)),
        SizedBox(height: spacing.space24),
        HoppdSecondButton(
          label: tryAgainLabel,
          onPressed: onTryAgain,
          expand: false,
        ),
        if (extraActionLabel != null && onExtraAction != null) ...[
          SizedBox(height: spacing.space12),
          HoppdSecondButton(
            label: extraActionLabel!,
            onPressed: onExtraAction,
            expand: false,
          ),
        ],
      ],
    );
  }
}
