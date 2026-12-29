import 'package:domain/accounts.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';

/// Scores and the User's own averages for the cards of these beers.
Future<({Map<String, BeerScores> scores, Map<String, double> ownOverall})>
readCardRatings({
  required RatingRepository ratings,
  required AccountRepository accounts,
  required Iterable<String> beerIds,
}) async {
  final scoresResult = await ratings.getBeerScoresFor(beerIds);
  final scores = switch (scoresResult) {
    Ok(:final value) => value,
    Failed() => <String, BeerScores>{},
  };
  var ownOverall = <String, double>{};
  final session = accounts.currentSession;
  if (session != null && !session.isAdmin) {
    final ownResult = await ratings.getAllOwnRatings();
    if (ownResult is Ok<List<Rating>>) {
      ownOverall = ownOveralls(ownResult.value);
    }
  }
  return (scores: scores, ownOverall: ownOverall);
}

/// The User's own overall average for each beer they rated (R-RAT-03).
Map<String, double> ownOveralls(List<Rating> ratings) {
  final byBeer = <String, List<Rating>>{};
  for (final rating in ratings) {
    byBeer.putIfAbsent(rating.beerId, () => []).add(rating);
  }
  return {
    for (final entry in byBeer.entries)
      if (ownRatingForBeer(entry.value) case final own?) entry.key: own.overall,
  };
}
