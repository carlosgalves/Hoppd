import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:flutter/material.dart';

/// Shapes in the place of what is coming. They don't move.
class HoppdLoading extends StatelessWidget {
  const new({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);

    Widget bar({required double width, required double height}) {
      return Align(
        alignment: Alignment.centerLeft,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(spacing.cornerSmall),
          ),
          child: SizedBox(width: width, height: height),
        ),
      );
    }

    return Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            bar(width: 160, height: 16),
            SizedBox(height: spacing.space16),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(spacing.cornerControl),
                border: Border.all(color: colors.divider),
              ),
              child: SizedBox(height: spacing.space64 * 2),
            ),
            SizedBox(height: spacing.space12),
            bar(width: 220, height: 14),
            SizedBox(height: spacing.space8),
            bar(width: 140, height: 14),
          ],
        ),
      ),
    );
  }
}
