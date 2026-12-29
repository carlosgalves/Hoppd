import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:intl/intl.dart';

/// An average with two decimals, as [locale] writes them (R-RAT-07).
String formatAverage(num value, String locale) {
  return NumberFormat('0.00', locale).format(value);
}

/// How many ratings and people an average comes from (R-RAT-08).
String ratingCounts(
  AppLocalizations l10n, {
  required int ratingCount,
  required int peopleCount,
}) {
  return l10n.ratingCounts(ratingCount, peopleCount);
}

/// An ABV without needless decimals, as [locale] writes them.
String formatAbv(double abv, String locale) {
  return '${NumberFormat('0.##', locale).format(abv)}%';
}

/// An IBU without needless decimals, as [locale] writes them.
String formatIbu(double ibu, String locale) {
  return NumberFormat('0.##', locale).format(ibu);
}
