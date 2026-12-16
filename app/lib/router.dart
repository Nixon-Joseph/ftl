import 'package:go_router/go_router.dart';

import 'features/feeds/feeds_screen.dart';

/// Route paths, in one place.
abstract final class Routes {
  static const feeds = '/';
}

GoRouter createRouter() => GoRouter(
  initialLocation: Routes.feeds,
  routes: [
    GoRoute(
      path: Routes.feeds,
      builder: (context, state) => const FeedsScreen(),
    ),
  ],
);
