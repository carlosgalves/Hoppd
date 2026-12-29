import 'package:data_remote/data_remote.dart';
import 'package:hoppd/app/config.dart';
import 'package:hoppd/app/dependencies.dart';
import 'package:hoppd/app/new_reference.dart';
import 'package:hoppd/device/preferences.dart';

/// Creates the web app's dependencies. Does not import `data_local`.
Future<Dependencies> createDependencies(Config config) async {
  await startRemote(
    url: config.supabaseUrl,
    publishableKey: config.supabasePublishableKey,
  );
  return Dependencies(
    apiClient: ApiClient(
      transport: const _UnimplementedTransport(),
      wait: Future<void>.delayed,
      newReference: newReference,
    ),
    accounts: RemoteAccountRepository(remoteClient),
    catalog: RemoteCatalogRepository(remoteClient, newReference: newReference),
    catalogViews: await DeviceCatalogViewStore.open(),
    ratings: RemoteRatingRepository(remoteClient, newReference: newReference),
  );
}

class _UnimplementedTransport implements ApiTransport {
  const new();

  @override
  Future<ApiResponse> send(ApiRequest request) {
    throw UnimplementedError('No feature calls the API client yet');
  }
}
