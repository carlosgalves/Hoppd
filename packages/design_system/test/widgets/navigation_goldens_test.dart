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

    testWidgets('Navigation widgets in $theme', (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const destinations = [
        HoppdNavigationDestination(label: 'Home', icon: Icons.home_outlined),
        HoppdNavigationDestination(label: 'Search', icon: Icons.search),
      ];

      await tester.pumpWidget(
        hoppdApp(
          brightness: brightness,
          size: const Size(390, 900),
          child: Column(
            children: [
              HoppdNavigationBar(
                destinations: destinations,
                currentIndex: 0,
                onDestinationSelected: (_) {},
                addButton: HoppdAddButton(
                  label: 'Add',
                  isOpen: false,
                  rise: true,
                  onPressed: () {},
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 360,
                child: HoppdNavigationRail(
                  destinations: destinations,
                  currentIndex: 0,
                  onDestinationSelected: (_) {},
                  addButton: HoppdAddButton(
                    label: 'Add',
                    isOpen: false,
                    onPressed: () {},
                  ),
                ),
              ),
              const SizedBox(height: 24),
              HoppdNavigationLinks(
                destinations: destinations,
                currentIndex: 0,
                onDestinationSelected: (_) {},
                addButton: HoppdAddButton(
                  label: 'Add',
                  isOpen: false,
                  onPressed: () {},
                  size: HoppdAddButtonSize.bar,
                ),
              ),
              const SizedBox(height: 24),
              HoppdAddMenu(
                actions: [
                  HoppdAddMenuAction(
                    label: 'Rate a beer',
                    icon: Icons.star_outline,
                    onPressed: () {},
                  ),
                  HoppdAddMenuAction(
                    label: 'Add a missing beer',
                    icon: Icons.add_box_outlined,
                    onPressed: () {},
                  ),
                ],
                onDismiss: () {},
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/navigation_$theme.png'),
      );
    });
  }
}
