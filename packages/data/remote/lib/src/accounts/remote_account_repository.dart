import 'dart:async';

import 'package:data_remote/src/accounts/admin_role.dart';
import 'package:domain/accounts.dart';
import 'package:domain/core.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide Session;

/// Signs up, in and out through Supabase.
class RemoteAccountRepository implements AccountRepository {
  RemoteAccountRepository(this._client) {
    _subscription = _client.auth.onAuthStateChange.listen((_) {
      _sessions.add(currentSession);
    });
  }

  final SupabaseClient _client;
  final _sessions = StreamController<Session?>.broadcast();
  late final StreamSubscription<AuthState> _subscription;

  @override
  Session? get currentSession {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return Session(
      userId: user.id,
      isAdmin: isAdminRole(user.appMetadata),
      email: user.email ?? '',
    );
  }

  @override
  Stream<Session?> watchSession() async* {
    yield currentSession;
    yield* _sessions.stream;
  }

  @override
  Future<Result<bool>> usernameIsFree(String username) async {
    try {
      final free = await _client.rpc<bool>(
        'username_is_free',
        params: {'p_username': username},
      );
      return Ok(free);
    } on PostgrestException catch (error) {
      if (error.message.contains('too_many_attempts')) {
        return const Failed(LimitReached(code: 'too_many_attempts'));
      }
      return const Failed(NoConnection());
    } on Exception {
      return const Failed(NoConnection());
    }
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
    try {
      final response = await _client.functions.invoke(
        'sign_up',
        body: {
          'email': email,
          'password': password,
          'username': username,
          'is_adult': isAdult,
          'platform': platform,
          if (turnstileToken != null) 'turnstile_token': turnstileToken,
        },
      );
      if (response.status >= 400) {
        return Failed(_failureFromFunction(response.status, response.data));
      }
    } on FunctionException catch (error) {
      return Failed(_failureFromFunction(error.status, error.details));
    } on Exception {
      // The answer may have been lost after the account was made.
      final signedIn = await signIn(email: email, password: password);
      if (signedIn is Ok<void>) return signedIn;
      return const Failed(NoConnection());
    }

    return await signIn(email: email, password: password);
  }

  @override
  Future<Result<void>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
      return const Ok(null);
    } on AuthException catch (error) {
      if (error.statusCode == '429' ||
          error.code == 'over_request_rate_limit') {
        return const Failed(LimitReached(code: 'too_many_attempts'));
      }
      return const Failed(BreaksRule(code: 'wrong_credentials'));
    } on Exception {
      return const Failed(NoConnection());
    }
  }

  @override
  Future<Result<void>> signOut({required bool allDevices}) async {
    try {
      await _client.auth.signOut(
        scope: allDevices ? SignOutScope.global : SignOutScope.local,
      );
      return const Ok(null);
    } on Exception {
      if (allDevices) {
        try {
          await _client.auth.signOut();
        } on Exception {
          // This device still leaves the session locally if Auth cannot.
        }
        return const Failed(BreaksRule(code: 'others_still_signed_in'));
      }
      try {
        await _client.auth.signOut();
      } on Exception {
        // Local sign-out is best effort when there is no connection.
      }
      if (_client.auth.currentSession != null) {
        return const Failed(Unexpected(reference: ''));
      }
      return const Ok(null);
    }
  }

  Failure _failureFromFunction(int status, Object? data) {
    final body = data is Map
        ? data.map((key, value) => MapEntry(key.toString(), value))
        : const <String, Object?>{};
    final code = body['code'] as String?;
    if (status == 429) {
      return LimitReached(code: code ?? 'too_many_attempts');
    }
    if (status == 502) return const OutsideServiceFailed();
    if (status == 422 && code != null) return BreaksRule(code: code);
    return const Unexpected(reference: '');
  }

  Future<void> dispose() async {
    await _subscription.cancel();
    await _sessions.close();
  }
}
