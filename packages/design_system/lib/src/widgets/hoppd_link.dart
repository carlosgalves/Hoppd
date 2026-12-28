import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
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
