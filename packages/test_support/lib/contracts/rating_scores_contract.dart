import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:test/test.dart';

/// Shared Saison in the local seed: the worked example of R-RAT-04.
const workedExampleBeerId = '30000000-0000-4000-8000-000000000003';

/// Harbour Lager in the local seed: verified, and nobody rated it.
const unratedBeerId = '30000000-0000-4000-8000-000000000002';

/// The fake and the remote repository give the same scores and vessel averages.
void ratingScoresContract(RatingRepository Function() ratings) {
  test('the worked example is 4.08 from 3 ratings by 2 people', () async {
    final result = await ratings().getBeerScores(workedExampleBeerId);
    final scores = (result as Ok<BeerScores?>).value;
    expect(scores, isNotNull);
    expect(scores!.ratingsCount, 3);
    expect(scores.ratersCount, 2);
    expect((scores.overall * 100).round() / 100, 4.08);
    expect((scores.aroma * 100).round() / 100, 4.25);
    expect((scores.taste * 100).round() / 100, 4.00);
    expect((scores.aftertaste * 100).round() / 100, 4.00);
  });

  test('R-RAT-05: bottles 4.33, cans 3.17', () async {
    final result = await ratings().getVesselScores(workedExampleBeerId);
    final vessels = (result as Ok<List<VesselScores>>).value;
    expect(vessels, hasLength(2));
    expect((vessels[0].overall * 100).round() / 100, 4.33);
    expect(vessels[0].ratingsCount, 2);
    expect(vessels[0].ratersCount, 2);
    expect((vessels[1].overall * 100).round() / 100, 3.17);
    expect(vessels[1].ratingsCount, 1);
    expect(vessels[1].ratersCount, 1);
    expect(vessels[1].vesselId, isNotNull);
  });

  test('a beer nobody rated has no scores', () async {
    final scores = await ratings().getBeerScores(unratedBeerId);
    expect((scores as Ok<BeerScores?>).value, isNull);
    final vessels = await ratings().getVesselScores(unratedBeerId);
    expect((vessels as Ok<List<VesselScores>>).value, isEmpty);
    final many = await ratings().getBeerScoresFor([
      workedExampleBeerId,
      unratedBeerId,
    ]);
    expect((many as Ok<Map<String, BeerScores>>).value.keys, [
      workedExampleBeerId,
    ]);
  });
}
