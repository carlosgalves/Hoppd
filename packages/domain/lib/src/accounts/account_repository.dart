import 'package:domain/core.dart';
import 'package:domain/src/accounts/session.dart';

/// Signing up, in and out, and whether a username is free.
abstract class AccountRepository {
  /// The current session, and later changes.
  Stream<Session?> watchSession();

  /// The session now, if there is one.
  Session? get currentSession;

  Future<Result<bool>> usernameIsFree(String username);

  Future<Result<void>> signUp({
    required String email,
    required String password,
    required String username,
    required bool isAdult,
    required String platform,
    String? turnstileToken,
  });

  Future<Result<void>> signIn({
    required String email,
    required String password,
  });

  Future<Result<void>> signOut({required bool allDevices});
}
