import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/widgets/hoppd_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 48 × 48 around an icon of 24, with a name for screen readers.
class HoppdIconButton extends StatefulWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  State<HoppdIconButton> createState() => _HoppdIconButtonState();
}

class _HoppdIconButtonState extends State<HoppdIconButton> {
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
    final iconSize = MediaQuery.textScalerOf(context).scale(spacing.icon);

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
          onTap: _enabled ? _activate : null,
          child: HoppdFocusRing(
            focused: _focused,
            corner: spacing.cornerControl,
            child: SizedBox(
              width: spacing.touchTarget,
              height: spacing.touchTarget,
              child: Icon(widget.icon, size: iconSize, color: colors.text),
            ),
          ),
        ),
      ),
    );
  }
}
