import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The home screen's tabs: the feed list, the **All** timeline and
/// **Starred** (F2, F8, F9).
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    // Not a Scaffold: each tab's own Scaffold is then the one that shows
    // snack bars, above its + button rather than over it.
    return Material(
      child: Column(
        children: [
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: shell,
            ),
          ),
          // Outside a Scaffold the bar would leave room for the status bar
          // too, above its tabs.
          MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: NavigationBar(
              // Compact: Material 3's default of 80 with every label shown
              // made the few tabs look oversized on a phone.
              height: 56,
              labelBehavior:
                  NavigationDestinationLabelBehavior.onlyShowSelected,
              selectedIndex: shell.currentIndex,
              // Tapping the current tab again goes back to its first screen.
              onDestinationSelected: (i) =>
                  shell.goBranch(i, initialLocation: i == shell.currentIndex),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.rss_feed),
                  label: 'Feeds',
                ),
                NavigationDestination(
                  icon: Icon(Icons.view_agenda_outlined),
                  selectedIcon: Icon(Icons.view_agenda),
                  label: 'All',
                ),
                NavigationDestination(
                  icon: Icon(Icons.star_border),
                  selectedIcon: Icon(Icons.star),
                  label: 'Starred',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
