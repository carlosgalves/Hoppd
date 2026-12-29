import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (name, theme) in [
    ('light', HoppdTheme.light()),
    ('dark', HoppdTheme.dark()),
  ]) {
    testWidgets("the date picker's buttons have the link color, in $name", (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: DatePickerDialog(
            firstDate: DateTime(2026),
            lastDate: DateTime(2026, 12, 26),
          ),
        ),
      );
      final link = HoppdColors.of(tester.element(find.text('OK'))).link;
      for (final label in ['OK', 'Cancel']) {
        final text = tester.renderObject<RenderParagraph>(find.text(label));
        expect(text.text.style?.color, link);
      }
    });
  }
}
