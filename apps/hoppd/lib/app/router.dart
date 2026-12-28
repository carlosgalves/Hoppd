import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:hoppd/presentation/catalog/beer_screen.dart';
import 'package:hoppd/presentation/catalog/home_screen.dart';
import 'package:hoppd/presentation/catalog/search_screen.dart';
import 'package:hoppd/presentation/navigation/hoppd_places.dart';
import 'package:hoppd/presentation/navigation/hoppd_shell.dart';

/// Every route. Feature routes are added in later issues.
GoRouter createRouter({
  List<HoppdPlace> places = hoppdVisiblePlaces,
  bool canAdd = hoppdCanAdd,
  bool? canScan,
}) {
  return GoRouter(
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return HoppdShell(
            navigationShell: navigationShell,
            places: places,
            canAdd: canAdd,
            canScan: canScan ?? hoppdCanScan(defaultTargetPlatform),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'beers/:beerId',
                    builder: (context, state) =>
                        BeerScreen(beerId: state.pathParameters['beerId']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
