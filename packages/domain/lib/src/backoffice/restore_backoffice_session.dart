import 'package:domain/accounts.dart';
import 'package:domain/core.dart';
import 'package:domain/src/backoffice/admin_repository.dart';

/// Keeps an Admin signed in, or returns to sign-in (UC-BO-01, 1a; R-BO-04).
class RestoreBackofficeSession {
  const new(this._accounts, this._admins);

  final AccountRepository _accounts;
  final AdminRepository _admins;

  Future<Result<Session?>> call() async {
    final session = _accounts.currentSession;
    if (session == null) return const Ok(null);

    if (!session.isAdmin) {
      await _accounts.signOut(allDevices: false);
      return const Ok(null);
    }

    final allowed = await _admins.isAdmin();
    switch (allowed) {
      case Failed(:final failure):
        // R-BO-04: a check that could not be made is not a sign-out.
        return Failed(failure);
      case Ok(:final value) when !value:
        await _accounts.signOut(allDevices: false);
        return const Ok(null);
      case Ok():
        return Ok(session);
    }
  }
}
