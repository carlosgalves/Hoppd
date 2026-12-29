import 'dart:async';

import 'package:domain/accounts.dart';
import 'package:domain/core.dart';

/// An in-memory [AccountRepository] for tests.
class FakeAccountRepository implements AccountRepository {
  FakeAccountRepository({
    this.takenUsernames = const {},
    this.takenEmails = const {},
    this.adminEmails = const {},
    Map<String, String>? passwords,
  }) : passwords = passwords ?? {};

  final Set<String> takenUsernames;
  final Set<String> takenEmails;
  final Set<String> adminEmails;
  final Map<String, String> passwords;

  final _sessions = StreamController<Session?>.broadcast();
  Session? _session;
  Failure? nextFailure;
  int signUpCalls = 0;
  int signInCalls = 0;
  bool signOutAllDevices = false;

  @override
  Session? get currentSession => _session;

  @override
  Stream<Session?> watchSession() async* {
    yield _session;
    yield* _sessions.stream;
  }

  void setSession(Session? session) {
    _session = session;
    _sessions.add(session);
  }

  @override
  Future<Result<bool>> usernameIsFree(String username) async {
    if (nextFailure != null) return Failed(nextFailure!);
    final taken = takenUsernames.any(
      (name) => name.toLowerCase() == username.toLowerCase(),
    );
    return Ok(!taken);
  }

  @override
  Future<Result<void>> signUp({
    required String email,
    required String password,
    required String username,
    required bool isAdult,
    required String platform,
    String? turnstileToken,
  }) async {
    signUpCalls++;
    if (nextFailure != null) return Failed(nextFailure!);
    if (takenEmails.any(
      (value) => value.toLowerCase() == email.toLowerCase(),
    )) {
      return const Failed(BreaksRule(code: 'email_taken'));
    }
    if (takenUsernames.any(
      (name) => name.toLowerCase() == username.toLowerCase(),
    )) {
      return const Failed(BreaksRule(code: 'username_taken'));
    }
    setSession(Session(userId: 'user-1', isAdmin: false, email: email));
    passwords[email.toLowerCase()] = password;
    return const Ok(null);
  }

  @override
  Future<Result<void>> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    if (nextFailure != null) return Failed(nextFailure!);
    final stored = passwords[email.toLowerCase()];
    if (stored == null || stored != password) {
      return const Failed(BreaksRule(code: 'wrong_credentials'));
    }
    setSession(
      Session(
        userId: 'user-1',
        isAdmin: adminEmails.any(
          (value) => value.toLowerCase() == email.toLowerCase(),
        ),
        email: email,
      ),
    );
    return const Ok(null);
  }

  @override
  Future<Result<void>> signOut({required bool allDevices}) async {
    signOutAllDevices = allDevices;
    if (nextFailure != null && allDevices) {
      setSession(null);
      return Failed(nextFailure!);
    }
    if (nextFailure != null) {
      return Failed(nextFailure!);
    }
    setSession(null);
    return const Ok(null);
  }
}
