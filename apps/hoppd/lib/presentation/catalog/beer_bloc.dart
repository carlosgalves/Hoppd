import 'package:bloc/bloc.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:equatable/equatable.dart';

part 'beer_event.dart';
part 'beer_state.dart';

/// A beer's page: load, try again, and the not-available state.
class BeerBloc extends Bloc<BeerEvent, BeerState> {
  BeerBloc({required CatalogRepository catalog, required String beerId})
    : _catalog = catalog,
      _beerId = beerId,
      super(const BeerLoading()) {
    on<BeerStarted>(_onStarted);
    on<BeerRetried>(_onRetried);
  }

  final CatalogRepository _catalog;
  final String _beerId;

  Future<void> _onStarted(BeerStarted event, Emitter<BeerState> emit) {
    return _load(emit);
  }

  Future<void> _onRetried(BeerRetried event, Emitter<BeerState> emit) {
    return _load(emit);
  }

  Future<void> _load(Emitter<BeerState> emit) async {
    emit(const BeerLoading());
    final result = await _catalog.getVerifiedBeer(_beerId);
    switch (result) {
      case Ok(:final value):
        emit(BeerLoaded(beer: value));
      case Failed(:final failure):
        switch (failure) {
          case NotFound():
            emit(const BeerNotAvailable());
          case NoConnection() ||
              SignedOut() ||
              Changed() ||
              BreaksRule() ||
              LimitReached() ||
              OutsideServiceFailed() ||
              TemporarilyUnavailable() ||
              Unexpected():
            emit(BeerFailed(failure: failure));
        }
    }
  }
}
