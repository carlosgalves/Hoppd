import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/widgets/hoppd_focus_ring.dart';
import 'package:design_system/src/widgets/hoppd_note.dart';
import 'package:design_system/src/widgets/hoppd_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A lowest and highest value, with From and To fields that stay in step.
class HoppdRangeSlider extends StatefulWidget {
  const new({
    required this.min,
    required this.max,
    required this.step,
    required this.from,
    required this.to,
    required this.fromLabel,
    required this.toLabel,
    required this.format,
    required this.onChanged,
    this.fieldMax,
    this.unboundedMaxLabel,
    this.invalidRangeNote,
    super.key,
  });

  final double min;
  final double max;
  final double step;
  final double from;
  final double to;
  final String fromLabel;
  final String toLabel;
  final String Function(double value) format;
  final void Function(double from, double to) onChanged;
  final double? fieldMax;
  final String? unboundedMaxLabel;
  final String? invalidRangeNote;

  @override
  State<HoppdRangeSlider> createState() => _HoppdRangeSliderState();
}

class _HoppdRangeSliderState extends State<HoppdRangeSlider> {
  late final TextEditingController _fromController;
  late final TextEditingController _toController;
  final FocusNode _startFocus = FocusNode();
  final FocusNode _endFocus = FocusNode();
  String? _note;

  @override
  void initState() {
    super.initState();
    _fromController = TextEditingController(text: _fromText(widget.from));
    _toController = TextEditingController(text: _toText(widget.to));
  }

  @override
  void didUpdateWidget(HoppdRangeSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.from != widget.from) {
      _fromController.text = _fromText(widget.from);
    }
    if (oldWidget.to != widget.to) {
      _toController.text = _toText(widget.to);
    }
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _startFocus.dispose();
    _endFocus.dispose();
    super.dispose();
  }

  String _fromText(double value) => widget.format(value);

  String _toText(double value) {
    if (widget.unboundedMaxLabel != null && value >= widget.max) {
      if (value > widget.max) {
        return widget.format(value);
      }
      return widget.unboundedMaxLabel!;
    }
    return widget.format(value);
  }

  double _sliderFrom() => widget.from.clamp(widget.min, widget.max);

  double _sliderTo() => widget.to.clamp(widget.min, widget.max);

  void _applySlider(RangeValues values) {
    final snappedFrom = _snap(values.start);
    final to = _snap(values.end);
    final from = snappedFrom > to ? to : snappedFrom;
    setState(() => _note = null);
    widget.onChanged(
      from,
      to == widget.max && widget.to > widget.max ? widget.to : to,
    );
  }

  double _snap(double value) {
    final steps = ((value - widget.min) / widget.step).round();
    return (widget.min + steps * widget.step).clamp(widget.min, widget.max);
  }

  KeyEventResult _onThumbKey({required bool end, required KeyEvent event}) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final delta = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight ||
      LogicalKeyboardKey.arrowUp => widget.step,
      LogicalKeyboardKey.arrowLeft ||
      LogicalKeyboardKey.arrowDown => -widget.step,
      _ => null,
    };
    if (delta == null) {
      return KeyEventResult.ignored;
    }
    _nudge(end: end, delta: delta);
    return KeyEventResult.handled;
  }

  void _nudge({required bool end, required double delta}) {
    setState(() => _note = null);
    if (end) {
      final next = _snap(_sliderTo() + delta);
      final limited = next < _sliderFrom() ? _sliderFrom() : next;
      final to = limited == widget.max && widget.to > widget.max
          ? widget.to
          : limited;
      widget.onChanged(_sliderFrom(), to);
      return;
    }
    final next = _snap(_sliderFrom() + delta);
    final limited = next > _sliderTo() ? _sliderTo() : next;
    widget.onChanged(limited, widget.to);
  }

  double? _parse(String text) {
    final trimmed = text.trim();
    if (widget.unboundedMaxLabel != null &&
        trimmed == widget.unboundedMaxLabel) {
      return widget.max;
    }
    final cleaned = trimmed
        .replaceAll('%', '')
        .replaceAll('+', '')
        .replaceAll(',', '.')
        .trim();
    return double.tryParse(cleaned);
  }

  void _applyFields() {
    final from = _parse(_fromController.text);
    final to = _parse(_toController.text);
    if (from == null || to == null) {
      return;
    }
    final fieldMax = widget.fieldMax ?? widget.max;
    if (from < widget.min ||
        to < widget.min ||
        from > fieldMax ||
        to > fieldMax) {
      return;
    }
    if (from > to) {
      setState(() => _note = widget.invalidRangeNote);
      return;
    }
    setState(() => _note = null);
    widget.onChanged(from, to);
  }

  double _thumbLeft(double value, double width) {
    final span = widget.max - widget.min;
    final t = span == 0 ? 0.0 : (value - widget.min) / span;
    const inset = 24.0;
    final track = (width - inset * 2).clamp(0.0, width);
    return inset + t * track - inset;
  }

  Widget _thumbFocus({required bool end}) {
    final node = end ? _endFocus : _startFocus;
    return IgnorePointer(
      child: Focus(
        focusNode: node,
        onFocusChange: (_) => setState(() {}),
        onKeyEvent: (focusNode, event) => _onThumbKey(end: end, event: event),
        child: HoppdFocusRing(
          focused: node.hasFocus,
          corner: 24,
          child: const SizedBox(width: 48, height: 48),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final divisions = ((widget.max - widget.min) / widget.step).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            activeTrackColor: colors.link,
            inactiveTrackColor: colors.outline,
            rangeThumbShape: _HoppdRangeThumb(
              fill: colors.primary,
              edge: colors.link,
            ),
            overlayShape: const RoundSliderOverlayShape(),
            overlayColor: colors.primary.withValues(alpha: 0.12),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SizedBox(
                height: spacing.touchTarget,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // RangeSlider's own thumbs skip the start one in Tab order
                    // when both invisible nodes sit on the same spot.
                    ExcludeFocus(
                      child: RangeSlider(
                        min: widget.min,
                        max: widget.max,
                        divisions: divisions == 0 ? null : divisions,
                        values: RangeValues(_sliderFrom(), _sliderTo()),
                        onChanged: _applySlider,
                      ),
                    ),
                    Positioned(
                      left: _thumbLeft(_sliderFrom(), constraints.maxWidth),
                      top: 0,
                      child: _thumbFocus(end: false),
                    ),
                    Positioned(
                      left: _thumbLeft(_sliderTo(), constraints.maxWidth),
                      top: 0,
                      child: _thumbFocus(end: true),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        SizedBox(height: spacing.space12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: HoppdTextField(
                label: widget.fromLabel,
                controller: _fromController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                onSubmitted: (_) => _applyFields(),
              ),
            ),
            SizedBox(width: spacing.space12),
            Expanded(
              child: HoppdTextField(
                label: widget.toLabel,
                controller: _toController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _applyFields(),
              ),
            ),
          ],
        ),
        if (_note != null) ...[
          SizedBox(height: spacing.fieldLabelGap),
          HoppdNote.error(_note!),
        ],
      ],
    );
  }
}

class _HoppdRangeThumb extends RangeSliderThumbShape {
  const new({required this.fill, required this.edge});

  final Color fill;
  final Color edge;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(24, 24);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    bool isDiscrete = false,
    bool isEnabled = false,
    bool? isOnTop,
    // Flutter's thumb shape puts this required parameter after optional ones.
    // ignore: always_put_required_named_parameters_first
    required SliderThemeData sliderTheme,
    TextDirection? textDirection,
    Thumb? thumb,
    bool? isPressed,
  }) {
    context.canvas
      ..drawCircle(center, 12, Paint()..color = fill)
      ..drawCircle(
        center,
        12,
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }
}
