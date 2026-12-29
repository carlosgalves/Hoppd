import 'package:intl/intl.dart';

/// An ABV without needless decimals, as [locale] writes them.
String formatAbv(double abv, String locale) {
  return '${NumberFormat('0.##', locale).format(abv)}%';
}

/// An IBU without needless decimals, as [locale] writes them.
String formatIbu(double ibu, String locale) {
  return NumberFormat('0.##', locale).format(ibu);
}
