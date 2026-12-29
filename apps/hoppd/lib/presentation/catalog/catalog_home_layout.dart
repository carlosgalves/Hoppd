import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:hoppd/presentation/catalog/beer_screen.dart';
import 'package:hoppd/presentation/catalog/catalog_ratings.dart';
import 'package:hoppd/presentation/catalog/home_screen.dart';
import 'package:hoppd/presentation/catalog/search_screen.dart';

/// Home, and a beer opened from it or from Search. On a wide window the beer
/// sits beside the list it was opened from; on a narrower one it is alone.
class CatalogHomeLayout extends StatefulWidget {
  const new({
    this.beerId,
    this.openedFromSearch = false,
    this.rateWhenLoaded = false,
    super.key,
  });

  final String? beerId;
  final bool openedFromSearch;
  final bool rateWhenLoaded;

  @override
  State<CatalogHomeLayout> createState() => _CatalogHomeLayoutState();
}

class _CatalogHomeLayoutState extends State<CatalogHomeLayout> {
  /// The beer moves beside the list when the window gets wider. With a key it
  /// keeps its state, so that a rating open over it still reaches the page.
  final GlobalKey _beer = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final size = HoppdWindow.sizeOf(width);
    final wide =
        size == HoppdWindowSize.expanded || size == HoppdWindowSize.large;
    final id = widget.beerId;

    if (id == null) {
      return CatalogRatings.provide(child: const HomeScreen());
    }

    final beer = BeerScreen(
      key: _beer,
      beerId: id,
      showClose: wide,
      rateWhenLoaded: widget.rateWhenLoaded,
    );
    if (!wide) {
      return CatalogRatings.provide(child: beer);
    }

    return CatalogRatings.provide(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 400,
            child: widget.openedFromSearch
                ? const SearchScreen(besideOpenBeer: true)
                : const HomeScreen(besideOpenBeer: true),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: beer),
        ],
      ),
    );
  }
}
