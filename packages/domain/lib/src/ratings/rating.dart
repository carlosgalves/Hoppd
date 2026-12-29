import 'package:domain/core.dart';
import 'package:domain/src/ratings/score.dart';
import 'package:equatable/equatable.dart';

/// What a User thought of a beer, on one day (R-RAT-09).
final class Rating extends Equatable {
  const new({
    required this.id,
    required this.beerId,
    required this.aroma,
    required this.taste,
    required this.aftertaste,
    required this.tastedOn,
    this.vesselId,
  });

  final String id;
  final String beerId;
  final Score aroma;
  final Score taste;
  final Score aftertaste;
  final Day tastedOn;
  final String? vesselId;

  double get overall => overallScore(aroma, taste, aftertaste);

  @override
  List<Object?> get props => [
    id,
    beerId,
    aroma,
    taste,
    aftertaste,
    tastedOn,
    vesselId,
  ];
}

/// The average of the three scores (R-RAT-02), exact and not rounded (R-RAT-07).
double overallScore(Score aroma, Score taste, Score aftertaste) {
  return (aroma.value + taste.value + aftertaste.value) / 3;
}
