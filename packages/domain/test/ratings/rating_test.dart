import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:test/test.dart';

Score _score(double value) => Score.check(value) as Score;

void main() {
  test('R-RAT-02: 4, 4.5 and 4 give 4.17 overall', () {
    final rating = Rating(
      id: 'rating-1',
      beerId: 'beer-1',
      aroma: _score(4),
      taste: _score(4.5),
      aftertaste: _score(4),
      tastedOn: const Day(2026, 12, 26),
    );
    expect(rating.overall.toStringAsFixed(2), '4.17');
    // R-RAT-07: exact, and rounded only when shown.
    expect(rating.overall, closeTo(12.5 / 3, 1e-12));
  });
}
