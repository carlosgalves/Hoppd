import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/accounts.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:equatable/equatable.dart';
import 'package:hoppd/presentation/catalog/card_ratings_load.dart';

part 'search_event.dart';
part 'search_state.dart';

/// Search: type, change kind, load more, try again, and switch views.
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc({
    required CatalogRepository catalog,
    required CatalogViewStore views,
    required RatingRepository ratings,
    required AccountRepository accounts,
  }) : _catalog = catalog,
       _views = views,
       _ratings = ratings,
       _accounts = accounts,
       super(const SearchBeforeTyping(view: CatalogView.list)) {
    on<SearchStarted>(_onStarted);
    on<SearchWindowChanged>(_onWindowChanged);
    on<SearchTextChanged>(_onTextChanged);
    on<SearchKindChosen>(_onKindChosen);
    on<SearchRetried>(_onRetried);
    on<SearchMoreAsked>(_onMoreAsked);
    on<SearchViewToggled>(_onViewToggled);
    on<SearchBeerChosen>(_onBeerChosen);
    on<SearchBreweryChosen>(_onBreweryChosen);
    on<SearchPlaceOpened>(_onPlaceOpened);
    on<SearchRatingsRefresh>(_onRatingsRefresh);
  }

  final CatalogRepository _catalog;
  final CatalogViewStore _views;
  final RatingRepository _ratings;
  final AccountRepository _accounts;
  StreamSubscription<Session?>? _sessions;
  CatalogView? _chosen;
  var _isWide = false;
  var _generation = 0;

  /// The search whose next page is on its way, for each kind.
  int? _loadingBeersOf;
  int? _loadingBreweriesOf;
  var _kind = CatalogSearchKind.all;
  var _query = '';

  CatalogView get _view =>
      catalogViewOrDefault(chosen: _chosen, isWide: _isWide);

  Future<void> _onStarted(
    SearchStarted event,
    Emitter<SearchState> emit,
  ) async {
    _sessions ??= _accounts
        .watchSession()
        .distinct()
        .skip(1)
        .listen((_) => add(const SearchRatingsRefresh()));
    _isWide = event.isWide;
    _chosen = await _views.read();
    emit(_withView(state, _view));
  }

  Future<void> _onWindowChanged(
    SearchWindowChanged event,
    Emitter<SearchState> emit,
  ) async {
    _isWide = event.isWide;
    emit(_withView(state, _view));
  }

  Future<void> _onTextChanged(
    SearchTextChanged event,
    Emitter<SearchState> emit,
  ) async {
    _query = event.text;
    final trimmed = event.text.trim();
    if (trimmed.isEmpty) {
      _generation++;
      emit(SearchBeforeTyping(view: _view, query: event.text, kind: _kind));
      return;
    }
    await _search(emit, trimmed);
  }

  Future<void> _onKindChosen(
    SearchKindChosen event,
    Emitter<SearchState> emit,
  ) async {
    _kind = event.kind;
    final current = state;
    if (current is SearchLoaded) {
      emit(current.copyWith(kind: _kind, clearLoadMoreFailure: true));
      await _replaceBreweryPreview(emit);
      return;
    }
    emit(_withKind(current, _kind));
  }

  Future<void> _onRetried(
    SearchRetried event,
    Emitter<SearchState> emit,
  ) async {
    final current = state;
    if (current is SearchLoaded && current.loadMoreFailure != null) {
      await _loadMore(emit);
      return;
    }
    final trimmed = _query.trim();
    if (trimmed.isEmpty) {
      emit(SearchBeforeTyping(view: _view, query: _query, kind: _kind));
      return;
    }
    await _search(emit, trimmed);
  }

  Future<void> _onMoreAsked(
    SearchMoreAsked event,
    Emitter<SearchState> emit,
  ) async {
    await _loadMore(emit);
  }

  Future<void> _onViewToggled(
    SearchViewToggled event,
    Emitter<SearchState> emit,
  ) async {
    final next = _view == CatalogView.list
        ? CatalogView.grid
        : CatalogView.list;
    _chosen = next;
    await _views.save(next);
    emit(_withView(state, next));
  }

  void _onBeerChosen(SearchBeerChosen event, Emitter<SearchState> emit) {
    final current = state;
    if (current is SearchLoaded) {
      emit(current.copyWith(beerToOpen: event.beerId));
    }
  }

  void _onBreweryChosen(SearchBreweryChosen event, Emitter<SearchState> emit) {
    final current = state;
    if (current is SearchLoaded) {
      emit(current.copyWith(breweryToOpen: event.breweryId));
    }
  }

  void _onPlaceOpened(SearchPlaceOpened event, Emitter<SearchState> emit) {
    final current = state;
    if (current is SearchLoaded) {
      emit(current.copyWith(clearBeerToOpen: true, clearBreweryToOpen: true));
    }
  }

  Future<void> _onRatingsRefresh(
    SearchRatingsRefresh event,
    Emitter<SearchState> emit,
  ) async {
    final current = state;
    if (current is! SearchLoaded) return;
    final ratings = await readCardRatings(
      ratings: _ratings,
      accounts: _accounts,
      beerIds: current.beers.map((beer) => beer.id),
    );
    final latest = state;
    if (latest is SearchLoaded) {
      emit(
        latest.copyWith(scores: ratings.scores, ownOverall: ratings.ownOverall),
      );
    }
  }

  @override
  Future<void> close() async {
    await _sessions?.cancel();
    await super.close();
  }

  Future<void> _search(Emitter<SearchState> emit, String query) async {
    final generation = ++_generation;
    emit(SearchLoading(view: _view, query: _query, kind: _kind));
    final beers = await _catalog.searchVerifiedBeers(query: query);
    if (generation != _generation) return;
    if (beers is Failed<CatalogBeerPage>) {
      emit(
        SearchFailed(
          view: _view,
          query: _query,
          kind: _kind,
          failure: beers.failure,
        ),
      );
      return;
    }
    final breweries = await _catalog.searchVerifiedBreweries(
      query: query,
      limit: _kind == CatalogSearchKind.breweries
          ? catalogPageSize
          : catalogSearchBreweryPreview,
    );
    if (generation != _generation) return;
    if (breweries is Failed<CatalogBreweryPage>) {
      emit(
        SearchFailed(
          view: _view,
          query: _query,
          kind: _kind,
          failure: breweries.failure,
        ),
      );
      return;
    }
    final beerPage = (beers as Ok<CatalogBeerPage>).value;
    final breweryPage = (breweries as Ok<CatalogBreweryPage>).value;
    if (beerPage.totalCount == 0 && breweryPage.totalCount == 0) {
      emit(SearchNothingFound(view: _view, query: _query, kind: _kind));
      return;
    }
    // R-CAT-54: a kind without matches isn't shown, so All shows the other one.
    // The choice is kept for the next search.
    final hasMatches = switch (_kind) {
      CatalogSearchKind.all => true,
      CatalogSearchKind.beers => beerPage.totalCount > 0,
      CatalogSearchKind.breweries => breweryPage.totalCount > 0,
    };
    final shownKind = hasMatches ? _kind : CatalogSearchKind.all;
    final ratings = await readCardRatings(
      ratings: _ratings,
      accounts: _accounts,
      beerIds: beerPage.beers.map((beer) => beer.id),
    );
    if (generation != _generation) return;
    emit(
      SearchLoaded(
        view: _view,
        query: _query,
        kind: shownKind,
        beers: beerPage.beers,
        breweries: breweryPage.breweries,
        beerCount: beerPage.totalCount,
        breweryCount: breweryPage.totalCount,
        hasMoreBeers: beerPage.hasMore,
        hasMoreBreweries: breweryPage.totalCount > breweryPage.breweries.length,
        scores: ratings.scores,
        ownOverall: ratings.ownOverall,
      ),
    );
    // Breweries may have been chosen after its preview was asked for.
    await _replaceBreweryPreview(emit);
  }

  Future<void> _loadMore(Emitter<SearchState> emit) async {
    final current = state;
    if (current is! SearchLoaded) return;
    if (current.kind == CatalogSearchKind.breweries) {
      await _loadMoreBreweries(emit);
    } else {
      await _loadMoreBeers(emit);
    }
  }

  // Events run at the same time, so the text, the kind or the view may change
  // while a page is on its way. The page is added to the state of that moment,
  // or dropped if there is a newer search.

  Future<void> _loadMoreBeers(Emitter<SearchState> emit) async {
    final current = state;
    final generation = _generation;
    if (current is! SearchLoaded ||
        !current.hasMoreBeers ||
        _loadingBeersOf == generation) {
      return;
    }
    _loadingBeersOf = generation;
    emit(current.copyWith(isLoadingMore: true, clearLoadMoreFailure: true));
    final last = current.beers.last;
    final result = await _catalog.searchVerifiedBeers(
      query: current.query.trim(),
      afterRank: last.matchRank,
      afterName: last.displayName,
      afterId: last.id,
    );
    if (generation != _generation) return;
    _loadingBeersOf = null;
    final latest = state;
    if (latest is! SearchLoaded) return;
    final isLoadingMore = _loadingBreweriesOf == generation;
    switch (result) {
      case Ok(:final value):
        final beers = [...latest.beers, ...value.beers];
        final ratings = await readCardRatings(
          ratings: _ratings,
          accounts: _accounts,
          beerIds: beers.map((beer) => beer.id),
        );
        if (generation != _generation) return;
        final afterRatings = state;
        if (afterRatings is! SearchLoaded) return;
        emit(
          afterRatings.copyWith(
            beers: beers,
            beerCount: value.totalCount,
            hasMoreBeers: value.hasMore,
            isLoadingMore: isLoadingMore,
            scores: ratings.scores,
            ownOverall: ratings.ownOverall,
          ),
        );
      case Failed(:final failure):
        emit(
          latest.copyWith(
            isLoadingMore: isLoadingMore,
            loadMoreFailure: latest.kind == CatalogSearchKind.breweries
                ? null
                : failure,
          ),
        );
    }
  }

  Future<void> _loadMoreBreweries(Emitter<SearchState> emit) async {
    final current = state;
    final generation = _generation;
    if (current is! SearchLoaded ||
        !current.hasMoreBreweries ||
        _loadingBreweriesOf == generation) {
      return;
    }
    _loadingBreweriesOf = generation;
    emit(current.copyWith(isLoadingMore: true, clearLoadMoreFailure: true));
    // All asks only for its preview, so the first whole page replaces it.
    final isPreview = current.breweries.length <= catalogSearchBreweryPreview;
    final last = isPreview ? null : current.breweries.last;
    final result = await _catalog.searchVerifiedBreweries(
      query: current.query.trim(),
      afterRank: last?.matchRank,
      afterName: last?.displayName,
      afterId: last?.id,
    );
    if (generation != _generation) return;
    _loadingBreweriesOf = null;
    final latest = state;
    if (latest is! SearchLoaded) return;
    final isLoadingMore = _loadingBeersOf == generation;
    switch (result) {
      case Ok(:final value):
        emit(
          latest.copyWith(
            breweries: isPreview
                ? value.breweries
                : [...latest.breweries, ...value.breweries],
            breweryCount: value.totalCount,
            hasMoreBreweries: value.hasMore,
            isLoadingMore: isLoadingMore,
          ),
        );
      case Failed(:final failure):
        emit(
          latest.copyWith(
            isLoadingMore: isLoadingMore,
            loadMoreFailure: latest.kind == CatalogSearchKind.breweries
                ? failure
                : null,
          ),
        );
    }
  }

  /// Breweries shows pages of 30, and All only a preview.
  Future<void> _replaceBreweryPreview(Emitter<SearchState> emit) async {
    final current = state;
    if (current is SearchLoaded &&
        current.kind == CatalogSearchKind.breweries &&
        current.breweries.length <= catalogSearchBreweryPreview) {
      await _loadMoreBreweries(emit);
    }
  }

  SearchState _withView(SearchState state, CatalogView view) {
    return switch (state) {
      SearchBeforeTyping(:final query, :final kind) => SearchBeforeTyping(
        view: view,
        query: query,
        kind: kind,
      ),
      SearchLoading(:final query, :final kind) => SearchLoading(
        view: view,
        query: query,
        kind: kind,
      ),
      SearchNothingFound(:final query, :final kind) => SearchNothingFound(
        view: view,
        query: query,
        kind: kind,
      ),
      SearchFailed(:final query, :final kind, :final failure) => SearchFailed(
        view: view,
        query: query,
        kind: kind,
        failure: failure,
      ),
      SearchLoaded() => state.copyWith(view: view),
    };
  }

  SearchState _withKind(SearchState state, CatalogSearchKind kind) {
    return switch (state) {
      SearchBeforeTyping(:final view, :final query) => SearchBeforeTyping(
        view: view,
        query: query,
        kind: kind,
      ),
      SearchLoading(:final view, :final query) => SearchLoading(
        view: view,
        query: query,
        kind: kind,
      ),
      SearchNothingFound(:final view, :final query) => SearchNothingFound(
        view: view,
        query: query,
        kind: kind,
      ),
      SearchFailed(:final view, :final query, :final failure) => SearchFailed(
        view: view,
        query: query,
        kind: kind,
        failure: failure,
      ),
      SearchLoaded() => state.copyWith(kind: kind),
    };
  }
}
