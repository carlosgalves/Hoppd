import 'package:design_system/design_system.dart';
import 'package:domain/accounts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/accounts/sign_in_screen.dart';
import 'package:test_support/test_support.dart';

void main() {
  testWidgets(
    'R-ACC-18: a failed sign-in gives the same message for an unknown address and a wrong password',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final accounts = FakeAccountRepository(
        passwords: {'ana@example.com': 'password'},
      );
      final router = GoRouter(
        routes: [GoRoute(path: '/', builder: (_, _) => const SignInScreen())],
      );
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

      Future<void> signIn(String email, String password) async {
        await tester.enterText(find.byType(TextField).at(0), email);
        await tester.tap(find.byType(TextField).at(1));
        await tester.pump();
        await tester.enterText(find.byType(TextField).at(1), password);
        await tester.pump();
        await tester.tap(find.widgetWithText(HoppdMainButton, 'Sign in'));
        await tester.pumpAndSettle();
      }

      await signIn('nobody@example.com', 'password');
      expect(
        find.text('That email address or password is wrong.'),
        findsOneWidget,
      );

      await signIn('ana@example.com', 'wrong-password');
      expect(
        find.text('That email address or password is wrong.'),
        findsOneWidget,
      );
    },
  );
}
