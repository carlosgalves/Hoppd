import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoppd/app/app.dart';
import 'package:hoppd/app/config.dart';
import 'package:test_support/test_support.dart';

void main() {
  testWidgets('Sign up, sign out and sign in', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final accounts = FakeAccountRepository();
    await tester.pumpWidget(
      HoppdApp(
        settings: const ConfigReady(
          Config(
            appEnvironment: 'local',
            supabaseUrl: 'http://127.0.0.1:54321',
            supabasePublishableKey: 'publishable',
          ),
        ),
        accounts: accounts,
        catalog: FakeCatalogRepository(
          beers: [fakeCatalogBeer(id: 'beer-1', displayName: 'Pier Pils')],
        ),
        catalogViews: FakeCatalogViewStore(),
        ratings: FakeRatingRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create your account'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'ana@example.com');
    await tester.enterText(fields.at(1), 'password');
    await tester.enterText(fields.at(2), 'ana_porto');
    await tester.tap(find.text('I am 18 or older'));
    await tester.pump();
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(accounts.currentSession, isNotNull);
    expect(find.text('Sign out'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out of this device'));
    await tester.pumpAndSettle();

    expect(accounts.currentSession, isNull);
    expect(find.text('Sign in'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    final signInFields = find.byType(TextField);
    await tester.enterText(signInFields.at(0), 'ana@example.com');
    await tester.enterText(signInFields.at(1), 'password');
    await tester.pump();
    await tester.tap(find.text('Sign in').last);
    await tester.pumpAndSettle();

    expect(accounts.currentSession, isNotNull);
    expect(find.text('Sign out'), findsOneWidget);
  });
}
