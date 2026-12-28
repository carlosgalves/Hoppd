import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../theme/theme_helper.dart';

void main() {
  setUpAll(loadHoppdFonts);

  testWidgets('A tag shows its label and cannot be pressed', (tester) async {
    await tester.pumpWidget(
      hoppdApp(child: const HoppdTag(label: 'Crisp (1)')),
    );

    expect(find.text('Crisp (1)'), findsOneWidget);
    expect(find.byType(InkWell), findsNothing);
    expect(find.byType(GestureDetector), findsNothing);
  });

  testWidgets('A fact shows a muted name above a strong value', (tester) async {
    await tester.pumpWidget(
      hoppdApp(
        child: const HoppdFact(name: 'ABV', value: '5.2%'),
      ),
    );

    expect(find.text('ABV'), findsOneWidget);
    expect(find.text('5.2%'), findsOneWidget);
  });

  testWidgets('A missing fact is left out', (tester) async {
    await tester.pumpWidget(
      hoppdApp(
        child: const Column(
          children: [
            HoppdFact(name: 'ABV', value: '5.2%'),
            HoppdFact(name: 'IBU'),
            HoppdFact(name: 'Style', value: '  '),
          ],
        ),
      ),
    );

    expect(find.text('ABV'), findsOneWidget);
    expect(find.text('IBU'), findsNothing);
    expect(find.text('Style'), findsNothing);
  });

  testWidgets('A name with markup shows as plain text (NFR-05)', (
    tester,
  ) async {
    await tester.pumpWidget(
      hoppdApp(child: const HoppdTag(label: '<b>Crisp</b>')),
    );

    expect(find.text('<b>Crisp</b>'), findsOneWidget);
  });

  testWidgets('Tags and facts fit at 320 px, with long names (NFR-31)', (
    tester,
  ) async {
    await tester.pumpWidget(
      hoppdApp(
        size: const Size(320, 844),
        textScale: 2,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HoppdTag(
              label: 'A very long tag name that must wrap instead of being cut',
            ),
            HoppdFact(
              name: 'Comes in',
              value: 'Bottle, can, draft, and a very long extra word',
            ),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
