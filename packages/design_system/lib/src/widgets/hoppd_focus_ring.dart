import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:flutter/material.dart';

/// A 2 px `link` ring, 4 px outside the control, when it has keyboard focus.
class HoppdFocusRing extends StatelessWidget {
  const new({
    required this.focused,
    required this.corner,
    required this.child,
    super.key,
  });

  final bool focused;
  final double corner;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final outset = spacing.focusRingGap + spacing.focusRingWidth;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (focused)
          Positioned(
            left: -outset,
            top: -outset,
            right: -outset,
            bottom: -outset,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    spacing.focusRingCorner(corner),
                  ),
                  border: Border.all(
                    color: colors.link,
                    width: spacing.focusRingWidth,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
