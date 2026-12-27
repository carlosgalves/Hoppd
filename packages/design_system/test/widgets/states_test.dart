import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import '../theme/theme_helper.dart';

void main() {
  setUpAll(loadHoppdFonts);

  testWidgets(
    'Loading, nothing-to-show and failed states show their text and action',
    (tester) async {
      var retried = 0;
      var cleared = 0;

      await tester.pumpWidget(
        hoppdApp(child: const HoppdLoading(label: 'Loading beers')),
      );
      expect(find.bySemanticsLabel('Loading beers'), findsOneWidget);

      await tester.pumpWidget(
        hoppdApp(
          child: HoppdNothingToShow(
            title: 'No beers match',
            message: 'Remove a filter, or clear them all.',
            actionLabel: 'Clear filters',
            onAction: () => cleared++,
          ),
        ),
      );
      expect(find.text('No beers match'), findsOneWidget);
      expect(find.text('Remove a filter, or clear them all.'), findsOneWidget);
      await tester.tap(find.text('Clear filters'));
      expect(cleared, 1);

      await tester.pumpWidget(
        hoppdApp(
          child: HoppdFailed(
            title: 'Unable to load the beers',
            message: 'Check your connection and try again.',
            tryAgainLabel: 'Try again',
            onTryAgain: () => retried++,
            reference: '7F3A-21',
          ),
        ),
      );
      expect(find.text('Unable to load the beers'), findsOneWidget);
      expect(
        find.text('Check your connection and try again. 7F3A-21'),
        findsOneWidget,
      );
      await tester.tap(find.text('Try again'));
      expect(retried, 1);
    },
  );
}
