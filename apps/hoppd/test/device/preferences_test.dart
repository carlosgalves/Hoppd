import 'package:domain/catalog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoppd/device/preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('R-CAT-51: nothing is chosen until someone chooses', () async {
    final store = await DeviceCatalogViewStore.open();
    expect(await store.read(), isNull);
  });

  test(
    'US-CAT-01, 01.11: the list or grid is still chosen after closing Hoppd',
    () async {
      for (final view in CatalogView.values) {
        await (await DeviceCatalogViewStore.open()).save(view);
        final reopened = await DeviceCatalogViewStore.open();
        expect(await reopened.read(), view);
      }
    },
  );
}
