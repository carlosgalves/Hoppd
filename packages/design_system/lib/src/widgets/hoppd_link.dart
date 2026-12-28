import 'package:design_system/src/widgets/hoppd_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One tap area, one Tab stop and one screen-reader item, for a whole card.
class HoppdLink extends StatefulWidget {
  const new({
    required this.label,
    required this.onPressed,
    required this.corner,
    required this.child,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final double corner;
  final Widget child;

  @override
  State<HoppdLink> createState() => _HoppdLinkState();
}

class _HoppdLinkState extends State<HoppdLink> {
  var _focused = false;

  bool get _enabled => widget.onPressed != null;

  void _activate() {
    if (_enabled) {
      widget.onPressed!();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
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
          behavior: HitTestBehavior.opaque,
          child: HoppdFocusRing(
            focused: _focused,
            corner: widget.corner,
            child: ExcludeSemantics(child: widget.child),
          ),
        ),
      ),
    );
  }
}
