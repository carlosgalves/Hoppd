import 'package:domain/catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Language, theme and the list or grid choice, kept only on this device.
class DeviceCatalogViewStore implements CatalogViewStore {
  DeviceCatalogViewStore(this._preferences);

  static const key = 'catalogView';

  final SharedPreferencesWithCache _preferences;

  /// Opens the cache used for Home's view, and later for language and theme.
  static Future<DeviceCatalogViewStore> open() async {
    final preferences = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(allowList: {key}),
    );
    return DeviceCatalogViewStore(preferences);
  }

  @override
  Future<CatalogView?> read() async {
    return switch (_preferences.getString(key)) {
      'list' => CatalogView.list,
      'grid' => CatalogView.grid,
      _ => null,
    };
  }

  @override
  Future<void> save(CatalogView view) {
    return _preferences.setString(key, view.name);
  }
}
