part of 'rate_beer_bloc.dart';

sealed class RateBeerEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

final class RateBeerStarted extends RateBeerEvent {
  const new();
}

final class RateBeerVesselsRetried extends RateBeerEvent {
  const new();
}

final class RateBeerScoreChosen extends RateBeerEvent {
  const new(this.part, this.score);

  final RatedPart part;
  final double score;

  @override
  List<Object?> get props => [part, score];
}

final class RateBeerDateChosen extends RateBeerEvent {
  const new(this.tastedOn);

  final Day tastedOn;

  @override
  List<Object?> get props => [tastedOn];
}

/// Null chooses no vessel.
final class RateBeerVesselChosen extends RateBeerEvent {
  const new(this.vesselId);

  final String? vesselId;

  @override
  List<Object?> get props => [vesselId];
}

final class RateBeerSubmitted extends RateBeerEvent {
  const new();
}

/// They signed in again, over the form.
final class RateBeerSignedIn extends RateBeerEvent {
  const new();
}
