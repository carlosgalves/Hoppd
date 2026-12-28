import 'package:go_router/go_router.dart';
import 'package:hoppd/presentation/start/start_screen.dart';

/// Every route. Feature routes are added in later issues.
GoRouter createRouter() {
  return GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const StartScreen()),
    ],
  );
}
