import 'package:bloc/bloc.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:equatable/equatable.dart';

part 'rate_beer_event.dart';
part 'rate_beer_state.dart';

/// What was sent last, and under which IDs.
typedef _Sent = ({
  String ratingId,
  String changeId,
  Map<RatedPart, Score> scores,
  Day tastedOn,
  String? vesselId,
});

/// The form that adds a rating (UC-RAT-01).
class RateBeerBloc extends Bloc<RateBeerEvent, RateBeerState> {
  RateBeerBloc({
    required RateBeer rateBeer,
    required CatalogRepository catalog,
    required String beerId,
    required Day Function() today,
    required String Function() newId,
  }) : _rateBeer = rateBeer,
       _catalog = catalog,
       _beerId = beerId,
       _today = today,
       _newId = newId,
       super(_empty(today())) {
    on<RateBeerStarted>((event, emit) => _loadVessels(emit));
    on<RateBeerVesselsRetried>((event, emit) => _loadVessels(emit));
    on<RateBeerScoreChosen>(_onScoreChosen);
    on<RateBeerDateChosen>(_onDateChosen);
    on<RateBeerVesselChosen>(_onVesselChosen);
    on<RateBeerSubmitted>(_onSubmitted);
    on<RateBeerSignedIn>(_onSignedIn);
  }

  static RateBeerState _empty(Day today) {
    return RateBeerState(openedOn: today, tastedOn: today);
  }

  final RateBeer _rateBeer;
  final CatalogRepository _catalog;
  final String _beerId;
  final Day Function() _today;
  final String Function() _newId;
  _Sent? _sent;

  /// While it is being saved, a change would be lost without anyone noticing.
  bool get _canEdit {
    return state.status == RateBeerStatus.editing ||
        state.status == RateBeerStatus.failed;
  }

  Future<void> _loadVessels(Emitter<RateBeerState> emit) async {
    emit(state.copyWith(vesselsStatus: RateBeerVessels.loading));
    final result = await _catalog.getVessels(_beerId);
    switch (result) {
      case Ok(:final value):
        final stillThere = value.any((vessel) => vessel.id == state.vesselId);
        emit(
          state.copyWith(
            vessels: vesselsToChoose(value),
            vesselsStatus: RateBeerVessels.loaded,
            vesselId: stillThere ? null : () => null,
          ),
        );
      case Failed():
        // The vessel is optional, so the rest of the form keeps working.
        emit(state.copyWith(vesselsStatus: RateBeerVessels.failed));
    }
  }

  void _onScoreChosen(RateBeerScoreChosen event, Emitter<RateBeerState> emit) {
    final score = Score.check(event.score);
    if (!_canEdit || score is! Score) return;
    _edit(emit, state.copyWith(scores: {...state.scores, event.part: score}));
  }

  void _onDateChosen(RateBeerDateChosen event, Emitter<RateBeerState> emit) {
    if (!_canEdit) return;
    _edit(emit, state.copyWith(tastedOn: event.tastedOn));
  }

  void _onVesselChosen(
    RateBeerVesselChosen event,
    Emitter<RateBeerState> emit,
  ) {
    if (!_canEdit) return;
    _edit(emit, state.copyWith(vesselId: () => event.vesselId));
  }

  void _onSignedIn(RateBeerSignedIn event, Emitter<RateBeerState> emit) {
    if (_canEdit) _edit(emit, state);
  }

  void _edit(Emitter<RateBeerState> emit, RateBeerState edited) {
    emit(edited.copyWith(status: RateBeerStatus.editing, failure: () => null));
  }

  Future<void> _onSubmitted(
    RateBeerSubmitted event,
    Emitter<RateBeerState> emit,
  ) async {
    if (!_canEdit) return;
    if (state.overall == null) {
      _edit(emit, state.copyWith(missingAttempts: state.missingAttempts + 1));
      return;
    }

    emit(state.copyWith(status: RateBeerStatus.saving, failure: () => null));
    final sent = _sent = _idsFor(state);
    final result = await _rateBeer(
      ratingId: sent.ratingId,
      beerId: _beerId,
      aroma: sent.scores[RatedPart.aroma],
      taste: sent.scores[RatedPart.taste],
      aftertaste: sent.scores[RatedPart.aftertaste],
      tastedOn: sent.tastedOn,
      today: _today(),
      changeId: sent.changeId,
      vesselId: sent.vesselId,
    );
    switch (result) {
      case Ok():
        emit(state.copyWith(status: RateBeerStatus.saved));
      case Failed(failure: NotFound()):
        emit(state.copyWith(status: RateBeerStatus.beerNotAvailable));
      case Failed(:final failure):
        emit(
          state.copyWith(status: RateBeerStatus.failed, failure: () => failure),
        );
        if (failure is BreaksRule && failure.code == 'vessel_not_found') {
          await _loadVessels(emit);
        }
    }
  }

  /// NFR-24: the same rating keeps its IDs when it is sent again, because the
  /// first try may have been saved. One that was changed since then gets new
  /// ones, or the server would ignore what changed.
  _Sent _idsFor(RateBeerState state) {
    final sent = _sent;
    if (sent != null &&
        sent.scores == state.scores &&
        sent.tastedOn == state.tastedOn &&
        sent.vesselId == state.vesselId) {
      return sent;
    }
    return (
      ratingId: _newId(),
      changeId: _newId(),
      scores: state.scores,
      tastedOn: state.tastedOn,
      vesselId: state.vesselId,
    );
  }
}
