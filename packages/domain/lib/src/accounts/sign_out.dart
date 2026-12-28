import 'package:domain/core.dart';
import 'package:domain/src/accounts/account_repository.dart';

/// Signs out of this device, or of all of them (UC-ACC-08).
class SignOut {
  const new(this._accounts);

  final AccountRepository _accounts;

  Future<Result<void>> call({required bool allDevices}) {
    return _accounts.signOut(allDevices: allDevices);
  }
}
