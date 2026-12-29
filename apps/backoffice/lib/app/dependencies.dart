import 'package:data_remote/data_remote.dart';
import 'package:domain/accounts.dart';
import 'package:domain/backoffice.dart';

/// The repositories the Backoffice needs.
class Dependencies {
  const new({required this.accounts, required this.admins});

  final AccountRepository accounts;
  final AdminRepository admins;
}

/// Starts Supabase and the repositories.
Future<Dependencies> createDependencies({
  required String url,
  required String publishableKey,
}) async {
  await startRemote(url: url, publishableKey: publishableKey);
  return Dependencies(
    accounts: RemoteAccountRepository(remoteClient),
    admins: RemoteAdminRepository(remoteClient),
  );
}
