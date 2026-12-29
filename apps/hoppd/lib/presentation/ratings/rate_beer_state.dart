part of 'rate_beer_bloc.dart';

/// What is scored (R-RAT-01), in the order of the form.
enum RatedPart { aroma, taste, aftertaste }

enum RateBeerStatus { editing, saving, saved, failed, beerNotAvailable }

enum RateBeerVessels { loading, loaded, failed }

final class RateBeerState extends Equatable {
  const new({
    required this.openedOn,
    required this.tastedOn,
    this.scores = const {},
    this.vesselId,
    this.vessels = const [],
    this.vesselsStatus = RateBeerVessels.loading,
    this.status = RateBeerStatus.editing,
    this.failure,
    this.missingAttempts = 0,
  });

  /// Today, when the form opened.
  final Day openedOn;
  final Day tastedOn;
  final Map<RatedPart, Score> scores;
  final String? vesselId;

  /// Those the beer comes in are first (R-RAT-11).
  final List<Vessel> vessels;
  final RateBeerVessels vesselsStatus;
  final RateBeerStatus status;
  final Failure? failure;

  /// How often they saved without all scores. The form then shows each time
  /// what is missing.
  final int missingAttempts;

  /// The parts to point out, once they tried to save.
  List<RatedPart> get missing {
    if (missingAttempts == 0) return const [];
    return [
      for (final part in RatedPart.values)
        if (!scores.containsKey(part)) part,
    ];
  }

  /// Null until all three scores are given.
  double? get overall {
    final aroma = scores[RatedPart.aroma];
    final taste = scores[RatedPart.taste];
    final aftertaste = scores[RatedPart.aftertaste];
    if (aroma == null || taste == null || aftertaste == null) return null;
    return overallScore(aroma, taste, aftertaste);
  }

  /// Whether leaving loses something (UC-RAT-01, 4a).
  bool get isChanged {
    return scores.isNotEmpty || tastedOn != openedOn || vesselId != null;
  }

  RateBeerState copyWith({
    Day? tastedOn,
    Map<RatedPart, Score>? scores,
    String? Function()? vesselId,
    List<Vessel>? vessels,
    RateBeerVessels? vesselsStatus,
    RateBeerStatus? status,
    Failure? Function()? failure,
    int? missingAttempts,
  }) {
    return RateBeerState(
      openedOn: openedOn,
      tastedOn: tastedOn ?? this.tastedOn,
      scores: scores ?? this.scores,
      vesselId: vesselId == null ? this.vesselId : vesselId(),
      vessels: vessels ?? this.vessels,
      vesselsStatus: vesselsStatus ?? this.vesselsStatus,
      status: status ?? this.status,
      failure: failure == null ? this.failure : failure(),
      missingAttempts: missingAttempts ?? this.missingAttempts,
    );
  }

  @override
  List<Object?> get props => [
    openedOn,
    tastedOn,
    scores,
    vesselId,
    vessels,
    vesselsStatus,
    status,
    failure,
    missingAttempts,
  ];
}
