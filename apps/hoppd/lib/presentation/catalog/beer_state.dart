part of 'beer_bloc.dart';

/// What the page opens over the beer.
enum BeerPrompt { none, signIn, rate }

/// How the ratings section of a loaded beer is doing.
enum BeerRatingsStatus { loading, empty, failed, loaded }

sealed class BeerState extends Equatable {
  const new();
}

final class BeerLoading extends BeerState {
  const new();

  @override
  List<Object?> get props => [];
}

final class BeerLoaded extends BeerState {
  const new({
    required this.beer,
    this.hasOwnRating = false,
    this.prompt = BeerPrompt.none,
    this.ratingsStatus = BeerRatingsStatus.loading,
    this.scores,
    this.vesselScores = const [],
    this.vessels = const [],
    this.ratingsFailure,
    this.vesselAveragesOpen = true,
  });

  final CatalogBeerDetail beer;

  /// Whether the signed-in User rated this beer before.
  final bool hasOwnRating;
  final BeerPrompt prompt;
  final BeerRatingsStatus ratingsStatus;
  final BeerScores? scores;
  final List<VesselScores> vesselScores;
  final List<Vessel> vessels;
  final Failure? ratingsFailure;

  /// Vessel averages start open, as in the mockup.
  final bool vesselAveragesOpen;

  BeerLoaded copyWith({
    bool? hasOwnRating,
    BeerPrompt? prompt,
    BeerRatingsStatus? ratingsStatus,
    BeerScores? scores,
    List<VesselScores>? vesselScores,
    List<Vessel>? vessels,
    Failure? ratingsFailure,
    bool? vesselAveragesOpen,
    bool clearScores = false,
    bool clearRatingsFailure = false,
  }) {
    return BeerLoaded(
      beer: beer,
      hasOwnRating: hasOwnRating ?? this.hasOwnRating,
      prompt: prompt ?? this.prompt,
      ratingsStatus: ratingsStatus ?? this.ratingsStatus,
      scores: clearScores ? null : scores ?? this.scores,
      vesselScores: vesselScores ?? this.vesselScores,
      vessels: vessels ?? this.vessels,
      ratingsFailure: clearRatingsFailure
          ? null
          : ratingsFailure ?? this.ratingsFailure,
      vesselAveragesOpen: vesselAveragesOpen ?? this.vesselAveragesOpen,
    );
  }

  @override
  List<Object?> get props => [
    beer,
    hasOwnRating,
    prompt,
    ratingsStatus,
    scores,
    vesselScores,
    vessels,
    ratingsFailure,
    vesselAveragesOpen,
  ];
}

final class BeerFailed extends BeerState {
  const new({required this.failure});

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class BeerNotAvailable extends BeerState {
  const new();

  @override
  List<Object?> get props => [];
}
