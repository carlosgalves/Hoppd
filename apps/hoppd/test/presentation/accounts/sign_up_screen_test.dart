import 'package:design_system/design_system.dart';
import 'package:domain/accounts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/accounts/privacy_screen.dart';
import 'package:hoppd/presentation/accounts/sign_up_screen.dart';
import 'package:test_support/test_support.dart';

void main() {
  testWidgets(
    'R-ACC-04, R-ACC-06, R-ACC-08: the 18+ box starts unticked, the password rule shows before typing, and the privacy policy is linked',
    (tester) async {
      final accounts = FakeAccountRepository();
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const SignUpScreen()),
          GoRoute(path: '/privacy', builder: (_, _) => const PrivacyScreen()),
        ],
      );

      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        RepositoryProvider<AccountRepository>.value(
          value: accounts,
          child: MaterialApp.router(
            theme: HoppdTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final checkbox = tester.widget<HoppdCheckbox>(find.byType(HoppdCheckbox));
      expect(checkbox.value, isFalse);
      expect(find.text('8 to 64 characters'), findsOneWidget);
      expect(
        find.text('See how Hoppd uses your data in the privacy policy.'),
        findsOneWidget,
      );

      await tester.tap(
        find.text('See how Hoppd uses your data in the privacy policy.'),
      );
      await tester.pumpAndSettle();
      expect(find.text('The privacy policy will be here.'), findsOneWidget);
    },
  );
}
