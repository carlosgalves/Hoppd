import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import '../theme/theme_helper.dart';

void main() {
  setUpAll(loadHoppdFonts);

  testWidgets(
    'Stars show the right half steps for a score, with the averages of the worked example',
    (tester) async {
      Future<void> pump(double score, String text) {
        return tester.pumpWidget(
          hoppdApp(
            child: HoppdStars(
              score: score,
              scoreText: text,
              semanticLabel: text,
            ),
          ),
        );
      }

      List<HoppdStarFill> fills() {
        return tester
            .widgetList<HoppdStar>(find.byType(HoppdStar))
            .map((star) => star.fill)
            .toList();
      }

      await pump(4.08, '4.08');
      expect(find.text('4.08'), findsOneWidget);
      expect(fills(), [
        HoppdStarFill.full,
        HoppdStarFill.full,
        HoppdStarFill.full,
        HoppdStarFill.full,
        HoppdStarFill.empty,
      ]);

      await pump(4.25, '4.25');
      expect(fills().last, HoppdStarFill.half);
      expect(fills().take(4), everyElement(HoppdStarFill.full));

      await pump(4.33, '4.33');
      expect(fills().last, HoppdStarFill.half);

      await pump(3.17, '3.17');
      expect(fills(), [
        HoppdStarFill.full,
        HoppdStarFill.full,
        HoppdStarFill.full,
        HoppdStarFill.empty,
        HoppdStarFill.empty,
      ]);
    },
  );

  testWidgets('The average shows one star and the exact number', (
    tester,
  ) async {
    await tester.pumpWidget(
      hoppdApp(
        child: const HoppdAverage(
          scoreText: '4.08',
          semanticLabel: '4.08',
          large: true,
        ),
      ),
    );

    expect(find.byType(HoppdStar), findsOneWidget);
    expect(find.text('4.08'), findsOneWidget);
    expect(find.bySemanticsLabel('4.08'), findsOneWidget);
  });
}
