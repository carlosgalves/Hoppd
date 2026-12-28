import 'package:domain/ratings.dart';
import 'package:test/test.dart';

void main() {
  test('R-RAT-01: only 0.5 to 5 in half steps can be chosen', () {
    for (final value in [0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5, 5.0]) {
      final score = Score.check(value);
      expect(score, isA<Score>(), reason: '$value');
      expect((score as Score).value, value);
    }
  });

  test('R-RAT-01: 0, 5.5 and 2.3 are refused', () {
    expect(Score.check(0), const ScoreNotAllowed());
    expect(Score.check(5.5), const ScoreNotAllowed());
    expect(Score.check(2.3), const ScoreNotAllowed());
  });

  test('R-RAT-01: values outside 0.5 to 5 are refused', () {
    expect(Score.check(0.4), const ScoreNotAllowed());
    expect(Score.check(5.1), const ScoreNotAllowed());
    expect(Score.check(-1), const ScoreNotAllowed());
  });
}
