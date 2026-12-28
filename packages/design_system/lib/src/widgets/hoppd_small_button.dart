import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_motion.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A 40 px button with an icon, and 48 px to touch.
class HoppdSmallButton extends StatefulWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  State<HoppdSmallButton> createState() => _HoppdSmallButtonState();
}

class _HoppdSmallButtonState extends State<HoppdSmallButton> {
  var _focused = false;
  var _pressed = false;

  bool get _enabled => widget.onPressed != null;

  void _activate() {
    if (_enabled) {
      widget.onPressed!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final motion = HoppdMotion.of(context);
    final typography = HoppdTypography.of(context);
    final iconSize = MediaQuery.textScalerOf(context)
        .scale(spacing.iconBesideNote);

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.label,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (focused) => setState(() => _focused = focused),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: _enabled
              ? (_) {
                  setState(() => _pressed = false);
                  _activate();
                }
              : null,
          onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Align(
                widthFactor: 1,
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: spacing.touchTarget,
                    minHeight: spacing.touchTarget,
                    maxWidth: constraints.maxWidth,
                  ),
                  child: HoppdFocusRing(
                    focused: _focused,
                    corner: spacing.cornerControl,
                    child: AnimatedContainer(
                      duration: motion.duration(context, motion.tap),
                      curve: motion.curve,
                      constraints: BoxConstraints(
                        minHeight: spacing.smallButtonHeight,
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: spacing.space12,
                        vertical: spacing.space8,
                      ),
                      decoration: BoxDecoration(
                        color: _pressed && _enabled
                            ? colors.surface
                            : colors.background,
                        borderRadius: BorderRadius.circular(
                          spacing.cornerControl,
                        ),
                        border: Border.all(color: colors.outline),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.icon != null) ...[
                            Icon(
                              widget.icon,
                              size: iconSize,
                              color: colors.text,
                            ),
                            SizedBox(width: spacing.space8),
                          ],
                          Flexible(
                            child: Text(widget.label, style: typography.label),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
