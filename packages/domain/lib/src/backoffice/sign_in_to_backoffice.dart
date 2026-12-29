import 'package:domain/accounts.dart';
import 'package:domain/core.dart';
import 'package:domain/src/backoffice/admin_repository.dart';

/// Signs in to the Backoffice (UC-BO-01).
class SignInToBackoffice {
  const new(this._accounts, this._admins);

  final AccountRepository _accounts;
  final AdminRepository _admins;

  Future<Result<void>> call({
    required String email,
    required String password,
  }) async {
    final result = await _accounts.signIn(email: email, password: password);
    if (result is Failed<void>) return result;

    return await _keepOnlyAdmin();
  }

  Future<Result<void>> _keepOnlyAdmin() async {
    final session = _accounts.currentSession;
    // R-BO-02: only an Admin account. The usual message is for a wrong password.
    if (session == null || !session.isAdmin) {
      await _accounts.signOut(allDevices: false);
      return const Failed(BreaksRule(code: 'cannot_use_backoffice'));
    }

    final allowed = await _admins.isAdmin();
    switch (allowed) {
      case Failed(:final failure):
        await _accounts.signOut(allDevices: false);
        return Failed(failure);
      case Ok(:final value) when !value:
        await _accounts.signOut(allDevices: false);
        return const Failed(BreaksRule(code: 'cannot_use_backoffice'));
      case Ok():
        return const Ok(null);
    }
  }
}
