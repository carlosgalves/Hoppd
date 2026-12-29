@Tags(['golden'])
library;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../theme/theme_helper.dart';

void main() {
  setUpAll(loadHoppdFonts);

  for (final brightness in Brightness.values) {
    final theme = brightness == Brightness.dark ? 'dark' : 'light';

    testWidgets('Each rating widget in $theme', (tester) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        hoppdApp(
          brightness: brightness,
          size: const Size(390, 1600),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HoppdScorePicker(
                  name: 'Aroma',
                  scoreText: 'No score',
                  semanticLabel: 'Aroma, No score',
                  onChanged: (_) {},
                ),
                const SizedBox(height: 16),
                HoppdScorePicker(
                  name: 'Taste',
                  score: 4.5,
                  scoreText: '4.5',
                  semanticLabel: 'Taste, 4.5 out of 5',
                  onChanged: (_) {},
                ),
                const SizedBox(height: 16),
                HoppdScorePicker(
                  name: 'Aftertaste',
                  scoreText: 'No score',
                  semanticLabel: 'Aftertaste, No score',
                  missingNote: 'Choose a score for aftertaste',
                  onChanged: (_) {},
                ),
                const SizedBox(height: 16),
                const HoppdOverallScore(
                  label: 'Overall',
                  emptyText: 'Give all three scores',
                ),
                const SizedBox(height: 16),
                const HoppdOverallScore(
                  label: 'Overall',
                  emptyText: 'Give all three scores',
                  valueText: '4.17',
                ),
                const SizedBox(height: 24),
                const HoppdAverage(
                  scoreText: '4.08',
                  semanticLabel: '4.08',
                  large: true,
                ),
                const SizedBox(height: 16),
                const HoppdRatingSummary(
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
                const SizedBox(height: 16),
                const HoppdRatingSummary(
                  overall: 0,
                  overallText: '',
                  overallLabel: '',
                  countsText: '',
                  lines: [],
                  emptyTitle: 'No ratings yet',
                  emptyMessage: 'Be the first to rate this beer.',
                ),
                const SizedBox(height: 16),
                HoppdOwnRating(
                  overall: 4.17,
                  overallText: '4.17',
                  overallLabel: '4.17',
                  whenText: '24 Dec 2026',
                  vesselText: 'bottle',
                  scoresText: 'Aroma 4, taste 4.5, aftertaste 4',
                  editLabel: 'Edit',
                  onEdit: () {},
                ),
                const SizedBox(height: 16),
                HoppdOwnRating(
                  overall: 3.17,
                  overallText: '3.17',
                  overallLabel: '3.17',
                  whenText: '12 Oct 2026',
                  scoresText: 'Aroma 3, taste 3.5, aftertaste 3',
                  editLabel: 'Edit',
                  onEdit: () {},
                ),
                const SizedBox(height: 16),
                const HoppdVesselAverage(
                  vessel: 'Bottle',
                  countsText: '2 ratings from 2 people',
                  average: 4.33,
                  averageText: '4.33',
                  semanticLabel: 'Bottle 4.33',
                ),
                const HoppdVesselAverage(
                  vessel: 'Can',
                  countsText: '1 rating from 1 person',
                  average: 3.17,
                  averageText: '3.17',
                  semanticLabel: 'Can 3.17',
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/ratings_$theme.png'),
      );
    });
  }
}
