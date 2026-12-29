import 'package:backoffice/app/app.dart';
import 'package:backoffice/app/config.dart';
import 'package:flutter_test/flutter_test.dart';

const _ready = ConfigReady(
  Config(
    appEnvironment: 'local',
    supabaseUrl: 'http://127.0.0.1:54321',
    supabasePublishableKey: 'publishable',
  ),
);

void main() {
  testWidgets('opens the Backoffice', (tester) async {
    await tester.pumpWidget(const BackofficeApp(settings: _ready));

    expect(find.text('Backoffice'), findsOneWidget);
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
}
