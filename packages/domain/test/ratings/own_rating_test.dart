import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:test/test.dart';

Score _score(double value) => Score.check(value) as Score;

Rating _rating({
  required String id,
  required double aroma,
  required double taste,
  required double aftertaste,
}) {
  return Rating(
    id: id,
    beerId: 'beer-1',
    aroma: _score(aroma),
    taste: _score(taste),
    aftertaste: _score(aftertaste),
    tastedOn: const Day(2026, 9, 5),
  );
}

void main() {
  test("R-RAT-03: Ana's own rating for the beer is 3.50, 4.00, 3.50 and 3.67 overall", () {
    final own = ownRatingForBeer([
      _rating(id: 'ana-1', aroma: 4, taste: 4.5, aftertaste: 4),
      _rating(id: 'ana-2', aroma: 3, taste: 3.5, aftertaste: 3),
    ]);

    expect(own, isNotNull);
    expect(own!.aroma, 3.5);
    expect(own.taste, 4);
    expect(own.aftertaste, 3.5);
    expect(own.overall, closeTo(11 / 3, 1e-12));
    expect((own.overall * 100).round() / 100, 3.67);
  });

  test('R-RAT-03: nobody who has not rated the beer has an own rating', () {
    expect(ownRatingForBeer(const []), isNull);
  });
}
