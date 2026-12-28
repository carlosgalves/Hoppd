import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:flutter/material.dart';

/// Shared card chrome: divider border, 12 px corners, optional chosen state.
class HoppdCardSurface extends StatelessWidget {
  const new({required this.child, this.isChosen = false, super.key});

  final Widget child;
  final bool isChosen;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isChosen ? colors.surface : colors.background,
        borderRadius: BorderRadius.circular(spacing.cornerControl),
        border: Border.all(
          color: isChosen ? colors.outline : colors.divider,
          width: isChosen ? 2 : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(spacing.cornerControl),
        child: child,
      ),
    );
  }
}
