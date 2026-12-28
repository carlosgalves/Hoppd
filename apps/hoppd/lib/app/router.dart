import 'package:go_router/go_router.dart';
import 'package:hoppd/presentation/accounts/privacy_screen.dart';
import 'package:hoppd/presentation/accounts/sign_in_screen.dart';
import 'package:hoppd/presentation/accounts/sign_up_screen.dart';
import 'package:hoppd/presentation/start/start_screen.dart';

/// Every route. Feature routes are added in later issues.
GoRouter createRouter() {
  return GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const StartScreen()),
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
