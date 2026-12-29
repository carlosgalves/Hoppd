import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/ratings/rate_beer_screen.dart';
import 'package:test_support/test_support.dart';

const _beerCard = HoppdBeerCard(
  name: 'Pier Pils',
  brewery: 'Harbour Works',
  style: 'Pilsner',
  family: 'Lager',
  abv: '4.8%',
  countryCode: 'pt',
  country: 'Portugal',
  onPressed: null,
);

/// The form over a page, which shows how it was closed.
Future<void> _pumpForm(
  WidgetTester tester, {
  FakeRatingRepository? ratings,
  FakeCatalogRepository? catalog,
  Size size = const Size(390, 844),
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  var ids = 0;
  RateBeerOutcome? outcome;

  await tester.pumpWidget(
    MultiRepositoryProvider(
      key: UniqueKey(),
      providers: [
        RepositoryProvider<RatingRepository>.value(
          value: ratings ?? FakeRatingRepository(),
        ),
        RepositoryProvider<CatalogRepository>.value(
          value: catalog ?? FakeCatalogRepository(),
        ),
      ],
      child: MaterialApp(
        theme: HoppdTheme.light(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: TextButton(
              onPressed: () async {
                final closed = await showDialog<RateBeerOutcome>(
                  context: context,
                  useSafeArea: false,
                  builder: (_) => RateBeerScreen(
                    beerId: 'beer-1',
                    beerCard: _beerCard,
                    today: () => const Day(2026, 12, 26),
                    newId: () => 'id-${++ids}',
                  ),
                );
                setState(() => outcome = closed);
              },
              child: Text('closed: ${outcome?.name}'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('closed: null'));
  await tester.pumpAndSettle();
}

/// Presses the stars of a part so that they give [score].
Future<void> _give(WidgetTester tester, int part, double score) async {
  final stars = find.byKey(const Key('hoppd-score-picker-stars')).at(part);
  await tester.ensureVisible(stars);
  await tester.tapAt(tester.getTopLeft(stars) + Offset(score * 48 - 12, 24));
  await tester.pump();
}

Future<void> _giveAll(WidgetTester tester) async {
  await _give(tester, 0, 4);
  await _give(tester, 1, 4.5);
  await _give(tester, 2, 4);
}

Future<void> _press(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

List<String> _vesselNames(WidgetTester tester) {
  return [
    for (final choice in tester.widgetList<HoppdChoice>(
      find.byType(HoppdChoice),
    ))
      choice.label,
  ];
}

void main() {
  testWidgets(
    'US-RAT-01, 01.1: without the aftertaste, nothing is saved and it is pointed out',
    (tester) async {
      final ratings = FakeRatingRepository();
      await _pumpForm(tester, ratings: ratings, size: const Size(390, 500));
      await _give(tester, 0, 4);
      await _give(tester, 1, 4.5);
      await _press(tester, 'Save rating');
      expect(find.text('Choose a score for aftertaste'), findsOneWidget);
      expect(
        find.text('Choose a score for aftertaste').hitTestable(),
        findsOneWidget,
      );
      expect(find.textContaining('Choose a score'), findsOneWidget);
      expect(find.text('4.5'), findsOneWidget);
      expect(ratings.sentChangeIds, isEmpty);
    },
  );

  testWidgets(
    'US-RAT-01, 01.2: 4, 4.5 and 4 show 4.17 overall, and saving closes the form',
    (tester) async {
      final ratings = FakeRatingRepository();
      await _pumpForm(tester, ratings: ratings);
      expect(find.text('Give all three scores'), findsOneWidget);
      await _giveAll(tester);
      expect(find.text('4.17'), findsOneWidget);
      await _press(tester, 'Save rating');
      expect(find.text('closed: saved'), findsOneWidget);
      expect(ratings.ratings, hasLength(1));
    },
  );

  testWidgets('US-RAT-01, 01.3: only half steps from 0.5 to 5 can be chosen', (
    tester,
  ) async {
    await _pumpForm(tester);
    final stars = find.byKey(const Key('hoppd-score-picker-stars')).first;
    final chosen = <double?>{};
    for (var x = 1.0; x < 240; x += 7) {
      await tester.tapAt(tester.getTopLeft(stars) + Offset(x, 24));
      await tester.pump();
      chosen.add(
        tester
            .widget<HoppdScorePicker>(find.byType(HoppdScorePicker).first)
            .score,
      );
    }
    expect(chosen, {for (var halves = 1; halves <= 10; halves++) halves / 2});
  });

  testWidgets(
    'US-RAT-01, 01.4: the date is today, and a later one cannot be chosen',
    (tester) async {
      final ratings = FakeRatingRepository();
      await _pumpForm(tester, ratings: ratings);
      expect(find.text('Today, December 26, 2026'), findsOneWidget);
      await _press(tester, 'Today, December 26, 2026');
      await tester.tap(find.text('27'));
      await tester.pumpAndSettle();
      await _press(tester, 'OK');
      expect(find.text('Today, December 26, 2026'), findsOneWidget);
      await _giveAll(tester);
      await _press(tester, 'Save rating');
      expect(ratings.ratings.single.tastedOn, const Day(2026, 12, 26));
    },
  );

  testWidgets('R-RAT-10: an earlier date can be chosen', (tester) async {
    await _pumpForm(tester);
    await _press(tester, 'Today, December 26, 2026');
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    await _press(tester, 'OK');
    expect(find.text('December 20, 2026'), findsOneWidget);
  });

  testWidgets(
    'R-RAT-11, US-RAT-01, 01.5: the vessel the beer comes in is first, and another or none can be chosen',
    (tester) async {
      final ratings = FakeRatingRepository();
      await _pumpForm(tester, ratings: ratings);
      expect(_vesselNames(tester), ['Can', 'Bottle', 'Draft', 'None']);
      bool isChosen(String label) => tester
          .widget<HoppdChoice>(find.widgetWithText(HoppdChoice, label))
          .isChosen;
      expect(isChosen('None'), isTrue);
      await _press(tester, 'Draft');
      expect(isChosen('Draft'), isTrue);
      expect(isChosen('None'), isFalse);
      await _press(tester, 'None');
      expect(isChosen('Draft'), isFalse);
      await _press(tester, 'Bottle');
      await _giveAll(tester);
      await _press(tester, 'Save rating');
      expect(ratings.ratings.single.vesselId, 'bottle');
    },
  );

  testWidgets('R-CAT-05: vessels, scores and the date are in Portuguese', (
    tester,
  ) async {
    await _pumpForm(tester, locale: const Locale('pt'));
    expect(_vesselNames(tester), ['Lata', 'Garrafa', 'Pressão', 'Nenhum']);
    expect(find.text('Hoje, 26 de dezembro de 2026'), findsOneWidget);
    await _giveAll(tester);
    expect(find.text('4,17'), findsOneWidget);
  });

  testWidgets("vessels that can't be loaded leave the rest working", (
    tester,
  ) async {
    await _pumpForm(
      tester,
      catalog: FakeCatalogRepository()
        ..nextVesselsFailure = const NoConnection(),
    );
    expect(find.text("The vessels couldn't be loaded."), findsOneWidget);
    await _press(tester, 'Try again');
    expect(_vesselNames(tester), hasLength(4));
  });

  group('UC-RAT-01, 4a:', () {
    testWidgets('leaving an unchanged form asks nothing', (tester) async {
      await _pumpForm(tester);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.text('closed: left'), findsOneWidget);
    });

    for (final width in [390.0, 1024.0]) {
      testWidgets('leaving a changed form asks first, at ${width.toInt()} px', (
        tester,
      ) async {
        final ratings = FakeRatingRepository();
        await _pumpForm(tester, ratings: ratings, size: Size(width, 844));
        await _give(tester, 0, 4);

        await tester.tap(find.bySemanticsLabel('Close'));
        await tester.pumpAndSettle();
        expect(find.text('Leave without saving?'), findsOneWidget);
        await _press(tester, 'Keep rating');
        expect(find.text('Leave without saving?'), findsNothing);
        expect(find.text('4'), findsOneWidget);

        // Back, as on Android.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await _press(tester, 'Leave');
        expect(find.text('closed: left'), findsOneWidget);
        expect(ratings.sentChangeIds, isEmpty);
      });
    }

    testWidgets('a changed vessel also asks first', (tester) async {
      await _pumpForm(tester);
      await _press(tester, 'Draft');
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Leave without saving?'), findsOneWidget);
    });
  });

  testWidgets(
    'without a connection, it says so, keeps the scores and tries again',
    (tester) async {
      final ratings = FakeRatingRepository()
        ..nextFailure = const NoConnection();
      await _pumpForm(tester, ratings: ratings);
      await _giveAll(tester);
      await _press(tester, 'Save rating');
      expect(find.text('No connection. Try again.'), findsOneWidget);
      // A screen reader hears it, apart from the rest of the dialog.
      expect(
        tester.getSemantics(find.text('No connection. Try again.')),
        isSemantics(label: 'No connection. Try again.', isLiveRegion: true),
      );
      expect(find.text('4.17'), findsOneWidget);
      await _press(tester, 'Try again');
      expect(find.text('closed: saved'), findsOneWidget);
      expect(ratings.ratings, hasLength(1));
      expect(ratings.sentChangeIds.toSet(), hasLength(1));
    },
  );

  testWidgets('UC-RAT-01, 6c: a beer that is gone is not available', (
    tester,
  ) async {
    final ratings = FakeRatingRepository()..nextFailure = const NotFound();
    await _pumpForm(tester, ratings: ratings);
    await _giveAll(tester);
    await _press(tester, 'Save rating');
    expect(find.text("This beer isn't available"), findsOneWidget);
    expect(find.text('Save rating'), findsNothing);
    await _press(tester, 'Close');
    expect(find.text('closed: beerNotAvailable'), findsOneWidget);
    expect(ratings.ratings, isEmpty);
  });

  testWidgets('a refusal shows what to do beside its field', (tester) async {
    final ratings = FakeRatingRepository()
      ..nextFailure = const BreaksRule(code: 'vessel_not_found');
    await _pumpForm(tester, ratings: ratings);
    await _giveAll(tester);
    await _press(tester, 'Save rating');
    expect(
      find.widgetWithText(
        HoppdNote,
        'That vessel is no longer in Hoppd. Choose another, or none.',
      ),
      findsOneWidget,
    );
    expect(find.byType(HoppdMessage), findsNothing);
    expect(find.text('Save rating'), findsOneWidget);
  });

  testWidgets(
    'NFR-16: saving shows that it is working, and cannot be pressed twice or left',
    (tester) async {
      final answer = Completer<void>();
      final ratings = FakeRatingRepository()
        ..saveGate = (CompleterGate()..hold(() => answer.future));
      await _pumpForm(tester, ratings: ratings);
      await _giveAll(tester);
      await tester.tap(find.byType(HoppdMainButton));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(HoppdMainButton));
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Rate a beer'), findsOneWidget);
      answer.complete();
      await tester.pumpAndSettle();
      expect(find.text('closed: saved'), findsOneWidget);
      expect(ratings.sentChangeIds, hasLength(1));
    },
  );

  for (final language in ['en', 'pt']) {
    for (final width in [320.0, 600.0, 1024.0, 1440.0]) {
      testWidgets(
        'NFR-31: the form fits at ${width.toInt()} px in $language, with everything it can say',
        (tester) async {
          await _pumpForm(
            tester,
            ratings: FakeRatingRepository()..nextFailure = const NoConnection(),
            size: Size(width, 700),
            locale: Locale(language),
          );
          final button = find.byType(HoppdMainButton);
          await tester.tap(button);
          await tester.pumpAndSettle();
          expect(find.byType(HoppdNote), findsNWidgets(3));
          await _giveAll(tester);
          await tester.tap(button);
          await tester.pumpAndSettle();
          expect(find.byType(HoppdMessage), findsOneWidget);
          final form = tester.getSize(
            find
                .descendant(
                  of: find.byType(Dialog),
                  matching: find.byType(Material),
                )
                .first,
          );
          expect(form.width, width < 600 ? width : 448);
          if (width < 600) expect(form.height, 700);

          await tester.tap(find.byIcon(Icons.close));
          await tester.pumpAndSettle();
          expect(find.byType(HoppdDangerButton), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
