import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_note.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A labelled field with a visible label, and a note or an error below it.
class HoppdTextField extends StatefulWidget {
  const new({
    required this.label,
    this.controller,
    this.focusNode,
    this.note,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.leading,
    this.trailing,
    this.enabled = true,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final HoppdNote? note;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final Widget? leading;
  final Widget? trailing;
  final bool enabled;

  @override
  State<HoppdTextField> createState() => _HoppdTextFieldState();
}

class _HoppdTextFieldState extends State<HoppdTextField> {
  late final FocusNode _focusNode = widget.focusNode ?? FocusNode();
  var _ownsFocusNode = false;
  var _focused = false;

  @override
  void initState() {
    super.initState();
    _ownsFocusNode = widget.focusNode == null;
    _focusNode.addListener(_onFocus);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocus);
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _onFocus() {
    setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);
    final hasError = widget.errorText != null;
    final borderColor = hasError
        ? colors.error
        : _focused
        ? colors.link
        : colors.outline;
    final borderWidth = hasError || _focused ? 2.0 : 1.0;
    final note = hasError ? HoppdNote.error(widget.errorText!) : widget.note;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label, style: typography.label),
        SizedBox(height: spacing.fieldLabelGap),
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: spacing.controlHeight),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(spacing.cornerControl),
              border: Border.all(color: borderColor, width: borderWidth),
            ),
            child: Row(
              children: [
                if (widget.leading != null)
                  Padding(
                    padding: EdgeInsets.only(left: spacing.space12),
                    child: widget.leading,
                  ),
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focusNode,
                    enabled: widget.enabled,
                    obscureText: widget.obscureText,
                    keyboardType: widget.keyboardType,
                    textInputAction: widget.textInputAction,
                    autofillHints: widget.autofillHints,
                    onChanged: widget.onChanged,
                    onSubmitted: widget.onSubmitted,
                    style: typography.body,
                    cursorColor: colors.link,
                    inputFormatters: [
                      FilteringTextInputFormatter.deny(RegExp('\u0000')),
                    ],
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: spacing.space16,
                        vertical: spacing.space12,
                      ),
                    ),
                  ),
                ),
                if (widget.trailing != null)
                  Padding(
                    padding: EdgeInsets.only(
                      right: HoppdSpacing.of(context).space4,
                    ),
                    child: widget.trailing,
                  ),
              ],
            ),
          ),
        ),
        if (note != null) ...[SizedBox(height: spacing.fieldLabelGap), note],
      ],
    );
  }
}
