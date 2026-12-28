import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_motion.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One option in a filter. Chosen: tick. In use: a cross to remove it.
class HoppdChoice extends StatefulWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.isChosen = false,
    this.isInUse = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isChosen;
  final bool isInUse;

  @override
  State<HoppdChoice> createState() => _HoppdChoiceState();
}

class _HoppdChoiceState extends State<HoppdChoice> {
  var _focused = false;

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
    final selected = widget.isChosen || widget.isInUse;
    final fill = widget.isChosen
        ? colors.primary
        : widget.isInUse
        ? colors.surface
        : colors.background;
    final border = widget.isChosen ? colors.link : colors.outline;
    final foreground = widget.isChosen ? colors.onPrimary : colors.text;
    final iconSize = MediaQuery.textScalerOf(context)
        .scale(spacing.iconBesideNote);

    return Semantics(
      button: true,
      selected: selected,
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
          onTap: _enabled ? _activate : null,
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
                      padding: EdgeInsets.symmetric(
                        horizontal: spacing.space12,
                        vertical: spacing.space8,
                      ),
                      decoration: BoxDecoration(
                        color: fill,
                        borderRadius: BorderRadius.circular(
                          spacing.cornerControl,
                        ),
                        border: Border.all(
                          color: border,
                          width: widget.isChosen ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.isChosen) ...[
                            Icon(
                              Icons.check,
                              size: iconSize,
                              color: foreground,
                            ),
                            SizedBox(width: spacing.space4),
                          ],
                          Flexible(
                            child: Text(
                              widget.label,
                              style: typography.label.copyWith(
                                color: foreground,
                              ),
                            ),
                          ),
                          if (widget.isInUse) ...[
                            SizedBox(width: spacing.space4),
                            Icon(
                              Icons.close,
                              size: iconSize,
                              color: foreground,
                            ),
                          ],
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
