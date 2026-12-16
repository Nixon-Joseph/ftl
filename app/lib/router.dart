import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show ValueKey;

import 'features/about/about_screen.dart';
import 'features/add/add_feed_screen.dart';
import 'features/feeds/feeds_screen.dart';

/// Route paths, in one place.
abstract final class Routes {
  static const feeds = '/';
  static const about = '/about';
  static const add = '/add';

  /// Add feed with [address] filled in and previewed, as when shared (F1).
  static String addWith(String address) =>
      Uri(path: add, queryParameters: {'url': address}).toString();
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
        GoRoute(
          path: 'add',
          builder: (context, state) => AddFeedScreen(
            // A new key per address, so a second share starts afresh.
            key: ValueKey(state.uri.queryParameters['url']),
            initialAddress: state.uri.queryParameters['url'],
          ),
        ),
      ],
    ),
  ],
);
