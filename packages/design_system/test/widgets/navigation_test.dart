import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../theme/theme_helper.dart';

void main() {
  setUpAll(loadHoppdFonts);

  testWidgets('the add menu moves with the arrow keys and closes with Escape', (
    tester,
  ) async {
    var dismissed = 0;
    await tester.pumpWidget(
      hoppdApp(
        child: HoppdAddMenu(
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
          onDismiss: () => dismissed++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(dismissed, 1);
  });
}
