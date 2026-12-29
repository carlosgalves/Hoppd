import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../theme/theme_helper.dart';

void main() {
  setUpAll(loadHoppdFonts);

  testWidgets(
    'The search field shows a cross once something is typed. Pressing it empties the field and keeps the focus there.',
    (tester) async {
      final controller = TextEditingController();
      final focus = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focus.dispose);

      await tester.pumpWidget(
        hoppdApp(
          child: HoppdSearchField(
            label: 'Search',
            clearLabel: 'Clear search',
            controller: controller,
            focusNode: focus,
          ),
        ),
      );

      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0);

      await tester.enterText(find.byType(TextField), 'bock');
      await tester.pump();
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.text, isEmpty);
      expect(focus.hasFocus, isTrue);
      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0);

      await tester.enterText(find.byType(TextField), 'pils');
      await tester.pump();
      expect(controller.text, 'pils');
      expect(focus.hasFocus, isTrue);
    },
  );

  testWidgets('The choice field shows its value and reacts to a tap', (
    tester,
  ) async {
    var opened = 0;
    await tester.pumpWidget(
      hoppdApp(
        child: HoppdChoiceField(
          label: 'Country',
          value: 'Portugal',
          countryCode: 'pt',
          onPressed: () => opened++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Portugal'), findsOneWidget);
    await tester.tap(find.text('Portugal'));
    expect(opened, 1);
  });
}
