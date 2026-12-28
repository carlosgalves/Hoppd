import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum HoppdAddButtonSize { phone, bar }

/// The plus that opens the add menu. It is never marked as the current place.
class HoppdAddButton extends StatefulWidget {
  const new({
    required this.label,
    required this.isOpen,
    required this.onPressed,
    this.size = HoppdAddButtonSize.phone,
    this.rise = false,
    this.focusNode,
    super.key,
  });

  final String label;
  final bool isOpen;
  final VoidCallback onPressed;
  final HoppdAddButtonSize size;
  final bool rise;
  final FocusNode? focusNode;

  @override
  State<HoppdAddButton> createState() => _HoppdAddButtonState();
}

class _HoppdAddButtonState extends State<HoppdAddButton> {
  var _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);
    final diameter = widget.size == HoppdAddButtonSize.phone
        ? spacing.addButtonPhone
        : spacing.addButtonBar;
    final showLabel = widget.size == HoppdAddButtonSize.phone;

    final circle = DecoratedBox(
      decoration: BoxDecoration(color: colors.text, shape: BoxShape.circle),
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: Icon(
          widget.isOpen ? Icons.close : Icons.add,
          color: colors.background,
          size: spacing.icon,
        ),
      ),
    );

    final child = showLabel
        ? SizedBox(
            width: double.infinity,
            height: spacing.navigationBarHeight,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Positioned(
                  top: widget.rise ? -spacing.addButtonRise : null,
                  bottom: widget.rise ? null : spacing.space16,
                  child: circle,
                ),
                Text(
                  widget.label,
                  style: typography.note.copyWith(color: colors.textMuted),
                ),
              ],
            ),
          )
        : circle;

    return Semantics(
      button: true,
      label: widget.label,
      child: FocusableActionDetector(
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
              widget.onPressed();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: widget.onPressed,
          child: HoppdFocusRing(
            focused: _focused,
            corner: diameter / 2,
            child: child,
          ),
        ),
      ),
    );
  }
}
