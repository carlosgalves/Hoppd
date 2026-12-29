import 'package:equatable/equatable.dart';

/// The averages of a verified beer, and how many ratings they come from.
final class BeerScores extends Equatable {
  const new({
    required this.beerId,
    required this.overall,
    required this.aroma,
    required this.taste,
    required this.aftertaste,
    required this.ratingsCount,
    required this.ratersCount,
  });

  final String beerId;
  final double overall;
  final double aroma;
  final double taste;
  final double aftertaste;
  final int ratingsCount;
  final int ratersCount;

  @override
  List<Object?> get props => [
    beerId,
    overall,
    aroma,
    taste,
    aftertaste,
    ratingsCount,
    ratersCount,
  ];
}

/// The averages of one vessel, or of ratings without a vessel.
final class VesselScores extends Equatable {
  const new({
    required this.overall,
    required this.aroma,
    required this.taste,
    required this.aftertaste,
    required this.ratingsCount,
    required this.ratersCount,
    this.vesselId,
  });

  /// Null when the ratings have no vessel (R-RAT-05).
  final String? vesselId;
  final double overall;
  final double aroma;
  final double taste;
  final double aftertaste;
  final int ratingsCount;
  final int ratersCount;

  @override
  List<Object?> get props => [
    vesselId,
    overall,
    aroma,
    taste,
    aftertaste,
    ratingsCount,
    ratersCount,
  ];
}
