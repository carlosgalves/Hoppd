import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/ratings/rating_text.dart';

void main() {
  late AppLocalizations english;
  late AppLocalizations portuguese;

  setUpAll(() async {
    english = await AppLocalizations.delegate.load(const Locale('en'));
    portuguese = await AppLocalizations.delegate.load(const Locale('pt'));
  });

  test(
    'R-RAT-07: averages show with two decimals, as each language writes them',
    () {
      expect(formatAverage(4.08, 'en'), '4.08');
      expect(formatAverage(4.08, 'pt'), '4,08');
      expect(formatAverage(4.33, 'en'), '4.33');
      expect(formatAverage(4.33, 'pt'), '4,33');
      expect(formatAverage(3.17, 'en'), '3.17');
      expect(formatAverage(3.17, 'pt'), '3,17');
      expect(formatAverage(4, 'en'), '4.00');
      expect(formatAverage(4, 'pt'), '4,00');
      expect(formatAverage(4.5, 'en'), '4.50');
      expect(formatAverage(4.5, 'pt'), '4,50');
    },
  );

  test('A chosen score is written without needless decimals', () {
    expect(formatScore(4, 'en'), '4');
    expect(formatScore(4, 'pt'), '4');
    expect(formatScore(4.5, 'en'), '4.5');
    expect(formatScore(4.5, 'pt'), '4,5');
    expect(formatScore(0.5, 'en'), '0.5');
    expect(formatScore(0.5, 'pt'), '0,5');
  });

  test('R-RAT-08: the counts in the worked example, in both languages, with one and with several', () {
    expect(
      ratingCounts(english, ratingCount: 3, peopleCount: 2),
      '3 ratings from 2 people',
    );
    expect(
      ratingCounts(english, ratingCount: 2, peopleCount: 2),
      '2 ratings from 2 people',
    );
    expect(
      ratingCounts(english, ratingCount: 1, peopleCount: 1),
      '1 rating from 1 person',
    );
    expect(
      ratingCounts(portuguese, ratingCount: 3, peopleCount: 2),
      '3 classificações de 2 pessoas',
    );
    expect(
      ratingCounts(portuguese, ratingCount: 2, peopleCount: 2),
      '2 classificações de 2 pessoas',
    );
    expect(
      ratingCounts(portuguese, ratingCount: 1, peopleCount: 1),
      '1 classificação de 1 pessoa',
    );
  });
}
