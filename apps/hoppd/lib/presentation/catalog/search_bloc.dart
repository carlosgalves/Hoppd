import 'package:bloc/bloc.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:equatable/equatable.dart';

part 'search_event.dart';
part 'search_state.dart';

/// Search: type, change kind, load more, try again, and switch views.
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc({
    required CatalogRepository catalog,
    required CatalogViewStore views,
  }) : _catalog = catalog,
       _views = views,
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
  }

  final CatalogRepository _catalog;
  final CatalogViewStore _views;
  CatalogView? _chosen;
  var _isWide = false;
  var _generation = 0;
  var _kind = CatalogSearchKind.all;
  var _query = '';

  CatalogView get _view =>
      catalogViewOrDefault(chosen: _chosen, isWide: _isWide);

  Future<void> _onStarted(
    SearchStarted event,
    Emitter<SearchState> emit,
  ) async {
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
      emit(current.copyWith(kind: _kind));
      if (_kind == CatalogSearchKind.breweries &&
          current.breweries.length < current.breweryCount &&
          current.breweries.length <= catalogSearchBreweryPreview) {
        await _loadMoreBreweries(emit, replace: true);
      }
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
      limit: catalogSearchBreweryPreview,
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
    emit(
      SearchLoaded(
        view: _view,
        query: _query,
        kind: _kind,
        beers: beerPage.beers,
        breweries: breweryPage.breweries,
        beerCount: beerPage.totalCount,
        breweryCount: breweryPage.totalCount,
        hasMoreBeers: beerPage.hasMore,
        hasMoreBreweries: breweryPage.totalCount > breweryPage.breweries.length,
      ),
    );
  }

  Future<void> _loadMore(Emitter<SearchState> emit) async {
    final current = state;
    if (current is! SearchLoaded || current.isLoadingMore) return;
    if (current.kind == CatalogSearchKind.breweries) {
      await _loadMoreBreweries(emit);
      return;
    }
    if (!current.hasMoreBeers) return;
    emit(current.copyWith(isLoadingMore: true, clearLoadMoreFailure: true));
    final last = current.beers.last;
    final result = await _catalog.searchVerifiedBeers(
      query: current.query.trim(),
      afterRank: last.matchRank,
      afterName: last.displayName,
      afterId: last.id,
    );
    switch (result) {
      case Ok(:final value):
        emit(
          current.copyWith(
            beers: [...current.beers, ...value.beers],
            beerCount: value.totalCount,
            hasMoreBeers: value.hasMore,
            isLoadingMore: false,
            clearLoadMoreFailure: true,
          ),
        );
      case Failed(:final failure):
        emit(current.copyWith(isLoadingMore: false, loadMoreFailure: failure));
    }
  }

  Future<void> _loadMoreBreweries(
    Emitter<SearchState> emit, {
    bool replace = false,
  }) async {
    final current = state;
    if (current is! SearchLoaded) return;
    if (!replace && (!current.hasMoreBreweries || current.isLoadingMore)) {
      return;
    }
    emit(current.copyWith(isLoadingMore: true, clearLoadMoreFailure: true));
    final last = replace || current.breweries.isEmpty
        ? null
        : current.breweries.last;
    final result = await _catalog.searchVerifiedBreweries(
      query: current.query.trim(),
      afterRank: last?.matchRank,
      afterName: last?.displayName,
      afterId: last?.id,
    );
    switch (result) {
      case Ok(:final value):
        emit(
          current.copyWith(
            breweries: replace
                ? value.breweries
                : [...current.breweries, ...value.breweries],
            breweryCount: value.totalCount,
            hasMoreBreweries: value.hasMore,
            isLoadingMore: false,
            clearLoadMoreFailure: true,
          ),
        );
      case Failed(:final failure):
        emit(current.copyWith(isLoadingMore: false, loadMoreFailure: failure));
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
