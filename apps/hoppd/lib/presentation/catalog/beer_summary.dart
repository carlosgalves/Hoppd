import 'package:design_system/design_system.dart';
import 'package:domain/catalog.dart';
import 'package:flutter/material.dart';
import 'package:hoppd/presentation/catalog/beer_image.dart';
import 'package:hoppd/presentation/catalog/beer_numbers.dart';

/// The card of a beer that is already open, such as above its rating.
class BeerSummary extends StatelessWidget {
  const new({required this.beer, super.key});

  final CatalogBeerDetail beer;

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).toLanguageTag();
    return HoppdBeerCard(
      name: beer.displayName,
      brewery: beer.brewery.displayName,
      style: beer.styleName(language),
      family: beer.familyName(language),
      abv: formatAbv(beer.abv, language),
      countryCode: beer.countryCode.toLowerCase(),
      country: beer.countryName(language),
      image: beerImage(context, beer.imageName),
      onPressed: null,
    );
  }
}
