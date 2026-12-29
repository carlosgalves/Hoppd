import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (name, theme) in [
    ('light', HoppdTheme.light()),
    ('dark', HoppdTheme.dark()),
  ]) {
    testWidgets('the danger button has the error color and works, in $name', (
      tester,
    ) async {
      var pressed = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: HoppdDangerButton(label: 'Leave', onPressed: () => pressed++),
          ),
        ),
      );
      final error = HoppdColors.of(tester.element(find.text('Leave'))).error;
      final text = tester.renderObject<RenderParagraph>(find.text('Leave'));
      expect(text.text.style?.color, error);
      await tester.tap(find.text('Leave'));
      expect(pressed, 1);
    });
  }
}
