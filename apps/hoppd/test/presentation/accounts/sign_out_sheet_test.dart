import 'package:design_system/design_system.dart';
import 'package:domain/accounts.dart';
import 'package:domain/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/accounts/sign_out_sheet.dart';
import 'package:test_support/test_support.dart';

void main() {
  testWidgets(
    'UC-ACC-08: if this device cannot sign out, the User is still signed in and is told so',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final accounts = FakeAccountRepository()
        ..setSession(const Session(userId: 'user-1', isAdmin: false))
        ..nextFailure = const Unexpected(reference: '');

      await tester.pumpWidget(
        RepositoryProvider<AccountRepository>.value(
          value: accounts,
          child: MaterialApp(
            theme: HoppdTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: HoppdMainButton(
                  label: 'Sign out',
                  onPressed: () => showSignOutSheet(context),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign out of this device'));
      await tester.pumpAndSettle();

      expect(accounts.currentSession, isNotNull);
      expect(find.text('You are still signed in.'), findsOneWidget);
    },
  );
}
