import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hoppd/app/after_sign_in.dart';
import 'package:hoppd/presentation/accounts/privacy_screen.dart';
import 'package:hoppd/presentation/accounts/sign_in_screen.dart';
import 'package:hoppd/presentation/accounts/sign_up_screen.dart';
import 'package:hoppd/presentation/catalog/brewery_screen.dart';
import 'package:hoppd/presentation/catalog/catalog_home_layout.dart';
import 'package:hoppd/presentation/catalog/search_screen.dart';
import 'package:hoppd/presentation/navigation/hoppd_places.dart';
import 'package:hoppd/presentation/navigation/hoppd_shell.dart';

/// Every route. Feature routes are added in later issues.
GoRouter createRouter({
  List<HoppdPlace> places = hoppdVisiblePlaces,
  bool canAdd = hoppdCanAdd,
  bool? canScan,
}) {
  // Search pushes `/beers/<id>` over its results. Without this, the browser
  // would keep showing `/search`.
  GoRouter.optionURLReflectsImperativeAPIs = true;
  final searchNavigator = GlobalKey<NavigatorState>();
  return GoRouter(
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return SearchScope(
            child: HoppdShell(
              navigationShell: navigationShell,
              places: places,
              canAdd: canAdd,
              canScan: canScan ?? hoppdCanScan(defaultTargetPlatform),
            ),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const CatalogHomeLayout(),
                routes: [
                  GoRoute(
                    path: 'beers/:beerId',
                    builder: (context, state) => CatalogHomeLayout(
                      beerId: state.pathParameters['beerId'],
                      rateWhenLoaded: state.extra is RateAfterSignIn,
                      openedFromSearch:
                          Navigator.of(context) == searchNavigator.currentState,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: searchNavigator,
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchScreen(),
              ),
              GoRoute(
                path: '/breweries/:breweryId',
                builder: (context, state) => BreweryScreen(
                  breweryId: state.pathParameters['breweryId']!,
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/sign-up',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/privacy',
        builder: (context, state) => const PrivacyScreen(),
      ),
    ],
  );
}
