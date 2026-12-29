import 'package:domain/ratings.dart';
import 'package:test/test.dart';
import 'package:test_support/test_support.dart';

void main() {
  ratingScoresContract(
    () => FakeRatingRepository(
      scores: {
        workedExampleBeerId: const BeerScores(
          beerId: workedExampleBeerId,
          overall: 4.083333333333333,
          aroma: 4.25,
          taste: 4,
          aftertaste: 4,
          ratingsCount: 3,
          ratersCount: 2,
        ),
      },
      vesselScores: {
        workedExampleBeerId: const [
          VesselScores(
            vesselId: 'bottle',
            overall: 4.333333333333333,
            aroma: 4.5,
            taste: 4.25,
            aftertaste: 4.25,
            ratingsCount: 2,
            ratersCount: 2,
          ),
          VesselScores(
            vesselId: 'can',
            overall: 3.1666666666666665,
            aroma: 3,
            taste: 3.5,
            aftertaste: 3,
            ratingsCount: 1,
            ratersCount: 1,
          ),
        ],
      },
    ),
  );
}
