import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/widgets/hoppd_note.dart';
import 'package:design_system/src/widgets/hoppd_text_field.dart';
import 'package:flutter/material.dart';

/// A text field with a button that shows what was typed (R-ACC-08).
class HoppdPasswordField extends StatefulWidget {
  const new({
    required this.label,
    required this.showPasswordLabel,
    required this.hidePasswordLabel,
    this.controller,
    this.focusNode,
    this.note,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
    super.key,
  });

  final String label;
  final String showPasswordLabel;
  final String hidePasswordLabel;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final HoppdNote? note;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;

  @override
  State<HoppdPasswordField> createState() => _HoppdPasswordFieldState();
}

class _HoppdPasswordFieldState extends State<HoppdPasswordField> {
  var _visible = false;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final label = _visible
        ? widget.hidePasswordLabel
        : widget.showPasswordLabel;

    return HoppdTextField(
      label: widget.label,
      controller: widget.controller,
      focusNode: widget.focusNode,
      note: widget.note,
      errorText: widget.errorText,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      obscureText: !_visible,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      trailing: Semantics(
        button: true,
        label: label,
        child: IconButton(
          onPressed: () => setState(() => _visible = !_visible),
          tooltip: label,
          icon: Icon(
            _visible
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: colors.textMuted,
            size: spacing.icon,
          ),
        ),
      ),
    );
  }
}
