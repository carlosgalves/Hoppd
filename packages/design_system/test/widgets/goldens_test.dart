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

    testWidgets('Each widget in $theme', (tester) async {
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
                HoppdMainButton(label: 'Sign in', onPressed: () {}),
                const SizedBox(height: 16),
                HoppdSecondButton(label: 'Clear filters', onPressed: () {}),
                const SizedBox(height: 16),
                const HoppdTextField(
                  label: 'Email address',
                  note: HoppdNote.hint('We never show this to anyone.'),
                ),
                const SizedBox(height: 16),
                const HoppdPasswordField(
                  label: 'Password',
                  showPasswordLabel: 'Show password',
                  hidePasswordLabel: 'Hide password',
                  note: HoppdNote.hint('8 to 64 characters'),
                ),
                const SizedBox(height: 16),
                HoppdCheckbox(
                  label: 'I am 18 or older',
                  value: true,
                  onChanged: (_) {},
                ),
                const SizedBox(height: 16),
                const HoppdMessage(
                  text: 'That email address or password is wrong.',
                ),
                const SizedBox(height: 24),
                const HoppdLoading(label: 'Loading'),
                const SizedBox(height: 24),
                HoppdNothingToShow(
                  title: 'No beers match',
                  message: 'Remove a filter, or clear them all.',
                  actionLabel: 'Clear filters',
                  onAction: () {},
                ),
                const SizedBox(height: 24),
                HoppdFailed(
                  title: 'Unable to load the beers',
                  message: 'Check your connection and try again.',
                  tryAgainLabel: 'Try again',
                  onTryAgain: () {},
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/widgets_$theme.png'),
      );
    });
  }
}
