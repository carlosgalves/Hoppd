import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../theme/theme_helper.dart';

void main() {
  setUpAll(loadHoppdFonts);

  testWidgets(
    'A choice shows a tick when chosen, or a cross when it is a filter in use',
    (tester) async {
      await tester.pumpWidget(
        hoppdApp(
          child: Column(
            children: [
              HoppdChoice(label: 'Stout', isChosen: true, onPressed: () {}),
              HoppdChoice(label: 'Portugal', isInUse: true, onPressed: () {}),
            ],
          ),
        ),
      );

      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
    },
  );

  testWidgets('Choices, buttons and cards react to touch and keyboard', (
    tester,
  ) async {
    var small = 0;
    var icon = 0;
    var choice = 0;
    var card = 0;

    await tester.pumpWidget(
      hoppdApp(
        child: Column(
          children: [
            HoppdSmallButton(
              label: 'Filters',
              icon: Icons.filter_list,
              onPressed: () => small++,
            ),
            HoppdIconButton(
              icon: Icons.grid_view,
              label: 'Show as grid',
              onPressed: () => icon++,
            ),
            HoppdChoice(label: 'Stout', onPressed: () => choice++),
            HoppdBeerCard(
              name: 'Super Bock Original',
              brewery: 'Super Bock Group',
              onPressed: () => card++,
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.text('Filters'));
    await tester.tap(find.byType(HoppdIconButton));
    await tester.tap(find.text('Stout'));
    await tester.tap(find.text('Super Bock Original'));
    await tester.pump();
    expect(small, 1);
    expect(icon, 1);
    expect(choice, 1);
    expect(card, 1);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(small, 2);

    expect(tester.getSize(find.byType(HoppdIconButton)), const Size(48, 48));
    expect(
      tester.getSize(find.byType(HoppdSmallButton)).height,
      greaterThanOrEqualTo(48),
    );
  });
}
