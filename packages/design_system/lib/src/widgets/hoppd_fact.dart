import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:flutter/material.dart';

/// A muted name above a strong value. A missing value is left out.
class HoppdFact extends StatelessWidget {
  const new({required this.name, this.value, this.leading, super.key});

  final String name;
  final String? value;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final shown = value?.trim();
    if (shown == null || shown.isEmpty) {
      return const SizedBox.shrink();
    }

    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: typography.note.copyWith(color: colors.textMuted)),
        SizedBox(height: spacing.space4),
        Row(
          children: [
            if (leading != null) ...[leading!, SizedBox(width: spacing.space8)],
            Expanded(child: Text(shown, style: typography.bodyStrong)),
          ],
        ),
      ],
    );
  }
}
