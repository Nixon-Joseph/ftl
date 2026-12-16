import 'package:go_router/go_router.dart';

import 'features/about/about_screen.dart';
import 'features/feeds/feeds_screen.dart';

/// Route paths, in one place.
abstract final class Routes {
  static const feeds = '/';
  static const about = '/about';
}

GoRouter createRouter() => GoRouter(
  initialLocation: Routes.feeds,
  routes: [
    GoRoute(
      path: Routes.feeds,
      builder: (context, state) => const FeedsScreen(),
      routes: [
        GoRoute(
          path: 'about',
          builder: (context, state) => const AboutScreen(),
        ),
      ],
    ),
  ],
);
