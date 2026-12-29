import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/accounts.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:equatable/equatable.dart';

part 'beer_event.dart';
part 'beer_state.dart';

/// A beer's page: load, try again, the not-available state, and rating it.
class BeerBloc extends Bloc<BeerEvent, BeerState> {
  BeerBloc({
    required CatalogRepository catalog,
    required RatingRepository ratings,
    required AccountRepository accounts,
    required String beerId,
    bool rateWhenLoaded = false,
  }) : _catalog = catalog,
       _ratings = ratings,
       _accounts = accounts,
       _beerId = beerId,
       _rateWhenLoaded = rateWhenLoaded,
       super(const BeerLoading()) {
    on<BeerStarted>(_onStarted);
    on<BeerRetried>(_onRetried);
    on<BeerSessionChanged>(_onSessionChanged);
    on<BeerRateChosen>(_onRateChosen);
    on<BeerPromptShown>(_onPromptShown);
    on<BeerRated>(_onRated);
    on<BeerRatingsRetried>(_onRatingsRetried);
    on<BeerVesselAveragesToggled>(_onVesselAveragesToggled);
  }

  final CatalogRepository _catalog;
  final RatingRepository _ratings;
  final AccountRepository _accounts;
  final String _beerId;

  /// R-ACC-19: they chose to rate this beer before signing in.
  bool _rateWhenLoaded;
  StreamSubscription<Session?>? _sessions;

  bool get _isUser {
    final session = _accounts.currentSession;
    return session != null && !session.isAdmin;
  }

  Future<void> _onStarted(BeerStarted event, Emitter<BeerState> emit) {
    // The first one is the current session, which loading already uses.
    _sessions ??= _accounts
        .watchSession()
        .distinct()
        .skip(1)
        .listen((_) => add(const BeerSessionChanged()));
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
        final rate = _rateWhenLoaded && _isUser;
        _rateWhenLoaded = false;
        emit(
          BeerLoaded(
            beer: value,
            prompt: rate ? BeerPrompt.rate : BeerPrompt.none,
          ),
        );
        await _readOwnRatings(emit);
        await _readRatings(emit);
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

  Future<void> _onSessionChanged(
    BeerSessionChanged event,
    Emitter<BeerState> emit,
  ) async {
    final current = state;
    if (current is BeerLoaded) emit(current.copyWith(hasOwnRating: false));
    await _readOwnRatings(emit);
  }

  /// Only the button's words depend on this, so a failure isn't shown.
  Future<void> _readOwnRatings(Emitter<BeerState> emit) async {
    if (!_isUser) return;
    final session = _accounts.currentSession;
    final result = await _ratings.getOwnRatings(_beerId);
    final current = state;
    if (result is Ok<List<Rating>> &&
        result.value.isNotEmpty &&
        current is BeerLoaded &&
        session == _accounts.currentSession) {
      emit(current.copyWith(hasOwnRating: true));
    }
  }

  Future<void> _readRatings(Emitter<BeerState> emit) async {
    final current = state;
    if (current is! BeerLoaded) return;
    if (current.ratingsStatus != BeerRatingsStatus.loading) {
      emit(
        current.copyWith(
          ratingsStatus: BeerRatingsStatus.loading,
          clearRatingsFailure: true,
        ),
      );
    }
    final scoresResult = await _ratings.getBeerScores(_beerId);
    switch (scoresResult) {
      case Failed(:final failure):
        final loaded = state;
        if (loaded is BeerLoaded) {
          emit(
            loaded.copyWith(
              ratingsStatus: BeerRatingsStatus.failed,
              ratingsFailure: failure,
              clearScores: true,
              vesselScores: const [],
            ),
          );
        }
        return;
      case Ok(:final value):
        if (value == null) {
          final loaded = state;
          if (loaded is BeerLoaded) {
            emit(
              loaded.copyWith(
                ratingsStatus: BeerRatingsStatus.empty,
                clearScores: true,
                vesselScores: const [],
                clearRatingsFailure: true,
              ),
            );
          }
          return;
        }
        final vesselsResult = await _ratings.getVesselScores(_beerId);
        final namesResult = await _catalog.getVessels(_beerId);
        final loaded = state;
        if (loaded is! BeerLoaded) return;
        if (vesselsResult is Failed<List<VesselScores>>) {
          emit(
            loaded.copyWith(
              ratingsStatus: BeerRatingsStatus.failed,
              ratingsFailure: vesselsResult.failure,
              clearScores: true,
              vesselScores: const [],
            ),
          );
          return;
        }
        if (namesResult is Failed<List<Vessel>>) {
          emit(
            loaded.copyWith(
              ratingsStatus: BeerRatingsStatus.failed,
              ratingsFailure: namesResult.failure,
              clearScores: true,
              vesselScores: const [],
            ),
          );
          return;
        }
        emit(
          loaded.copyWith(
            ratingsStatus: BeerRatingsStatus.loaded,
            scores: value,
            vesselScores: (vesselsResult as Ok<List<VesselScores>>).value,
            vessels: (namesResult as Ok<List<Vessel>>).value,
            clearRatingsFailure: true,
          ),
        );
    }
  }

  void _onRateChosen(BeerRateChosen event, Emitter<BeerState> emit) {
    final current = state;
    if (current is! BeerLoaded) return;
    // R-ACC-30: rating needs an account. An Admin's isn't one (ADR 0006).
    emit(
      current.copyWith(prompt: _isUser ? BeerPrompt.rate : BeerPrompt.signIn),
    );
  }

  void _onPromptShown(BeerPromptShown event, Emitter<BeerState> emit) {
    final current = state;
    if (current is BeerLoaded) emit(current.copyWith(prompt: BeerPrompt.none));
  }

  Future<void> _onRated(BeerRated event, Emitter<BeerState> emit) async {
    final current = state;
    if (current is BeerLoaded) emit(current.copyWith(hasOwnRating: true));
    await _readRatings(emit);
  }

  Future<void> _onRatingsRetried(
    BeerRatingsRetried event,
    Emitter<BeerState> emit,
  ) {
    return _readRatings(emit);
  }

  void _onVesselAveragesToggled(
    BeerVesselAveragesToggled event,
    Emitter<BeerState> emit,
  ) {
    final current = state;
    if (current is BeerLoaded) {
      emit(current.copyWith(vesselAveragesOpen: !current.vesselAveragesOpen));
    }
  }

  @override
  Future<void> close() async {
    await _sessions?.cancel();
    await super.close();
  }
}
