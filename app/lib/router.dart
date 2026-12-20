import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'features/about/about_screen.dart';
import 'features/add/add_feed_screen.dart';
import 'features/all/all_screen.dart';
import 'features/details/feed_details_screen.dart';
import 'features/feed/feed_screen.dart';
import 'features/feeds/feeds_screen.dart';
import 'features/home/home_shell.dart';
import 'features/item/item_screen.dart';
import 'features/list/list_details_screen.dart';
import 'features/list/list_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/starred/starred_screen.dart';

/// Route paths, in one place.
abstract final class Routes {
  static const feeds = '/';
  static const all = '/all';
  static const starred = '/starred';
  static const about = '/about';
  static const settings = '/settings';
  static const add = '/add';

  /// Add feed with [address] filled in and previewed, as when shared (F1).
  static String addWith(String address) =>
      Uri(path: add, queryParameters: {'url': address}).toString();

  /// One feed's items (F8).
  static String feed(int feedId) => '/feed/$feedId';
  static String feedDetails(int feedId) => '/feed/$feedId/details';

  /// A subscribed list, shown as one feed (D43).
  static String list(int listId) => '/list/$listId';
  static String listDetails(int listId) => '/list/$listId/details';

  /// One item, by its row id (F8).
  static String item(int id) => '/item/$id';
}

GoRouter createRouter() {
  // Screens other than the tabs cover the navigation bar.
  final root = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: root,
    initialLocation: Routes.feeds,
    routes: [
      GoRoute(
        path: '/item/:id',
        builder: (context, state) =>
            ItemScreen(id: int.parse(state.pathParameters['id']!)),
      ),
      StatefulShellRoute(
        builder: (context, state, shell) => HomeShell(shell: shell),
        // Tabs stay alive in an IndexedStack. Hidden ones have no heroes: a
        // snack bar shows in every tab's Scaffold, and two of its heroes
        // break page transitions.
        navigatorContainerBuilder: (context, shell, children) => IndexedStack(
          index: shell.currentIndex,
          children: [
            for (final (i, child) in children.indexed)
              HeroMode(enabled: i == shell.currentIndex, child: child),
          ],
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.feeds,
                builder: (context, state) => const FeedsScreen(),
                routes: [
                  GoRoute(
                    path: 'about',
                    parentNavigatorKey: root,
                    builder: (context, state) => const AboutScreen(),
                  ),
                  GoRoute(
                    path: 'settings',
                    parentNavigatorKey: root,
                    builder: (context, state) => const SettingsScreen(),
                  ),
                  GoRoute(
                    path: 'add',
                    parentNavigatorKey: root,
                    builder: (context, state) => AddFeedScreen(
                      // A new key per address, so a second share starts
                      // afresh.
                      key: ValueKey(state.uri.queryParameters['url']),
                      initialAddress: state.uri.queryParameters['url'],
                    ),
                  ),
                  GoRoute(
                    path: 'feed/:id',
                    parentNavigatorKey: root,
                    builder: (context, state) => FeedScreen(
                      feedId: int.parse(state.pathParameters['id']!),
                    ),
                  ),
                  GoRoute(
                    path: 'list/:id',
                    parentNavigatorKey: root,
                    builder: (context, state) => ListScreen(
                      listId: int.parse(state.pathParameters['id']!),
                    ),
                  ),
                  GoRoute(
                    path: 'list/:id/details',
                    parentNavigatorKey: root,
                    builder: (context, state) => ListDetailsScreen(
                      listId: int.parse(state.pathParameters['id']!),
                    ),
                  ),
                  GoRoute(
                    path: 'feed/:id/details',
                    parentNavigatorKey: root,
                    builder: (context, state) => FeedDetailsScreen(
                      feedId: int.parse(state.pathParameters['id']!),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.all,
                builder: (context, state) => const AllScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.starred,
                builder: (context, state) => const StarredScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
