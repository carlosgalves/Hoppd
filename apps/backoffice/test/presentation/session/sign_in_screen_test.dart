import 'package:backoffice/app/app.dart';
import 'package:backoffice/app/config.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/accounts.dart';
import 'package:domain/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_support/test_support.dart';

const _local = ConfigReady(
  Config(
    appEnvironment: 'local',
    supabaseUrl: 'http://127.0.0.1:54321',
    supabasePublishableKey: 'publishable',
  ),
);

const _production = ConfigReady(
  Config(
    appEnvironment: 'production',
    supabaseUrl: 'https://example.supabase.co',
    supabasePublishableKey: 'publishable',
  ),
);

Future<void> _pump(
  WidgetTester tester, {
  required FakeAccountRepository accounts,
  FakeAdminRepository? admins,
  ConfigRead settings = _local,
  Size size = const Size(1280, 900),
  bool runningOnLocalhost = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    BackofficeApp(
      settings: settings,
      accounts: accounts,
      admins: admins ?? FakeAdminRepository(),
      runningOnLocalhost: runningOnLocalhost,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _signIn(WidgetTester tester, String email, String password) async {
  await tester.enterText(find.byType(TextField).at(0), email);
  await tester.enterText(find.byType(TextField).at(1), password);
  await tester.pump();
  await tester.tap(find.widgetWithText(HoppdMainButton, 'Sign in'));
  await tester.pumpAndSettle();
}

class _SlowAccounts extends FakeAccountRepository {
  _SlowAccounts({super.passwords, super.adminEmails});

  @override
  Future<Result<void>> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return super.signIn(email: email, password: password);
  }
}

/// UC-BO-02, 1b: this browser still leaves, even without a connection.
class _LeavesWithoutConnection extends FakeAccountRepository {
  _LeavesWithoutConnection({super.passwords, super.adminEmails});

  @override
  Future<Result<void>> signOut({required bool allDevices}) async {
    signOutAllDevices = allDevices;
    // UC-BO-02, 1b: this browser still leaves when Auth cannot be reached.
    setSession(null);
    return const Failed(NoConnection());
  }
}

void main() {
  late FakeAccountRepository accounts;

  setUp(() {
    accounts = FakeAccountRepository(
      passwords: {
        'ana@example.com': 'password',
        'admin@example.com': 'password',
      },
      adminEmails: {'admin@example.com'},
    );
  });

  testWidgets('Sign-in: submitting', (tester) async {
    final slow = _SlowAccounts(
      passwords: {'admin@example.com': 'password'},
      adminEmails: {'admin@example.com'},
    );
    await _pump(tester, accounts: slow);
    await tester.enterText(find.byType(TextField).at(0), 'admin@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'password');
    await tester.pump();
    await tester.tap(find.widgetWithText(HoppdMainButton, 'Sign in'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('Enter on the password signs in', (tester) async {
    await _pump(tester, accounts: accounts);
    await tester.enterText(find.byType(TextField).at(0), 'admin@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'password');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('Overview'), findsWidgets);
  });

  testWidgets('Sign-in: empty form', (tester) async {
    await _pump(tester, accounts: accounts);

    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Continue with Google'), findsNothing);
    expect(find.text('Create an account'), findsNothing);
    expect(find.text('Forgot password?'), findsNothing);
  });

  testWidgets(
    'R-BO-02: Google, sign-up and recovering a password are not offered',
    (tester) async {
      await _pump(tester, accounts: accounts);

      expect(find.textContaining('Google'), findsNothing);
      expect(find.textContaining('Create'), findsNothing);
      expect(find.textContaining('Forgot'), findsNothing);
    },
  );

  testWidgets('Sign-in: wrong credentials', (tester) async {
    await _pump(tester, accounts: accounts);
    await _signIn(tester, 'admin@example.com', 'wrong-password');

    expect(
      find.text(
        "That email and password don't match. Check both and try again.",
      ),
      findsOneWidget,
    );
  });

  testWidgets('Sign-in: not an Admin', (tester) async {
    await _pump(tester, accounts: accounts);
    await _signIn(tester, 'ana@example.com', 'password');

    expect(
      find.text(
        "This account can't use the Backoffice. Sign in with an Admin account.",
      ),
      findsOneWidget,
    );
  });

  testWidgets('Sign-in: too many attempts', (tester) async {
    accounts.nextFailure = const LimitReached(code: 'too_many_attempts');
    await _pump(tester, accounts: accounts);
    await _signIn(tester, 'admin@example.com', 'password');

    expect(
      find.text('Too many attempts. Wait a while, then try again.'),
      findsOneWidget,
    );
  });

  testWidgets('Sign-in: no connection keeps what was entered', (tester) async {
    accounts.nextFailure = const NoConnection();
    await _pump(tester, accounts: accounts);
    await _signIn(tester, 'admin@example.com', 'password');

    expect(find.text('No connection. Check it and try again.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('admin@example.com'), findsOneWidget);
  });

  testWidgets('an Admin who signs in opens the first place', (tester) async {
    await _pump(tester, accounts: accounts);
    await _signIn(tester, 'admin@example.com', 'password');

    expect(find.text('Overview'), findsWidgets);
    expect(find.text('admin@example.com'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('the environment always shows, and production looks different', (
    tester,
  ) async {
    await _pump(tester, accounts: accounts, settings: _production);

    expect(find.text('Production'), findsOneWidget);
    expect(find.text('Local'), findsNothing);

    await _signIn(tester, 'admin@example.com', 'password');

    expect(find.text('Overview'), findsWidgets);
    expect(find.text('Production'), findsOneWidget);
    expect(find.text('Local'), findsNothing);
  });

  testWidgets('only places that exist are in the menu', (tester) async {
    await _pump(tester, accounts: accounts);
    await _signIn(tester, 'admin@example.com', 'password');

    expect(find.text('Overview'), findsWidgets);
    expect(find.text('Queues'), findsNothing);
    expect(find.text('Beers and breweries'), findsNothing);
    expect(find.text('History'), findsNothing);
  });

  testWidgets('Sign out returns to sign-in, including without a connection', (
    tester,
  ) async {
    final offline = _LeavesWithoutConnection(
      passwords: {'admin@example.com': 'password'},
      adminEmails: {'admin@example.com'},
    );
    await _pump(tester, accounts: offline);
    await _signIn(tester, 'admin@example.com', 'password');
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsWidgets);
    expect(offline.currentSession, isNull);
  });

  testWidgets(
    'R-BO-03: there is no screen to appoint an Admin or change a password',
    (tester) async {
      await _pump(tester, accounts: accounts);
      await _signIn(tester, 'admin@example.com', 'password');

      expect(find.textContaining('Appoint'), findsNothing);
      expect(find.textContaining('Change password'), findsNothing);
    },
  );

  testWidgets('R-BO-05: the Backoffice is in English at 1,024 and 1,440 px', (
    tester,
  ) async {
    for (final width in [1024.0, 1440.0]) {
      await _pump(tester, accounts: accounts, size: Size(width, 900));
      expect(find.text('Sign in'), findsWidgets);
      expect(find.text('Email'), findsOneWidget);
    }
  });

  testWidgets(
    'UC-BO-01, 1a: no connection keeps the session and offers to try again',
    (tester) async {
      final admins = FakeAdminRepository()..nextFailure = const NoConnection();
      accounts.setSession(
        const Session(
          userId: 'admin-1',
          isAdmin: true,
          email: 'admin@example.com',
        ),
      );
      await _pump(tester, accounts: accounts, admins: admins);

      expect(
        find.text('No connection. Check it and try again.'),
        findsOneWidget,
      );
      expect(find.text('Local'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Overview'), findsNothing);
      expect(accounts.currentSession?.email, 'admin@example.com');

      admins.nextFailure = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('Overview'), findsWidgets);
    },
  );

  testWidgets('an Admin who is still signed in skips the form', (tester) async {
    accounts.setSession(
      const Session(
        userId: 'admin-1',
        isAdmin: true,
        email: 'admin@example.com',
      ),
    );
    await _pump(tester, accounts: accounts);

    expect(find.text('Overview'), findsWidgets);
    expect(find.text('Email'), findsNothing);
  });

  testWidgets(
    'R-BO-04: an account that stops being an Admin returns to sign-in',
    (tester) async {
      accounts.setSession(
        const Session(
          userId: 'admin-1',
          isAdmin: true,
          email: 'admin@example.com',
        ),
      );
      await _pump(tester, accounts: accounts);
      accounts.setSession(
        const Session(
          userId: 'admin-1',
          isAdmin: false,
          email: 'admin@example.com',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sign in'), findsWidgets);
    },
  );

  testWidgets('R-BO-01: it stays closed away from localhost', (tester) async {
    await _pump(tester, accounts: accounts, runningOnLocalhost: false);

    expect(find.text('The Backoffice runs only on localhost'), findsOneWidget);
    expect(find.text('Local'), findsOneWidget);
    expect(find.text('Email'), findsNothing);
  });

  testWidgets('R-BO-01: a saved session away from localhost stays closed', (
    tester,
  ) async {
    final admins = FakeAdminRepository()..nextFailure = const NoConnection();
    accounts.setSession(
      const Session(
        userId: 'admin-1',
        isAdmin: true,
        email: 'admin@example.com',
      ),
    );
    await _pump(
      tester,
      accounts: accounts,
      admins: admins,
      runningOnLocalhost: false,
    );

    expect(find.text('The Backoffice runs only on localhost'), findsOneWidget);
    expect(find.text('Local'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Overview'), findsNothing);
  });
}
