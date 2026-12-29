import 'package:domain/backoffice.dart';
import 'package:domain/core.dart';

/// An in-memory [AdminRepository] for tests.
class FakeAdminRepository implements AdminRepository {
  FakeAdminRepository({this.allowed = true});

  bool allowed;
  Failure? nextFailure;

  @override
  Future<Result<bool>> isAdmin() async {
    if (nextFailure != null) return Failed(nextFailure!);
    return Ok(allowed);
  }
}
