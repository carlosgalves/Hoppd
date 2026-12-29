import 'package:bloc/bloc.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:equatable/equatable.dart';

part 'home_event.dart';
part 'home_state.dart';

/// Home: verified beers, loading more, trying again, and the list or grid.
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({
    required CatalogRepository catalog,
    required CatalogViewStore views,
  }) : _catalog = catalog,
       _views = views,
       super(const HomeLoading(view: CatalogView.list)) {
    on<HomeStarted>(_onStarted);
    on<HomeWindowChanged>(_onWindowChanged);
    on<HomeRetried>(_onRetried);
    on<HomeMoreAsked>(_onMoreAsked);
    on<HomeViewToggled>(_onViewToggled);
    on<HomeBeerChosen>(_onBeerChosen);
    on<HomeBeerOpened>(_onBeerOpened);
  }

  final CatalogRepository _catalog;
  final CatalogViewStore _views;
  CatalogView? _chosen;
  var _isWide = false;

  CatalogView get _view =>
      catalogViewOrDefault(chosen: _chosen, isWide: _isWide);

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    _isWide = event.isWide;
    _chosen = await _views.read();
    await _load(emit);
  }

  Future<void> _onWindowChanged(
    HomeWindowChanged event,
    Emitter<HomeState> emit,
  ) async {
    _isWide = event.isWide;
    emit(_withView(state, _view));
  }

  Future<void> _onRetried(HomeRetried event, Emitter<HomeState> emit) async {
    final current = state;
    if (current is HomeLoaded && current.loadMoreFailure != null) {
      await _loadMore(emit);
      return;
    }
    await _load(emit);
  }

  Future<void> _onMoreAsked(
    HomeMoreAsked event,
    Emitter<HomeState> emit,
  ) async {
    await _loadMore(emit);
  }

  Future<void> _onViewToggled(
    HomeViewToggled event,
    Emitter<HomeState> emit,
  ) async {
    final next = _view == CatalogView.list
        ? CatalogView.grid
        : CatalogView.list;
    _chosen = next;
    await _views.save(next);
    emit(_withView(state, next));
  }

  void _onBeerChosen(HomeBeerChosen event, Emitter<HomeState> emit) {
    final current = state;
    if (current is HomeLoaded) {
      emit(current.copyWith(beerToOpen: event.beerId));
    }
  }

  void _onBeerOpened(HomeBeerOpened event, Emitter<HomeState> emit) {
    final current = state;
    if (current is HomeLoaded) {
      emit(current.copyWith(clearBeerToOpen: true));
    }
  }

  Future<void> _load(Emitter<HomeState> emit) async {
    emit(HomeLoading(view: _view));
    final result = await _catalog.listVerifiedBeers();
    switch (result) {
      case Ok(:final value):
        if (value.beers.isEmpty) {
          emit(HomeEmpty(view: _view, totalCount: value.totalCount));
        } else {
          emit(
            HomeLoaded(
              beers: value.beers,
              totalCount: value.totalCount,
              view: _view,
              hasMore: value.hasMore,
            ),
          );
        }
      case Failed(:final failure):
        emit(HomeFailed(failure: failure, view: _view));
    }
  }

  Future<void> _loadMore(Emitter<HomeState> emit) async {
    final current = state;
    if (current is! HomeLoaded || current.isLoadingMore || !current.hasMore) {
      return;
    }
    emit(current.copyWith(isLoadingMore: true, clearLoadMoreFailure: true));
    final last = current.beers.last;
    final result = await _catalog.listVerifiedBeers(
      afterName: last.displayName,
      afterId: last.id,
    );
    switch (result) {
      case Ok(:final value):
        emit(
          current.copyWith(
            beers: [...current.beers, ...value.beers],
            totalCount: value.totalCount,
            hasMore: value.hasMore,
            isLoadingMore: false,
            clearLoadMoreFailure: true,
          ),
        );
      case Failed(:final failure):
        emit(current.copyWith(isLoadingMore: false, loadMoreFailure: failure));
    }
  }

  HomeState _withView(HomeState state, CatalogView view) {
    return switch (state) {
      HomeLoading() => HomeLoading(view: view),
      HomeEmpty(:final totalCount) => HomeEmpty(
        view: view,
        totalCount: totalCount,
      ),
      HomeFailed(:final failure) => HomeFailed(failure: failure, view: view),
      HomeLoaded() => state.copyWith(view: view),
    };
  }
}
