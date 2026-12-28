import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:flutter/material.dart';

/// A label that can't be pressed: `surface`, without a border.
class HoppdTag extends StatelessWidget {
  const new({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(spacing.cornerControl),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.space12,
          vertical: spacing.space8,
        ),
        child: Text(label, style: typography.label, softWrap: true),
      ),
    );
  }
}
