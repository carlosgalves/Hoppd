import 'package:backoffice/app/app.dart';
import 'package:backoffice/app/config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_support/test_support.dart';

const _ready = ConfigReady(
  Config(
    appEnvironment: 'local',
    supabaseUrl: 'http://127.0.0.1:54321',
    supabasePublishableKey: 'publishable',
  ),
);

void main() {
  testWidgets('opens the Backoffice sign-in', (tester) async {
    await tester.pumpWidget(
      BackofficeApp(
        settings: _ready,
        accounts: FakeAccountRepository(),
        admins: FakeAdminRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Local'), findsOneWidget);
  });

  testWidgets('a missing setting is named, and nobody is signed in', (
    tester,
  ) async {
    await tester.pumpWidget(
      const BackofficeApp(settings: ConfigMissing('APP_ENV')),
    );

    expect(find.text("The Backoffice can't start"), findsOneWidget);
    expect(find.text('The setting APP_ENV is missing.'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
  });

  testWidgets(
    'a missing setting still shows the environment when APP_ENV is set',
    (tester) async {
      await tester.pumpWidget(
        const BackofficeApp(
          settings: ConfigMissing('SUPABASE_URL', appEnvironment: 'local'),
        ),
      );

      expect(find.text('Local'), findsOneWidget);
      expect(find.text('The setting SUPABASE_URL is missing.'), findsOneWidget);
    },
  );

  testWidgets('a start failure still shows the environment', (tester) async {
    await tester.pumpWidget(const BackofficeApp(settings: _ready));

    expect(find.text("The Backoffice can't start"), findsOneWidget);
    expect(find.text('Local'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
  });
}
