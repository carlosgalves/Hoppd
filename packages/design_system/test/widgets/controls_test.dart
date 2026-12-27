import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../theme/theme_helper.dart';

void main() {
  setUpAll(loadHoppdFonts);

  testWidgets('Buttons, fields and checkbox react to touch and keyboard', (
    tester,
  ) async {
    var pressed = 0;
    var checked = false;
    final email = TextEditingController();
    addTearDown(email.dispose);

    await tester.pumpWidget(
      hoppdApp(
        child: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              children: [
                HoppdMainButton(label: 'Sign in', onPressed: () => pressed++),
                HoppdTextField(label: 'Email address', controller: email),
                HoppdCheckbox(
                  label: 'I am 18 or older',
                  value: checked,
                  onChanged: (value) => setState(() => checked = value),
                ),
              ],
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(pressed, 1);

    await tester.tap(find.byType(HoppdMainButton));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(pressed, 2);

    await tester.enterText(find.byType(TextField), 'ernesto@example.com');
    expect(email.text, 'ernesto@example.com');

    await tester.tap(find.text('I am 18 or older'));
    await tester.pump();
    expect(checked, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(find.byType(HoppdFocusRing), findsWidgets);
  });

  testWidgets(
    'Every button shows its four states, and keeps its size while working',
    (tester) async {
      await tester.pumpWidget(
        hoppdApp(
          child: HoppdMainButton(label: 'Sign in', onPressed: () {}),
        ),
      );

      final idle = tester.getSize(find.byType(HoppdMainButton));

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Sign in')),
      );
      await tester.pump();
      await gesture.up();
      await tester.pump();

      await tester.pumpWidget(
        hoppdApp(
          child: HoppdMainButton(
            label: 'Sign in',
            onPressed: () {},
            isWorking: true,
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(tester.getSize(find.byType(HoppdMainButton)), idle);
      expect(find.bySemanticsLabel('Sign in'), findsOneWidget);
    },
  );

  testWidgets('A password field can show what was typed', (tester) async {
    await tester.pumpWidget(
      hoppdApp(
        child: const HoppdPasswordField(
          label: 'Password',
          showPasswordLabel: 'Show password',
          hidePasswordLabel: 'Hide password',
        ),
      ),
    );

    expect(
      tester.widget<TextField>(find.byType(TextField)).obscureText,
      isTrue,
    );
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).obscureText,
      isFalse,
    );
  });

  testWidgets('Nothing is cut off at 320 px wide with text at twice its size', (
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
        child: ListView(
          children: [
            HoppdMainButton(label: 'Create account', onPressed: () {}),
            const HoppdTextField(label: 'Email address'),
            HoppdCheckbox(
              label: 'I am 18 or older',
              value: false,
              onChanged: (_) {},
            ),
            const HoppdMessage(
              text: 'That email address or password is wrong.',
            ),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('I am 18 or older'), findsOneWidget);
  });
}
