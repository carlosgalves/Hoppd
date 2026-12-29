import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_focus_ring.dart';
import 'package:design_system/src/widgets/hoppd_note.dart';
import 'package:design_system/src/widgets/hoppd_star.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Five stars for choosing a score from 0.5 to 5 in half steps.
class HoppdScorePicker extends StatefulWidget {
  const new({
    required this.name,
    required this.scoreText,
    required this.semanticLabel,
    required this.onChanged,
    this.score,
    this.missingNote,
    super.key,
  });

  final String name;
  final double? score;
  final String scoreText;
  final String semanticLabel;
  final ValueChanged<double> onChanged;
  final String? missingNote;

  @override
  State<HoppdScorePicker> createState() => _HoppdScorePickerState();
}

class _HoppdScorePickerState extends State<HoppdScorePicker> {
  final _focus = FocusNode();
  var _focused = false;
  Offset? _pointerDown;
  var _sliding = false;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  static const _min = 0.5;
  static const _max = 5.0;
  static const _step = 0.5;

  void _choose(double value) {
    final next = value.clamp(_min, _max);
    if (next != widget.score) {
      widget.onChanged(next);
    }
  }

  void _chooseAt(double dx, double width) {
    final starWidth = width / 5;
    if (starWidth <= 0) {
      return;
    }
    final clamped = dx.clamp(0, width - 0.001);
    final index = (clamped / starWidth).floor().clamp(0, 4);
    final inStar = clamped - index * starWidth;
    final value = inStar < starWidth / 2 ? index + 0.5 : index + 1.0;
    _choose(value);
  }

  void _raise() {
    if (widget.score == null) {
      _choose(_min);
      return;
    }
    _choose(widget.score! + _step);
  }

  void _lower() {
    if (widget.score == null) {
      _choose(_min);
      return;
    }
    _choose(widget.score! - _step);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowRight:
      case LogicalKeyboardKey.arrowUp:
        _raise();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowLeft:
      case LogicalKeyboardKey.arrowDown:
        _lower();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.home:
        _choose(_min);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.end:
        _choose(_max);
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);
    final score = widget.score;
    final increased = score == null ? _min : (score + _step).clamp(_min, _max);
    final decreased = score == null ? _min : (score - _step).clamp(_min, _max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(widget.name, style: typography.bodyStrong)),
            Text(
              widget.scoreText,
              style: typography.body.copyWith(
                color: colors.textMuted,
                fontFeatures: HoppdTypography.tabularFigures,
              ),
            ),
          ],
        ),
        SizedBox(height: spacing.space8),
        Semantics(
          slider: true,
          label: widget.semanticLabel,
          value: widget.scoreText,
          increasedValue: increased.toString(),
          decreasedValue: decreased.toString(),
          onIncrease: _raise,
          onDecrease: _lower,
          child: Focus(
            focusNode: _focus,
            onKeyEvent: _onKey,
            onFocusChange: (focused) => setState(() => _focused = focused),
            child: HoppdFocusRing(
              focused: _focused,
              corner: spacing.cornerSmall,
              child: Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: spacing.pickerStar * 5,
                  height: spacing.pickerStar,
                  child: Listener(
                    key: const Key('hoppd-score-picker-stars'),
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (event) {
                      _focus.requestFocus();
                      _pointerDown = event.localPosition;
                      _sliding = false;
                    },
                    onPointerMove: (event) {
                      final start = _pointerDown;
                      if (start == null) {
                        return;
                      }
                      final delta = event.localPosition - start;
                      if (!_sliding &&
                          delta.dx.abs() > delta.dy.abs() &&
                          delta.dx.abs() > 8) {
                        _sliding = true;
                      }
                      if (_sliding) {
                        _chooseAt(
                          event.localPosition.dx,
                          spacing.pickerStar * 5,
                        );
                      }
                    },
                    onPointerUp: (event) {
                      if (!_sliding) {
                        _chooseAt(
                          event.localPosition.dx,
                          spacing.pickerStar * 5,
                        );
                      }
                      _pointerDown = null;
                      _sliding = false;
                    },
                    child: Row(
                      children: [
                        for (var i = 0; i < 5; i++)
                          SizedBox(
                            width: spacing.pickerStar,
                            height: spacing.pickerStar,
                            child: Center(
                              child: HoppdStar(
                                fill: score == null
                                    ? HoppdStarFill.empty
                                    : hoppdStarFill(index: i, score: score),
                                size: spacing.space32,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (widget.missingNote != null) ...[
          SizedBox(height: spacing.fieldLabelGap),
          HoppdNote.error(widget.missingNote!),
        ],
      ],
    );
  }
}
