import 'package:domain/catalog.dart';
import 'package:flutter/material.dart';
import 'package:hoppd/presentation/catalog/beer_summary.dart';
import 'package:hoppd/presentation/ratings/rate_beer_screen.dart';

export 'package:hoppd/presentation/ratings/rate_beer_screen.dart'
    show RateBeerOutcome;

/// Opens the form that rates [beer], over what is open. It has no address of
/// its own. It is here because it joins the Catalog's card and the rating.
Future<RateBeerOutcome> openRateBeer(
  BuildContext context,
  CatalogBeerDetail beer,
) async {
  final outcome = await showDialog<RateBeerOutcome>(
    context: context,
    // On a phone it fills the screen, also behind the status bar.
    useSafeArea: false,
    builder: (context) => RateBeerScreen(
      beerId: beer.id,
      beerCard: BeerSummary(beer: beer),
    ),
  );
  return outcome ?? RateBeerOutcome.left;
}
