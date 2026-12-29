import 'package:domain/catalog.dart';
import 'package:domain/core.dart';

/// An in-memory [CatalogRepository] for tests.
class FakeCatalogRepository implements CatalogRepository {
  FakeCatalogRepository({
    List<CatalogBeer>? beers,
    List<CatalogBeerDetail>? details,
    List<CatalogBrewery>? breweries,
    this.vessels = fakeVessels,
    this.pageSize = catalogPageSize,
    this.hiddenNames = const {},
  }) : beers = beers ?? [],
       details = details ?? [],
       breweries = breweries ?? [];

  final List<CatalogBeer> beers;
  final List<CatalogBeerDetail> details;
  final List<CatalogBrewery> breweries;
  final List<Vessel> vessels;
  final int pageSize;

  /// Original names and aliases by ID. They match, and are never shown.
  final Map<String, List<String>> hiddenNames;
  Failure? nextFailure;
  Failure? nextLoadMoreFailure;
  Failure? nextDetailFailure;
  Failure? nextVesselsFailure;
  int listCalls = 0;
  int detailCalls = 0;
  int searchCalls = 0;
  CompleterGate? searchGate;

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

  @override
  Future<Result<List<Vessel>>> getVessels(String beerId) async {
    final failure = nextVesselsFailure;
    nextVesselsFailure = null;
    if (failure != null) return Failed(failure);
    return Ok(vessels);
  }

  @override
  Future<Result<CatalogBeerPage>> searchVerifiedBeers({
    required String query,
    int? afterRank,
    String? afterName,
    String? afterId,
  }) async {
    searchCalls++;
    await searchGate?.wait();
    final failure = afterId == null ? nextFailure : nextLoadMoreFailure;
    if (afterId == null) {
      nextFailure = null;
    } else {
      nextLoadMoreFailure = null;
    }
    if (failure != null) return Failed(failure);

    final matching = [
      for (final beer in beers)
        if (_matchesBeer(beer, query)) beer,
    ];
    var start = 0;
    if (afterId != null) {
      final index = matching.indexWhere((beer) => beer.id == afterId);
      start = index < 0 ? matching.length : index + 1;
    }
    final page = matching.skip(start).take(pageSize).toList();
    return Ok(
      CatalogBeerPage(
        beers: page,
        totalCount: matching.length,
        hasMore: start + page.length < matching.length,
      ),
    );
  }

  @override
  Future<Result<CatalogBreweryPage>> searchVerifiedBreweries({
    required String query,
    int limit = catalogPageSize,
    int? afterRank,
    String? afterName,
    String? afterId,
  }) async {
    searchCalls++;
    await searchGate?.wait();
    final failure = afterId == null ? nextFailure : nextLoadMoreFailure;
    if (afterId == null) {
      nextFailure = null;
    } else {
      nextLoadMoreFailure = null;
    }
    if (failure != null) return Failed(failure);

    final matching = [
      for (final brewery in breweries)
        if (_contains(brewery.displayName, query)) brewery,
    ];
    var start = 0;
    if (afterId != null) {
      final index = matching.indexWhere((brewery) => brewery.id == afterId);
      start = index < 0 ? matching.length : index + 1;
    }
    final page = matching.skip(start).take(limit).toList();
    return Ok(
      CatalogBreweryPage(
        breweries: page,
        totalCount: matching.length,
        hasMore: start + page.length < matching.length,
      ),
    );
  }

  bool _matchesBeer(CatalogBeer beer, String query) {
    return _contains(beer.displayName, query) ||
        _contains(beer.breweryName, query) ||
        (hiddenNames[beer.id] ?? const []).any(
          (name) => _contains(name, query),
        );
  }

  bool _contains(String value, String query) {
    return value.toLowerCase().contains(query.trim().toLowerCase());
  }
}

/// Lets a test hold a search until a newer one has started.
class CompleterGate {
  Future<void> Function()? _waiter;

  Future<void> wait() async {
    final waiter = _waiter;
    if (waiter != null) await waiter();
  }

  void hold(Future<void> Function() waiter) {
    _waiter = waiter;
  }

  void release() {
    _waiter = null;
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

/// The Catalog's vessels, for a beer that comes only in cans.
const fakeVessels = [
  Vessel(id: 'bottle', nameEnglish: 'Bottle', namePortuguese: 'Garrafa'),
  Vessel(
    id: 'can',
    nameEnglish: 'Can',
    namePortuguese: 'Lata',
    beerComesInIt: true,
  ),
  Vessel(id: 'draft', nameEnglish: 'Draft', namePortuguese: 'Pressão'),
];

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
  int matchRank = 0,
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
    matchRank: matchRank,
  );
}

/// Invented breweries for Search tests.
CatalogBrewery fakeCatalogBrewery({
  required String id,
  required String displayName,
  String countryCode = 'PT',
  String countryNameEnglish = 'Portugal',
  String? countryNamePortuguese = 'Portugal',
  String? imageName,
  int beerCount = 2,
  int matchRank = 0,
}) {
  return CatalogBrewery(
    id: id,
    displayName: displayName,
    countryCode: countryCode,
    countryNameEnglish: countryNameEnglish,
    countryNamePortuguese: countryNamePortuguese,
    imageName: imageName,
    beerCount: beerCount,
    matchRank: matchRank,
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
