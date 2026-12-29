import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:hoppd/presentation/catalog/beer_screen.dart';
import 'package:hoppd/presentation/catalog/home_screen.dart';

/// Home, and a beer opened from it. On a wide window the beer sits beside
/// the list; on a narrower one the beer is alone.
class CatalogHomeLayout extends StatelessWidget {
  const new({this.beerId, super.key});

  final String? beerId;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final size = HoppdWindow.sizeOf(width);
    final wide =
        size == HoppdWindowSize.expanded || size == HoppdWindowSize.large;
    final id = beerId;

    if (id == null) {
      return const HomeScreen();
    }

    final beer = BeerScreen(beerId: id, showClose: wide);
    if (!wide) {
      return beer;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(width: 400, child: HomeScreen(besideOpenBeer: true)),
        const VerticalDivider(width: 1),
        Expanded(child: beer),
      ],
    );
  }
}
