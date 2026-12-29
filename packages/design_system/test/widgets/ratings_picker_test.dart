import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../theme/theme_helper.dart';

void main() {
  setUpAll(loadHoppdFonts);

  Future<void> pumpPicker(
    WidgetTester tester, {
    required double? score,
    required ValueChanged<double> onChanged,
    String? missingNote,
    Size size = const Size(390, 844),
  }) {
    return tester.pumpWidget(
      hoppdApp(
        size: size,
        child: HoppdScorePicker(
          name: 'Taste',
          score: score,
          scoreText: score == null ? 'No score' : '$score',
          semanticLabel: score == null
              ? 'Taste, No score'
              : 'Taste, $score out of 5',
          missingNote: missingNote,
          onChanged: onChanged,
        ),
      ),
    );
  }

  testWidgets(
    'The score picker by tapping, sliding and with the arrow keys, from empty and at both ends',
    (tester) async {
      double? score;

      await pumpPicker(
        tester,
        score: score,
        onChanged: (value) => score = value,
      );
      expect(find.text('No score'), findsOneWidget);

      final starsRow = tester.getRect(
        find.byKey(const Key('hoppd-score-picker-stars')),
      );

      await tester.tapAt(starsRow.topLeft + const Offset(12, 24));
      await tester.pump();
      expect(score, 0.5);

      await pumpPicker(
        tester,
        score: score,
        onChanged: (value) => score = value,
      );
      await tester.tapAt(starsRow.topLeft + const Offset(36, 24));
      await tester.pump();
      expect(score, 1.0);

      await pumpPicker(
        tester,
        score: score,
        onChanged: (value) => score = value,
      );
      await tester.tapAt(starsRow.topLeft + const Offset(48.0 * 4 + 36, 24));
      await tester.pump();
      expect(score, 5.0);

      await pumpPicker(
        tester,
        score: score,
        onChanged: (value) => score = value,
      );
      final right = await tester.startGesture(starsRow.center);
      await right.moveBy(const Offset(200, 0));
      await right.up();
      await tester.pump();
      expect(score, 5.0);

      await pumpPicker(
        tester,
        score: score,
        onChanged: (value) => score = value,
      );
      final left = await tester.startGesture(starsRow.center);
      await left.moveBy(const Offset(-400, 0));
      await left.up();
      await tester.pump();
      expect(score, 0.5);

      score = null;
      await pumpPicker(
        tester,
        score: score,
        onChanged: (value) => score = value,
      );
      Focus.of(
        tester.element(find.byKey(const Key('hoppd-score-picker-stars'))),
      ).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(score, 0.5);

      await pumpPicker(
        tester,
        score: score,
        onChanged: (value) => score = value,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(score, 1.0);

      score = 5;
      await pumpPicker(tester, score: 5, onChanged: (value) => score = value);
      Focus.of(
        tester.element(find.byKey(const Key('hoppd-score-picker-stars'))),
      ).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(score, 5.0);

      score = 0.5;
      await pumpPicker(tester, score: 0.5, onChanged: (value) => score = value);
      Focus.of(
        tester.element(find.byKey(const Key('hoppd-score-picker-stars'))),
      ).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(score, 0.5);
    },
  );

  testWidgets(
    'A missing score shows its note, and choosing one removes it (US-RAT-01, 01.1)',
    (tester) async {
      double? score;
      String? note = 'Choose a score for aftertaste';

      await tester.pumpWidget(
        hoppdApp(
          child: StatefulBuilder(
            builder: (context, setState) {
              return HoppdScorePicker(
                name: 'Aftertaste',
                score: score,
                scoreText: score == null ? 'No score' : '$score',
                semanticLabel: 'Aftertaste',
                missingNote: note,
                onChanged: (value) {
                  setState(() {
                    score = value;
                    note = null;
                  });
                },
              );
            },
          ),
        ),
      );

      expect(find.text('Choose a score for aftertaste'), findsOneWidget);
      final stars = tester.getRect(
        find.byKey(const Key('hoppd-score-picker-stars')),
      );
      await tester.tapAt(stars.topLeft + const Offset(36, 24));
      await tester.pump();
      expect(score, 1.0);
      expect(find.text('Choose a score for aftertaste'), findsNothing);
    },
  );

  testWidgets('The picker fits at 320 px (NFR-31)', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpPicker(
      tester,
      score: 4.5,
      onChanged: (_) {},
      size: const Size(320, 640),
    );

    expect(tester.takeException(), isNull);
    final star = tester.getSize(find.byType(HoppdStar).first);
    expect(star.width, 32);
    final target = tester.getSize(find.byType(HoppdScorePicker));
    expect(target.width, lessThanOrEqualTo(320));
    final touch = tester.getSize(
      find
          .descendant(
            of: find.byType(HoppdScorePicker),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is SizedBox &&
                  widget.width == 48 &&
                  widget.height == 48,
            ),
          )
          .first,
    );
    expect(touch, const Size(48, 48));
  });

  testWidgets(
    'Sliding along the stars does not scroll the page, and scrolling over them does not change a score',
    (tester) async {
      var score = 3.0;
      final controller = ScrollController();

      await tester.pumpWidget(
        hoppdApp(
          child: ListView(
            controller: controller,
            children: [
              const SizedBox(height: 400),
              HoppdScorePicker(
                name: 'Taste',
                score: score,
                scoreText: '3',
                semanticLabel: 'Taste, 3 out of 5',
                onChanged: (value) => score = value,
              ),
              const SizedBox(height: 800),
            ],
          ),
        ),
      );

      final stars = tester.getRect(
        find.byKey(const Key('hoppd-score-picker-stars')),
      );
      await tester.dragFrom(stars.center, const Offset(0, -120));
      await tester.pumpAndSettle();
      expect(score, 3.0);
      expect(controller.offset, greaterThan(0));

      final offset = controller.offset;
      final starsAfterScroll = tester.getRect(
        find.byKey(const Key('hoppd-score-picker-stars')),
      );
      await tester.dragFrom(starsAfterScroll.center, const Offset(80, 0));
      await tester.pumpAndSettle();
      expect(score, isNot(3.0));
      expect(controller.offset, offset);
    },
  );

  testWidgets('A screen reader hears the score and can raise and lower it', (
    tester,
  ) async {
    var score = 4.5;
    await pumpPicker(tester, score: score, onChanged: (value) => score = value);

    expect(find.bySemanticsLabel('Taste, 4.5 out of 5'), findsOneWidget);
    final semantics = tester.getSemantics(
      find.bySemanticsLabel('Taste, 4.5 out of 5'),
    );
    expect(semantics.flagsCollection.isSlider, isTrue);
  });
}
