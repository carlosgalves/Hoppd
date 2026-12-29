import 'dart:async';

import 'package:domain/accounts.dart';
import 'package:domain/backoffice.dart';
import 'package:domain/core.dart';
import 'package:test/test.dart';

void main() {
  test(
    'UC-BO-01, 1a: an Admin who is still signed in stays signed in',
    () async {
      final accounts = _Accounts()
        ..session = const Session(
          userId: 'admin-1',
          isAdmin: true,
          email: 'admin@example.com',
        );
      final restore = RestoreBackofficeSession(accounts, _Admins());

      final result = await restore();

      expect(result, isA<Ok<Session?>>());
      expect((result as Ok<Session?>).value?.email, 'admin@example.com');
    },
  );

  test('R-BO-04: after the role is removed, a renewed session returns to signing in', () async {
    final accounts = _Accounts()
      ..session = const Session(
        userId: 'admin-1',
        isAdmin: true,
        email: 'admin@example.com',
      );
    final restore = RestoreBackofficeSession(
      accounts,
      _Admins()..allowed = false,
    );

    final result = await restore();

    expect(result, const Ok<Session?>(null));
    expect(accounts.currentSession, isNull);
  });

  test('R-BO-04: no connection keeps the Admin signed in', () async {
    final accounts = _Accounts()
      ..session = const Session(
        userId: 'admin-1',
        isAdmin: true,
        email: 'admin@example.com',
      );
    final restore = RestoreBackofficeSession(
      accounts,
      _Admins()..failure = const NoConnection(),
    );

    final result = await restore();

    expect(result, isA<Failed<Session?>>());
    expect((result as Failed<Session?>).failure, const NoConnection());
    expect(accounts.currentSession?.email, 'admin@example.com');
  });
}

class _Accounts implements AccountRepository {
  Session? session;
  final _sessions = StreamController<Session?>.broadcast();

  @override
  Session? get currentSession => session;

  @override
  Stream<Session?> watchSession() async* {
    yield session;
    yield* _sessions.stream;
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
  }) async => const Ok(null);

  @override
  Future<Result<void>> signOut({required bool allDevices}) async {
    session = null;
    _sessions.add(null);
    return const Ok(null);
  }
}

class _Admins implements AdminRepository {
  bool allowed = true;
  Failure? failure;

  @override
  Future<Result<bool>> isAdmin() async {
    if (failure != null) return Failed(failure!);
    return Ok(allowed);
  }
}
