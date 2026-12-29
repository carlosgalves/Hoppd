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

    testWidgets('The Backoffice menu in $theme', (tester) async {
      tester.view.physicalSize = const Size(264, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: HoppdTheme.light(),
          darkTheme: HoppdTheme.dark(),
          themeMode: brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          home: HoppdBackofficeMenu(
            places: const [HoppdBackofficePlace(label: 'Overview')],
            currentIndex: 0,
            onPlaceSelected: (_) {},
            environmentLabel: 'Local',
            isProduction: false,
            email: 'admin@example.com',
            signOutLabel: 'Sign out',
            onSignOut: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/backoffice_menu_$theme.png'),
      );
    });
  }
}
