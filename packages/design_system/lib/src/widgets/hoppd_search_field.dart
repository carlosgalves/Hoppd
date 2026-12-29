import 'dart:async';

import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/widgets/hoppd_icon_button.dart';
import 'package:design_system/src/widgets/hoppd_search_field_focus_stub.dart'
    if (dart.library.js_interop) 'package:design_system/src/widgets/hoppd_search_field_focus_web.dart';
import 'package:design_system/src/widgets/hoppd_text_field.dart';
import 'package:flutter/material.dart';

/// A text field with a magnifying glass, and a cross once something is typed.
class HoppdSearchField extends StatefulWidget {
  const new({
    required this.label,
    required this.clearLabel,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  final String label;
  final String clearLabel;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<HoppdSearchField> createState() => _HoppdSearchFieldState();
}

class _HoppdSearchFieldState extends State<HoppdSearchField> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();
  late final FocusNode _focusNode = widget.focusNode ?? FocusNode();
  var _ownsController = false;
  var _ownsFocusNode = false;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _ownsFocusNode = widget.focusNode == null;
    _controller.addListener(_onText);
  }

  @override
  void dispose() {
    _refocus?.cancel();
    _controller.removeListener(_onText);
    if (_ownsController) {
      _controller.dispose();
    }
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _onText() => setState(() {});

  Timer? _refocus;

  void _clear() {
    if (_controller.text.isEmpty) return;
    _controller.clear();
    widget.onChanged?.call('');
    // A real click finishes after the field is cleared, and that can leave the
    // browser input disconnected. Blurring, then focusing once the click is
    // over, makes Flutter attach the input again so the next letters are typed.
    _focusNode.unfocus();
    _refocus?.cancel();
    _refocus = Timer(const Duration(milliseconds: 100), () {
      if (!mounted) return;
      _focusNode.requestFocus();
      focusSearchTextField();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final hasText = _controller.text.isNotEmpty;
    final iconSize = MediaQuery.textScalerOf(context).scale(spacing.icon);

    return HoppdTextField(
      label: widget.label,
      controller: _controller,
      focusNode: _focusNode,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      textInputAction: TextInputAction.search,
      leading: Icon(Icons.search, size: iconSize, color: colors.text),
      trailing: IgnorePointer(
        ignoring: !hasText,
        child: Opacity(
          opacity: hasText ? 1 : 0,
          child: ExcludeFocus(
            child: HoppdIconButton(
              icon: Icons.close,
              label: widget.clearLabel,
              onPressed: hasText ? _clear : null,
            ),
          ),
        ),
      ),
    );
  }
}
