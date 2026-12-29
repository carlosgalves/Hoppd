import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import '../theme/theme_helper.dart';

void main() {
  setUpAll(loadHoppdFonts);

  testWidgets('The overall score without a value, and with one', (
    tester,
  ) async {
    await tester.pumpWidget(
      hoppdApp(
        child: const HoppdOverallScore(
          label: 'Overall',
          emptyText: 'Give all three scores',
        ),
      ),
    );
    expect(find.text('Give all three scores'), findsOneWidget);
    expect(find.text('4.17'), findsNothing);

    await tester.pumpWidget(
      hoppdApp(
        child: const HoppdOverallScore(
          label: 'Overall',
          emptyText: 'Give all three scores',
          valueText: '4.17',
        ),
      ),
    );
    expect(find.text('4.17'), findsOneWidget);
    expect(find.text('Give all three scores'), findsNothing);
  });

  testWidgets(
    'Rating summary with and without ratings, and own rating with and without a vessel',
    (tester) async {
      await tester.pumpWidget(
        hoppdApp(
          child: const HoppdRatingSummary(
            overall: 0,
            overallText: '',
            overallLabel: '',
            countsText: '',
            lines: [],
            emptyTitle: 'No ratings yet',
            emptyMessage: 'Be the first to rate this beer.',
          ),
        ),
      );
      expect(find.text('No ratings yet'), findsOneWidget);
      expect(find.text('Be the first to rate this beer.'), findsOneWidget);
      expect(find.byType(HoppdStar), findsNothing);
      expect(find.text('0'), findsNothing);
      expect(find.text('0.00'), findsNothing);

      await tester.pumpWidget(
        hoppdApp(
          child: const HoppdRatingSummary(
            overall: 4.08,
            overallText: '4.08',
            overallLabel: '4.08',
            countsText: '3 ratings from 2 people',
            lines: [
              HoppdScoreLine(
                name: 'Aroma',
                score: 4.25,
                scoreText: '4.25',
                semanticLabel: 'Aroma 4.25',
              ),
              HoppdScoreLine(
                name: 'Taste',
                score: 4,
                scoreText: '4.00',
                semanticLabel: 'Taste 4.00',
              ),
              HoppdScoreLine(
                name: 'Aftertaste',
                score: 4,
                scoreText: '4.00',
                semanticLabel: 'Aftertaste 4.00',
              ),
            ],
          ),
        ),
      );
      expect(find.text('4.08'), findsOneWidget);
      expect(find.text('3 ratings from 2 people'), findsOneWidget);
      expect(find.text('Aroma'), findsOneWidget);

      await tester.pumpWidget(
        hoppdApp(
          child: HoppdOwnRating(
            overall: 4.17,
            overallText: '4.17',
            overallLabel: '4.17',
            whenText: '24 Dec 2026',
            vesselText: 'bottle',
            scoresText: 'Aroma 4, taste 4.5, aftertaste 4',
            editLabel: 'Edit',
            onEdit: () {},
          ),
        ),
      );
      expect(find.text('4.17'), findsOneWidget);
      expect(find.text('24 Dec 2026, bottle'), findsOneWidget);
      expect(find.text('Aroma 4, taste 4.5, aftertaste 4'), findsOneWidget);
      expect(find.text('Edit'), findsOneWidget);

      await tester.pumpWidget(
        hoppdApp(
          child: HoppdOwnRating(
            overall: 3.17,
            overallText: '3.17',
            overallLabel: '3.17',
            whenText: '12 Oct 2026',
            scoresText: 'Aroma 3, taste 3.5, aftertaste 3',
            editLabel: 'Edit',
            onEdit: () {},
          ),
        ),
      );
      expect(find.text('12 Oct 2026'), findsOneWidget);
      expect(find.textContaining('bottle'), findsNothing);
      expect(find.textContaining('can'), findsNothing);

      await tester.pumpWidget(
        hoppdApp(
          child: const HoppdVesselAverage(
            vessel: 'Bottle',
            countsText: '2 ratings from 2 people',
            average: 4.33,
            averageText: '4.33',
            semanticLabel: 'Bottle 4.33',
          ),
        ),
      );
      expect(find.text('Bottle'), findsOneWidget);
      expect(find.text('2 ratings from 2 people'), findsOneWidget);
      expect(find.text('4.33'), findsOneWidget);
    },
  );
}
