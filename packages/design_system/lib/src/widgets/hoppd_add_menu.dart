import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One row of the add menu.
class HoppdAddMenuAction {
  const new({required this.label, required this.icon, required this.onPressed});

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
}

/// Rate a beer, add a missing beer and, on phones and tablets, scan a beer.
class HoppdAddMenu extends StatefulWidget {
  const new({required this.actions, required this.onDismiss, super.key});

  final List<HoppdAddMenuAction> actions;
  final VoidCallback onDismiss;

  @override
  State<HoppdAddMenu> createState() => _HoppdAddMenuState();
}

class _HoppdAddMenuState extends State<HoppdAddMenu> {
  late final List<FocusNode> _nodes = [
    for (var i = 0; i < widget.actions.length; i++) FocusNode(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_nodes.isNotEmpty) {
        _nodes.first.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _move(int delta) {
    final current = _nodes.indexWhere((node) => node.hasFocus);
    final next = (current + delta).clamp(0, _nodes.length - 1);
    _nodes[next].requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);

    return Focus(
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent) {
          return KeyEventResult.ignored;
        }
        if (event.logicalKey == LogicalKeyboardKey.escape) {
          widget.onDismiss();
          return KeyEventResult.handled;
        }
        if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
          _move(1);
          return KeyEventResult.handled;
        }
        if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
          _move(-1);
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Material(
        color: colors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.cornerControl),
          side: BorderSide(color: colors.outline),
        ),
        child: SizedBox(
          width: spacing.addMenuWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < widget.actions.length; index++)
                _HoppdAddMenuRow(
                  action: widget.actions[index],
                  focusNode: _nodes[index],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HoppdAddMenuRow extends StatefulWidget {
  const new({required this.action, required this.focusNode});

  final HoppdAddMenuAction action;
  final FocusNode focusNode;

  @override
  State<_HoppdAddMenuRow> createState() => _HoppdAddMenuRowState();
}

class _HoppdAddMenuRowState extends State<_HoppdAddMenuRow> {
  var _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);

    return FocusableActionDetector(
      focusNode: widget.focusNode,
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (focused) => setState(() => _focused = focused),
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.action.onPressed();
            return null;
          },
        ),
      },
      child: GestureDetector(
        onTap: widget.action.onPressed,
        child: HoppdFocusRing(
          focused: _focused,
          corner: spacing.cornerControl,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: spacing.addMenuRowHeight),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: spacing.space16,
                vertical: spacing.space8,
              ),
              child: Row(
                children: [
                  Icon(
                    widget.action.icon,
                    size: spacing.icon,
                    color: colors.text,
                  ),
                  SizedBox(width: spacing.space12),
                  Expanded(
                    child: Text(widget.action.label, style: typography.body),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
