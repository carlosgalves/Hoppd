part of 'home_bloc.dart';

sealed class HomeState extends Equatable {
  const new({required this.view});

  final CatalogView view;
}

final class HomeLoading extends HomeState {
  const new({required super.view});

  @override
  List<Object?> get props => [view];
}

final class HomeEmpty extends HomeState {
  const new({required super.view, required this.totalCount});

  final int totalCount;

  @override
  List<Object?> get props => [view, totalCount];
}

final class HomeFailed extends HomeState {
  const new({required super.view, required this.failure});

  final Failure failure;

  @override
  List<Object?> get props => [view, failure];
}

final class HomeLoaded extends HomeState {
  const new({
    required super.view,
    required this.beers,
    required this.totalCount,
    required this.hasMore,
    this.isLoadingMore = false,
    this.loadMoreFailure,
    this.beerToOpen,
    this.scores = const {},
    this.ownOverall = const {},
  });

  final List<CatalogBeer> beers;
  final int totalCount;
  final bool hasMore;
  final bool isLoadingMore;
  final Failure? loadMoreFailure;
  final String? beerToOpen;
  final Map<String, BeerScores> scores;
  final Map<String, double> ownOverall;

  HomeLoaded copyWith({
    CatalogView? view,
    List<CatalogBeer>? beers,
    int? totalCount,
    bool? hasMore,
    bool? isLoadingMore,
    Failure? loadMoreFailure,
    String? beerToOpen,
    Map<String, BeerScores>? scores,
    Map<String, double>? ownOverall,
    bool clearLoadMoreFailure = false,
    bool clearBeerToOpen = false,
  }) {
    return HomeLoaded(
      view: view ?? this.view,
      beers: beers ?? this.beers,
      totalCount: totalCount ?? this.totalCount,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreFailure: clearLoadMoreFailure
          ? null
          : loadMoreFailure ?? this.loadMoreFailure,
      beerToOpen: clearBeerToOpen ? null : beerToOpen ?? this.beerToOpen,
      scores: scores ?? this.scores,
      ownOverall: ownOverall ?? this.ownOverall,
    );
  }

  @override
  List<Object?> get props => [
    view,
    beers,
    totalCount,
    hasMore,
    isLoadingMore,
    loadMoreFailure,
    beerToOpen,
    scores,
    ownOverall,
  ];
}
