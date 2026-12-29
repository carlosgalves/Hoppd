import 'dart:convert';
import 'dart:io';

import 'package:design_system/design_system.dart';
import 'package:domain/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoppd/app/app.dart';
import 'package:hoppd/app/config.dart';
import 'package:hoppd/app/failure_messages.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/start/unexpected_error_screen.dart';
import 'package:test_support/test_support.dart';

const _ready = ConfigReady(
  Config(
    appEnvironment: 'local',
    supabaseUrl: 'http://127.0.0.1:54321',
    supabasePublishableKey: 'publishable',
  ),
);

void main() {
  testWidgets('/ opens the frame', (tester) async {
    await tester.pumpWidget(
      HoppdApp(
        settings: _ready,
        catalog: FakeCatalogRepository(
          beers: [fakeCatalogBeer(id: 'beer-1', displayName: 'Pier Pils')],
        ),
        catalogViews: FakeCatalogViewStore(),
        accounts: FakeAccountRepository(),
        ratings: FakeRatingRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('All beers'), findsOneWidget);
  });

  testWidgets('the screen for missing settings names the setting', (
    tester,
  ) async {
    await tester.pumpWidget(const HoppdApp(settings: ConfigMissing('APP_ENV')));
    await tester.pumpAndSettle();

    expect(find.text("Hoppd can't start"), findsOneWidget);
    expect(find.text('The setting APP_ENV is missing.'), findsOneWidget);
    expect(find.text('Hoppd'), findsNothing);
  });

  testWidgets(
    'NFR-03: the screen for an address without HTTPS names the setting',
    (tester) async {
      await tester.pumpWidget(
        const HoppdApp(settings: ConfigInsecure('SUPABASE_URL')),
      );
      await tester.pumpAndSettle();

      expect(find.text("Hoppd can't start"), findsOneWidget);
      expect(
        find.text('The setting SUPABASE_URL must start with https://.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'the screen for an unexpected error shows what happened, Try again, and a reference',
    (tester) async {
      var retried = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: HoppdTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: UnexpectedErrorScreen(
            reference: '7F3A-21',
            onTryAgain: () => retried++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hoppd ran into a problem'), findsOneWidget);
      expect(find.textContaining('7F3A-21'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      expect(retried, 1);
    },
  );

  testWidgets('every failure has a text in English and pt-PT', (tester) async {
    const failures = <Failure>[
      NoConnection(),
      SignedOut(),
      NotFound(),
      Changed(),
      BreaksRule(code: 'username_taken'),
      LimitReached(code: 'limit_reached'),
      OutsideServiceFailed(),
      TemporarilyUnavailable(),
      Unexpected(reference: '7F3A-21'),
    ];

    for (final locale in [const Locale('en'), const Locale('pt')]) {
      late AppLocalizations l10n;
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final failure in failures) {
        expect(failureMessage(failure, l10n), isNotEmpty);
      }
    }
  });

  testWidgets('the frame works at 320, 600, 1,024 and 1,440 px', (
    tester,
  ) async {
    for (final width in [320.0, 600.0, 1024.0, 1440.0]) {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        HoppdApp(
          settings: _ready,
          catalog: FakeCatalogRepository(
            beers: [fakeCatalogBeer(id: 'beer-1', displayName: 'Pier Pils')],
          ),
          catalogViews: FakeCatalogViewStore(),
          accounts: FakeAccountRepository(),
          ratings: FakeRatingRepository(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('All beers'), findsWidgets);
    }
  });

  test('English and pt-PT have the same translation keys', () {
    Set<String> keysOf(String path) {
      final json = jsonDecode(File(path).readAsStringSync()) as Map;
      return json.keys
          .cast<String>()
          .where((key) => !key.startsWith('@'))
          .toSet();
    }

    expect(keysOf('lib/l10n/app_en.arb'), keysOf('lib/l10n/app_pt.arb'));
  });
}
