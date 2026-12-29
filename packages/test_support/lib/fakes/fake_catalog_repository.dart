import 'package:domain/catalog.dart';
import 'package:domain/core.dart';

/// An in-memory [CatalogRepository] for tests.
class FakeCatalogRepository implements CatalogRepository {
  FakeCatalogRepository({
    List<CatalogBeer>? beers,
    List<CatalogBeerDetail>? details,
    this.pageSize = catalogPageSize,
  }) : beers = beers ?? [],
       details = details ?? [];

  final List<CatalogBeer> beers;
  final List<CatalogBeerDetail> details;
  final int pageSize;
  Failure? nextFailure;
  Failure? nextLoadMoreFailure;
  Failure? nextDetailFailure;
  int listCalls = 0;
  int detailCalls = 0;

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

  @override
  Future<Result<CatalogBeerDetail>> getVerifiedBeer(String id) async {
    detailCalls++;
    final failure = nextDetailFailure;
    nextDetailFailure = null;
    if (failure != null) return Failed(failure);

    for (final beer in details) {
      if (beer.id == id) return Ok(beer);
    }
    for (final beer in beers) {
      if (beer.id == id) return Ok(fakeCatalogBeerDetailFromCard(beer));
    }
    return const Failed(NotFound());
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

/// A page built from a Home card, for tests that only open a beer.
CatalogBeerDetail fakeCatalogBeerDetailFromCard(CatalogBeer beer) {
  return CatalogBeerDetail(
    id: beer.id,
    displayName: beer.displayName,
    brewery: CatalogBreweryName(
      id: 'brewery-${beer.id}',
      displayName: beer.breweryName,
    ),
    familyNameEnglish: beer.familyNameEnglish,
    familyNamePortuguese: beer.familyNamePortuguese,
    styleNameEnglish: beer.styleNameEnglish,
    styleNamePortuguese: beer.styleNamePortuguese,
    countryCode: beer.countryCode,
    countryNameEnglish: beer.countryNameEnglish,
    countryNamePortuguese: beer.countryNamePortuguese,
    abv: beer.abv,
    imageName: beer.imageName,
  );
}

/// Invented beer details for the beer page.
CatalogBeerDetail fakeCatalogBeerDetail({
  required String id,
  required String displayName,
  String? originalName,
  String breweryName = 'North Pier Brewing',
  List<CatalogBreweryName> collaborators = const [],
  String familyNameEnglish = 'Pale Lager',
  String? familyNamePortuguese = 'Lager clara',
  String? styleNameEnglish = 'Pilsner',
  String? styleNamePortuguese = 'Pilsner',
  String countryCode = 'PT',
  String countryNameEnglish = 'Portugal',
  String? countryNamePortuguese = 'Portugal',
  double abv = 5.2,
  double? ibu = 32,
  List<CatalogNamedDetail> vessels = const [
    CatalogNamedDetail(nameEnglish: 'Bottle', namePortuguese: 'Garrafa'),
  ],
  List<CatalogNamedDetail> propertyTags = const [],
  String? descriptionEnglish = 'A dry pilsner with a firm bitterness.',
  String? descriptionPortuguese = 'Uma pilsner seca, com amargor firme.',
  String? imageName,
}) {
  return CatalogBeerDetail(
    id: id,
    displayName: displayName,
    originalName: originalName,
    brewery: CatalogBreweryName(id: 'brewery-$id', displayName: breweryName),
    collaborators: collaborators,
    familyNameEnglish: familyNameEnglish,
    familyNamePortuguese: familyNamePortuguese,
    styleNameEnglish: styleNameEnglish,
    styleNamePortuguese: styleNamePortuguese,
    countryCode: countryCode,
    countryNameEnglish: countryNameEnglish,
    countryNamePortuguese: countryNamePortuguese,
    abv: abv,
    ibu: ibu,
    vessels: vessels,
    propertyTags: propertyTags,
    descriptionEnglish: descriptionEnglish,
    descriptionPortuguese: descriptionPortuguese,
    imageName: imageName,
  );
}
