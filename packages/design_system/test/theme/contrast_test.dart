import 'dart:math' as math;
import 'dart:ui';

import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('NFR-25: text and borders have enough contrast in both themes', () {
    for (final colors in [HoppdColors.light, HoppdColors.dark]) {
      for (final pair in _textPairs(colors)) {
        expect(
          _contrast(pair.foreground, pair.background),
          greaterThanOrEqualTo(4.5),
          reason: pair.name,
        );
      }
      for (final pair in _nonTextPairs(colors)) {
        expect(
          _contrast(pair.foreground, pair.background),
          greaterThanOrEqualTo(3),
          reason: pair.name,
        );
      }
    }
  });
}

List<_Pair> _textPairs(HoppdColors colors) {
  return [
    _Pair('text on background', colors.text, colors.background),
    _Pair('text on surface', colors.text, colors.surface),
    _Pair('textMuted on background', colors.textMuted, colors.background),
    _Pair('textMuted on surface', colors.textMuted, colors.surface),
    _Pair('link on background', colors.link, colors.background),
    _Pair('link on surface', colors.link, colors.surface),
    _Pair('error on background', colors.error, colors.background),
    _Pair('error on surface', colors.error, colors.surface),
    _Pair('error on errorSurface', colors.error, colors.errorSurface),
    _Pair('success on background', colors.success, colors.background),
    _Pair('success on surface', colors.success, colors.surface),
    _Pair('onPrimary on primary', colors.onPrimary, colors.primary),
    _Pair(
      'onPrimary on primaryPressed',
      colors.onPrimary,
      colors.primaryPressed,
    ),
    _Pair('onPicture on picture', colors.onPicture, colors.picture),
    _Pair('onBeer on beer', colors.onBeer, colors.beer),
    _Pair('text on glass', colors.text, colors.glass),
  ];
}

List<_Pair> _nonTextPairs(HoppdColors colors) {
  return [
    _Pair('outline on background', colors.outline, colors.background),
    _Pair('outline on surface', colors.outline, colors.surface),
  ];
}

double _contrast(Color foreground, Color background) {
  final lighter = math.max(_luminance(foreground), _luminance(background));
  final darker = math.min(_luminance(foreground), _luminance(background));
  return (lighter + 0.05) / (darker + 0.05);
}

double _luminance(Color color) {
  double channel(double value) {
    return value <= 0.04045
        ? value / 12.92
        : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

class _Pair {
  const new(this.name, this.foreground, this.background);

  final String name;
  final Color foreground;
  final Color background;
}
