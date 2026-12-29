part of 'search_bloc.dart';

/// Which results Search shows (R-CAT-53).
enum CatalogSearchKind { all, beers, breweries }

sealed class SearchState extends Equatable {
  const new({required this.view, required this.query, required this.kind});

  final CatalogView view;
  final String query;
  final CatalogSearchKind kind;
}

final class SearchBeforeTyping extends SearchState {
  const new({
    required super.view,
    super.query = '',
    super.kind = CatalogSearchKind.all,
  });

  @override
  List<Object?> get props => [view, query, kind];
}

final class SearchLoading extends SearchState {
  const new({required super.view, required super.query, required super.kind});

  @override
  List<Object?> get props => [view, query, kind];
}

final class SearchNothingFound extends SearchState {
  const new({required super.view, required super.query, required super.kind});

  @override
  List<Object?> get props => [view, query, kind];
}

final class SearchFailed extends SearchState {
  const new({
    required super.view,
    required super.query,
    required super.kind,
    required this.failure,
  });

  final Failure failure;

  @override
  List<Object?> get props => [view, query, kind, failure];
}

final class SearchLoaded extends SearchState {
  const new({
    required super.view,
    required super.query,
    required super.kind,
    required this.beers,
    required this.breweries,
    required this.beerCount,
    required this.breweryCount,
    required this.hasMoreBeers,
    required this.hasMoreBreweries,
    this.isLoadingMore = false,
    this.loadMoreFailure,
    this.beerToOpen,
    this.breweryToOpen,
    this.scores = const {},
    this.ownOverall = const {},
  });

  final List<CatalogBeer> beers;
  final List<CatalogBrewery> breweries;
  final int beerCount;
  final int breweryCount;
  final bool hasMoreBeers;
  final bool hasMoreBreweries;
  final bool isLoadingMore;
  final Failure? loadMoreFailure;
  final String? beerToOpen;
  final String? breweryToOpen;
  final Map<String, BeerScores> scores;
  final Map<String, double> ownOverall;

  /// Breweries shown under All, at most 3 (R-CAT-54).
  List<CatalogBrewery> get previewBreweries =>
      breweries.take(catalogSearchBreweryPreview).toList();

  SearchLoaded copyWith({
    CatalogView? view,
    String? query,
    CatalogSearchKind? kind,
    List<CatalogBeer>? beers,
    List<CatalogBrewery>? breweries,
    int? beerCount,
    int? breweryCount,
    bool? hasMoreBeers,
    bool? hasMoreBreweries,
    bool? isLoadingMore,
    Failure? loadMoreFailure,
    String? beerToOpen,
    String? breweryToOpen,
    Map<String, BeerScores>? scores,
    Map<String, double>? ownOverall,
    bool clearLoadMoreFailure = false,
    bool clearBeerToOpen = false,
    bool clearBreweryToOpen = false,
  }) {
    return SearchLoaded(
      view: view ?? this.view,
      query: query ?? this.query,
      kind: kind ?? this.kind,
      beers: beers ?? this.beers,
      breweries: breweries ?? this.breweries,
      beerCount: beerCount ?? this.beerCount,
      breweryCount: breweryCount ?? this.breweryCount,
      hasMoreBeers: hasMoreBeers ?? this.hasMoreBeers,
      hasMoreBreweries: hasMoreBreweries ?? this.hasMoreBreweries,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreFailure: clearLoadMoreFailure
          ? null
          : loadMoreFailure ?? this.loadMoreFailure,
      beerToOpen: clearBeerToOpen ? null : beerToOpen ?? this.beerToOpen,
      breweryToOpen: clearBreweryToOpen
          ? null
          : breweryToOpen ?? this.breweryToOpen,
      scores: scores ?? this.scores,
      ownOverall: ownOverall ?? this.ownOverall,
    );
  }

  @override
  List<Object?> get props => [
    view,
    query,
    kind,
    beers,
    breweries,
    beerCount,
    breweryCount,
    hasMoreBeers,
    hasMoreBreweries,
    isLoadingMore,
    loadMoreFailure,
    beerToOpen,
    breweryToOpen,
    scores,
    ownOverall,
  ];
}
