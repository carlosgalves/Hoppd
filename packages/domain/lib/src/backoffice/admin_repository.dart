import 'package:domain/core.dart';

/// Whether the current session is an Admin, checked on the server (R-BO-02).
abstract class AdminRepository {
  Future<Result<bool>> isAdmin();
}
