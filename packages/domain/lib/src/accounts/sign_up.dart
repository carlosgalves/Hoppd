import 'package:domain/core.dart';
import 'package:domain/src/accounts/account_repository.dart';
import 'package:domain/src/accounts/password.dart';
import 'package:domain/src/accounts/username.dart';

/// Creates an account with email (UC-ACC-01).
class SignUp {
  const new(this._accounts);

  final AccountRepository _accounts;

  Future<Result<void>> call({
    required String email,
    required String password,
    required String username,
    required bool isAdult,
    required String platform,
    String? turnstileToken,
  }) async {
    final checkedUsername = Username.check(username);
    if (checkedUsername is UsernameNotAllowed) {
      return const Failed(BreaksRule(code: 'username_not_allowed'));
    }
    final checkedPassword = Password.check(password);
    if (checkedPassword is PasswordNotAllowed) {
      return const Failed(BreaksRule(code: 'password_not_allowed'));
    }
    if (!isAdult) {
      return const Failed(BreaksRule(code: 'not_adult'));
    }
    return await _accounts.signUp(
      email: email,
      password: password,
      username: username,
      isAdult: isAdult,
      platform: platform,
      turnstileToken: turnstileToken,
    );
  }
}
