import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_motion.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum HoppdButtonKind { main, second, danger }

/// Main, second and danger buttons, with focus, pressed and working states.
class HoppdButton extends StatefulWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.kind = HoppdButtonKind.main,
    this.isWorking = false,
    this.expand = true,
    super.key,
  });

  const new main({
    required this.label,
    required this.onPressed,
    this.isWorking = false,
    this.expand = true,
    super.key,
  }) : kind = HoppdButtonKind.main;

  const new second({
    required this.label,
    required this.onPressed,
    this.isWorking = false,
    this.expand = true,
    super.key,
  }) : kind = HoppdButtonKind.second;

  const new danger({
    required this.label,
    required this.onPressed,
    this.isWorking = false,
    this.expand = true,
    super.key,
  }) : kind = HoppdButtonKind.danger;

  final String label;
  final VoidCallback? onPressed;
  final HoppdButtonKind kind;
  final bool isWorking;
  final bool expand;

  @override
  State<HoppdButton> createState() => _HoppdButtonState();
}

class _HoppdButtonState extends State<HoppdButton> {
  var _focused = false;
  var _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isWorking;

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
    final isMain = widget.kind == HoppdButtonKind.main;
    final fill = isMain
        ? (_pressed && _enabled ? colors.primaryPressed : colors.primary)
        : (_pressed && _enabled ? colors.surface : colors.background);
    final foreground = switch (widget.kind) {
      HoppdButtonKind.main => colors.onPrimary,
      HoppdButtonKind.second => colors.text,
      HoppdButtonKind.danger => colors.error,
    };
    final border = Border.all(
      color: switch (widget.kind) {
        HoppdButtonKind.main => fill,
        HoppdButtonKind.second => colors.outline,
        HoppdButtonKind.danger => colors.error,
      },
    );

    final label = Text(
      widget.label,
      textAlign: TextAlign.center,
      style: typography.button.copyWith(color: foreground),
    );

    final child = AnimatedContainer(
      duration: motion.duration(context, motion.tap),
      curve: motion.curve,
      constraints: BoxConstraints(minHeight: spacing.controlHeight),
      padding: EdgeInsets.symmetric(
        horizontal: spacing.space16,
        vertical: spacing.space12,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(spacing.cornerControl),
        border: border,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Opacity(opacity: widget.isWorking ? 0 : 1, child: label),
          if (widget.isWorking)
            ExcludeSemantics(
              child: SizedBox(
                width: spacing.icon,
                height: spacing.icon,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foreground,
                ),
              ),
            ),
        ],
      ),
    );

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
          child: HoppdFocusRing(
            focused: _focused,
            corner: spacing.cornerControl,
            child: widget.expand
                ? SizedBox(width: double.infinity, child: child)
                : child,
          ),
        ),
      ),
    );
  }
}

/// The amber button that fills a form. A screen has one at most.
class HoppdMainButton extends HoppdButton {
  const new({
    required super.label,
    required super.onPressed,
    super.isWorking,
    super.expand,
    super.key,
  }) : super.main();
}

/// A quieter button, with an outline.
class HoppdSecondButton extends HoppdButton {
  const new({
    required super.label,
    required super.onPressed,
    super.isWorking,
    super.expand,
    super.key,
  }) : super.second();
}

/// For what can't be undone, such as losing what was entered.
class HoppdDangerButton extends HoppdButton {
  const new({
    required super.label,
    required super.onPressed,
    super.isWorking,
    super.expand,
    super.key,
  }) : super.danger();
}
