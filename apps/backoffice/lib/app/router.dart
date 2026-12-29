import 'package:backoffice/app/config.dart';
import 'package:backoffice/presentation/session/backoffice_frame.dart';
import 'package:backoffice/presentation/session/sign_in_screen.dart';
import 'package:backoffice/presentation/start/localhost_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Whether the Backoffice is open on this computer (R-BO-01).
bool isBackofficeHost(Uri uri) {
  final host = uri.host;
  return host == 'localhost' ||
      host == '127.0.0.1' ||
      host == '::1' ||
      host.isEmpty;
}

/// Every route. Later places are added with their issues.
GoRouter createRouter({
  required Listenable refresh,
  required bool Function() isSignedIn,
  bool runningOnLocalhost = true,
}) {
  return GoRouter(
    initialLocation: '/sign-in',
    refreshListenable: refresh,
    redirect: (context, state) {
      if (!runningOnLocalhost) {
        return state.uri.path == '/localhost' ? null : '/localhost';
      }
      final signedIn = isSignedIn();
      final signingIn = state.uri.path == '/sign-in';
      if (!signedIn) return signingIn ? null : '/sign-in';
      if (signingIn || state.uri.path == '/localhost') return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/localhost',
        builder: (context, state) =>
            LocalhostScreen(config: context.read<Config>()),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) =>
            const BackofficeFrame(child: BackofficePlaceholder()),
      ),
    ],
  );
}
