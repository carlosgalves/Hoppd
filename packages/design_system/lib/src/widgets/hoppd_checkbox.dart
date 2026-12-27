import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_motion.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A 24 px box. The whole row can be tapped. Ticked: `primary` with a `link` edge.
class HoppdCheckbox extends StatefulWidget {
  const new({
    required this.label,
    required this.value,
    required this.onChanged,
    this.note,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? note;

  @override
  State<HoppdCheckbox> createState() => _HoppdCheckboxState();
}

class _HoppdCheckboxState extends State<HoppdCheckbox> {
  var _focused = false;

  bool get _enabled => widget.onChanged != null;

  void _toggle() {
    if (_enabled) {
      widget.onChanged!(!widget.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final motion = HoppdMotion.of(context);
    final typography = HoppdTypography.of(context);
    final box = AnimatedContainer(
      duration: motion.duration(context, motion.tap),
      curve: motion.curve,
      width: spacing.icon,
      height: spacing.icon,
      decoration: BoxDecoration(
        color: widget.value ? colors.primary : colors.background,
        borderRadius: BorderRadius.circular(spacing.cornerCheckbox),
        border: Border.all(
          color: widget.value ? colors.link : colors.outline,
          width: widget.value ? 2 : 1,
        ),
      ),
      child: widget.value
          ? Icon(Icons.check, size: 18, color: colors.onPrimary)
          : null,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          checked: widget.value,
          enabled: _enabled,
          label: widget.label,
          child: FocusableActionDetector(
            enabled: _enabled,
            mouseCursor: _enabled
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            onShowFocusHighlight: (focused) =>
                setState(() => _focused = focused),
            shortcuts: const {
              SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
              SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
            },
            actions: {
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) {
                  _toggle();
                  return null;
                },
              ),
            },
            child: GestureDetector(
              onTap: _enabled ? _toggle : null,
              behavior: HitTestBehavior.opaque,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: spacing.touchTarget),
                child: Row(
                  children: [
                    HoppdFocusRing(
                      focused: _focused,
                      corner: spacing.cornerCheckbox,
                      child: box,
                    ),
                    SizedBox(width: spacing.space12),
                    Expanded(child: Text(widget.label, style: typography.body)),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (widget.note != null) ...[
          SizedBox(height: spacing.fieldLabelGap),
          widget.note!,
        ],
      ],
    );
  }
}
