import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../theme/theme_helper.dart';

void main() {
  setUpAll(loadHoppdFonts);

  testWidgets(
    'R-CAT-35: the range slider never lets the lower limit pass the upper one, by dragging, keyboard or typing',
    (tester) async {
      var lowest = 0.0;
      var highest = 15.0;

      await tester.pumpWidget(
        hoppdApp(
          child: StatefulBuilder(
            builder: (context, setState) {
              return HoppdRangeSlider(
                min: 0,
                max: 15,
                step: 0.5,
                from: lowest,
                to: highest,
                fromLabel: 'From',
                toLabel: 'To',
                fieldMax: 100,
                unboundedMaxLabel: '15%+',
                invalidRangeNote: 'From cannot be above To.',
                format: (value) => '${value.toStringAsFixed(1)}%',
                onChanged: ({required from, required to}) {
                  setState(() {
                    lowest = from;
                    highest = to;
                  });
                },
              );
            },
          ),
        ),
      );

      final box = tester.getRect(find.byType(RangeSlider));
      await tester.dragFrom(
        box.centerLeft + const Offset(24, 0),
        const Offset(80, 0),
      );
      await tester.pumpAndSettle();
      expect(lowest, greaterThan(0));
      expect(lowest, lessThanOrEqualTo(highest));
      expect(lowest % 0.5, closeTo(0, 0.001));

      lowest = 0;
      highest = 15;
      await tester.pumpWidget(
        hoppdApp(
          child: StatefulBuilder(
            builder: (context, setState) {
              return HoppdRangeSlider(
                min: 0,
                max: 15,
                step: 0.5,
                from: lowest,
                to: highest,
                fromLabel: 'From',
                toLabel: 'To',
                fieldMax: 100,
                unboundedMaxLabel: '15%+',
                invalidRangeNote: 'From cannot be above To.',
                format: (value) => '${value.toStringAsFixed(1)}%',
                onChanged: ({required from, required to}) {
                  setState(() {
                    lowest = from;
                    highest = to;
                  });
                },
              );
            },
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(lowest, 0.5);
      expect(lowest, lessThanOrEqualTo(highest));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      for (var i = 0; i < 40; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pump();
      }
      expect(highest, greaterThanOrEqualTo(lowest));

      await tester.enterText(find.byType(TextField).first, '12');
      await tester.enterText(find.byType(TextField).last, '4');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.text('From cannot be above To.'), findsOneWidget);
      expect(lowest, isNot(12));
    },
  );

  testWidgets(
    'The slider and its fields always agree, also for a value above its end',
    (tester) async {
      var lowest = 5.0;
      var highest = 15.0;

      await tester.pumpWidget(
        hoppdApp(
          child: StatefulBuilder(
            builder: (context, setState) {
              return HoppdRangeSlider(
                min: 0,
                max: 15,
                step: 0.5,
                from: lowest,
                to: highest,
                fromLabel: 'From',
                toLabel: 'To',
                fieldMax: 100,
                unboundedMaxLabel: '15%+',
                invalidRangeNote: 'From cannot be above To.',
                format: (value) => '${value.toStringAsFixed(1)}%',
                onChanged: ({required from, required to}) {
                  setState(() {
                    lowest = from;
                    highest = to;
                  });
                },
              );
            },
          ),
        ),
      );

      expect(find.text('5.0%'), findsOneWidget);
      expect(find.text('15%+'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, '8');
      await tester.pump();
      expect(lowest, 5);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      expect(lowest, 8);
      expect(find.text('8.0%'), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, '20');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      expect(highest, 20);
      expect(find.text('20.0%'), findsOneWidget);
      final slider = tester.widget<RangeSlider>(find.byType(RangeSlider));
      expect(slider.values.end, 15);

      await tester.enterText(find.byType(TextField).first, '5.25');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(lowest, 8);
    },
  );

  testWidgets('The slider fits at 320 px, with long names (NFR-31)', (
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
        child: HoppdRangeSlider(
          min: 0,
          max: 15,
          step: 0.5,
          from: 0,
          to: 15,
          fromLabel: 'From',
          toLabel: 'To',
          format: (value) => '${value.toStringAsFixed(1)}%',
          onChanged: ({required from, required to}) {},
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
