import 'package:domain/backoffice.dart';
import 'package:domain/core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Asks the server whether the current session is an Admin.
class RemoteAdminRepository implements AdminRepository {
  const new(this._client);

  final SupabaseClient _client;

  @override
  Future<Result<bool>> isAdmin() async {
    try {
      final allowed = await _client.rpc<bool>('caller_is_admin');
      return Ok(allowed);
    } on PostgrestException {
      return const Failed(NotFound());
    } on Exception {
      return const Failed(NoConnection());
    }
  }
}
