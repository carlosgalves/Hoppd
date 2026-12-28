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

  testWidgets('A choice and a small button hug their labels in a row', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      hoppdApp(
        child: Wrap(
          spacing: 8,
          children: [
            HoppdChoice(label: 'Stout', onPressed: () {}),
            HoppdSmallButton(label: 'Filters', onPressed: () {}),
          ],
        ),
      ),
    );

    expect(tester.getSize(find.byType(HoppdChoice)).width, lessThan(160));
    expect(tester.getSize(find.byType(HoppdSmallButton)).width, lessThan(160));
    expect(
      tester.getTopLeft(find.byType(HoppdSmallButton)).dy,
      tester.getTopLeft(find.byType(HoppdChoice)).dy,
    );
  });

  testWidgets('A long choice wraps at 320 px with text at twice its size', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      hoppdApp(
        size: const Size(320, 844),
        textScale: 2,
        child: HoppdChoice(
          label: 'Milk Stout / Sweet Stout',
          isChosen: true,
          onPressed: () {},
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(HoppdChoice)).width,
      lessThanOrEqualTo(320),
    );
  });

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

  testWidgets('The search field reacts to the keyboard', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var submitted = '';

    await tester.pumpWidget(
      hoppdApp(
        child: HoppdSearchField(
          label: 'Search',
          clearLabel: 'Clear search',
          controller: controller,
          onSubmitted: (value) => submitted = value,
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'bock');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(submitted, 'bock');
  });

  testWidgets('Icons grow when text is twice its size', (tester) async {
    await tester.pumpWidget(
      hoppdApp(
        textScale: 2,
        child: HoppdIconButton(
          icon: Icons.grid_view,
          label: 'Show as grid',
          onPressed: () {},
        ),
      ),
    );

    final icon = tester.widget<Icon>(find.byIcon(Icons.grid_view));
    expect(icon.size, 48);
  });
}
