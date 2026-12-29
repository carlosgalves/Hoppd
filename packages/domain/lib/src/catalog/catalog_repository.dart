import 'package:domain/core.dart';
import 'package:domain/src/catalog/catalog_beer.dart';

/// Reads verified beers for Home.
abstract class CatalogRepository {
  /// The next page after [afterName] and [afterId], or the first page.
  Future<Result<CatalogBeerPage>> listVerifiedBeers({
    String? afterName,
    String? afterId,
  });
}
