import 'package:domain/core.dart';
import 'package:domain/src/accounts/account_repository.dart';

/// Signs in with email (UC-ACC-03).
class SignIn {
  const new(this._accounts);

  final AccountRepository _accounts;

  Future<Result<void>> call({
    required String email,
    required String password,
  }) async {
    final result = await _accounts.signIn(email: email, password: password);
    if (result is Failed<void>) return result;

    final session = _accounts.currentSession;
    // R-ACC-21: an Admin account works only in the Backoffice.
    if (session != null && session.isAdmin) {
      await _accounts.signOut(allDevices: false);
      return const Failed(BreaksRule(code: 'admin_only_backoffice'));
    }
    return result;
  }
}
