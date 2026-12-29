import 'package:domain/catalog.dart';
import 'package:domain/core.dart';

/// An in-memory [CatalogRepository] for tests.
class FakeCatalogRepository implements CatalogRepository {
  FakeCatalogRepository({
    List<CatalogBeer>? beers,
    this.pageSize = catalogPageSize,
  }) : beers = beers ?? [];

  final List<CatalogBeer> beers;
  final int pageSize;
  Failure? nextFailure;
  Failure? nextLoadMoreFailure;
  int listCalls = 0;

  @override
  Future<Result<CatalogBeerPage>> listVerifiedBeers({
    String? afterName,
    String? afterId,
  }) async {
    listCalls++;
    final failure = afterId == null ? nextFailure : nextLoadMoreFailure;
    if (afterId == null) {
      nextFailure = null;
    } else {
      nextLoadMoreFailure = null;
    }
    if (failure != null) return Failed(failure);

    var start = 0;
    if (afterId != null) {
      final index = beers.indexWhere((beer) => beer.id == afterId);
      start = index < 0 ? beers.length : index + 1;
    }
    final page = beers.skip(start).take(pageSize).toList();
    return Ok(
      CatalogBeerPage(
        beers: page,
        totalCount: beers.length,
        hasMore: start + page.length < beers.length,
      ),
    );
  }
}

/// An in-memory [CatalogViewStore] for tests.
class FakeCatalogViewStore implements CatalogViewStore {
  FakeCatalogViewStore([this.chosen]);

  CatalogView? chosen;

  @override
  Future<CatalogView?> read() async => chosen;

  @override
  Future<void> save(CatalogView view) async {
    chosen = view;
  }
}

/// Invented beers for Home tests.
CatalogBeer fakeCatalogBeer({
  required String id,
  required String displayName,
  String breweryName = 'North Pier Brewing',
  String familyNameEnglish = 'Pale Lager',
  String? familyNamePortuguese = 'Lager clara',
  String? styleNameEnglish = 'Pilsner',
  String? styleNamePortuguese = 'Pilsner',
  String countryCode = 'PT',
  String countryNameEnglish = 'Portugal',
  String? countryNamePortuguese = 'Portugal',
  double abv = 5.2,
  String? imageName,
}) {
  return CatalogBeer(
    id: id,
    displayName: displayName,
    breweryName: breweryName,
    familyNameEnglish: familyNameEnglish,
    familyNamePortuguese: familyNamePortuguese,
    styleNameEnglish: styleNameEnglish,
    styleNamePortuguese: styleNamePortuguese,
    countryCode: countryCode,
    countryNameEnglish: countryNameEnglish,
    countryNamePortuguese: countryNamePortuguese,
    abv: abv,
    imageName: imageName,
  );
}
