import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_flag.dart';
import 'package:design_system/src/widgets/hoppd_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The field that opens a long list. What it opens comes with the filters.
class HoppdChoiceField extends StatefulWidget {
  const new({
    required this.label,
    required this.value,
    required this.onPressed,
    this.countryCode,
    super.key,
  });

  final String label;
  final String value;
  final VoidCallback? onPressed;
  final String? countryCode;

  @override
  State<HoppdChoiceField> createState() => _HoppdChoiceFieldState();
}

class _HoppdChoiceFieldState extends State<HoppdChoiceField> {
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
    final typography = HoppdTypography.of(context);
    final iconSize = MediaQuery.textScalerOf(context).scale(spacing.icon);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label, style: typography.label),
        SizedBox(height: spacing.fieldLabelGap),
        Semantics(
          button: true,
          enabled: _enabled,
          label: '${widget.label}, ${widget.value}',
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
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: spacing.controlHeight),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(
                        spacing.cornerControl,
                      ),
                      border: Border.all(
                        color: _focused ? colors.link : colors.outline,
                        width: _focused ? 2 : 1,
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: spacing.space16,
                      ),
                      child: Row(
                        children: [
                          if (widget.countryCode != null) ...[
                            HoppdFlag(countryCode: widget.countryCode!),
                            SizedBox(width: spacing.space8),
                          ],
                          Expanded(
                            child: Text(widget.value, style: typography.body),
                          ),
                          Icon(
                            Icons.expand_more,
                            size: iconSize,
                            color: colors.text,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
