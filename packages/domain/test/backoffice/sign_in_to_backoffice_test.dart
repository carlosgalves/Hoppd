import 'dart:async';

import 'package:domain/accounts.dart';
import 'package:domain/backoffice.dart';
import 'package:domain/core.dart';
import 'package:test/test.dart';

void main() {
  late _FakeAccounts accounts;
  late _FakeAdmins admins;
  late SignInToBackoffice signIn;

  setUp(() {
    accounts = _FakeAccounts(
      passwords: {
        'ana@example.com': 'password',
        'admin@example.com': 'password',
      },
      adminEmails: {'admin@example.com'},
    );
    admins = _FakeAdmins();
    signIn = SignInToBackoffice(accounts, admins);
  });

  test('R-BO-02: only a session whose app_metadata has the Admin role counts as an Admin', () async {
    final result = await signIn(
      email: 'admin@example.com',
      password: 'password',
    );

      expect(result, isA<Ok<void>>());
      expect(accounts.currentSession?.isAdmin, isTrue);
  });

  test(
    'R-BO-02: a User with the right password is signed out and refused',
    () async {
      final result = await signIn(
        email: 'ana@example.com',
        password: 'password',
      );

      expect(result, isA<Failed<void>>());
      expect(
        (result as Failed<void>).failure,
        const BreaksRule(code: 'cannot_use_backoffice'),
      );
      expect(accounts.currentSession, isNull);
    },
  );

  test(
    'R-BO-02: a wrong password never says the account is an Admin',
    () async {
      final result = await signIn(
        email: 'admin@example.com',
        password: 'wrong-password',
      );

      expect(result, isA<Failed<void>>());
      expect(
        (result as Failed<void>).failure,
        const BreaksRule(code: 'wrong_credentials'),
      );
      expect(accounts.currentSession, isNull);
    },
  );

  test('R-BO-02: the server check can still refuse an Admin session', () async {
    admins.allowed = false;

    final result = await signIn(
      email: 'admin@example.com',
      password: 'password',
    );

    expect(result, isA<Failed<void>>());
    expect(
      (result as Failed<void>).failure,
      const BreaksRule(code: 'cannot_use_backoffice'),
    );
    expect(accounts.currentSession, isNull);
  });
}

class _FakeAccounts implements AccountRepository {
  _FakeAccounts({required this.passwords, required this.adminEmails});

  final Map<String, String> passwords;
  final Set<String> adminEmails;
  Session? _session;
  final _sessions = StreamController<Session?>.broadcast();

  @override
  Session? get currentSession => _session;

  @override
  Stream<Session?> watchSession() async* {
    yield _session;
    yield* _sessions.stream;
  }

  void _set(Session? session) {
    _session = session;
    _sessions.add(session);
  }

  @override
  Future<Result<bool>> usernameIsFree(String username) async => const Ok(true);

  @override
  Future<Result<void>> signUp({
    required String email,
    required String password,
    required String username,
    required bool isAdult,
    required String platform,
    String? turnstileToken,
  }) async => const Ok(null);

  @override
  Future<Result<void>> signIn({
    required String email,
    required String password,
  }) async {
    final stored = passwords[email.toLowerCase()];
    if (stored == null || stored != password) {
      return const Failed(BreaksRule(code: 'wrong_credentials'));
    }
    _set(
      Session(
        userId: 'user-1',
        isAdmin: adminEmails.contains(email.toLowerCase()),
        email: email,
      ),
    );
    return const Ok(null);
  }

  @override
  Future<Result<void>> signOut({required bool allDevices}) async {
    _set(null);
    return const Ok(null);
  }
}

class _FakeAdmins implements AdminRepository {
  bool allowed = true;
  Failure? nextFailure;

  @override
  Future<Result<bool>> isAdmin() async {
    if (nextFailure != null) return Failed(nextFailure!);
    return Ok(allowed);
  }
}
