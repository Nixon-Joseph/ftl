import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/subscribed_list.dart';
import '../../providers.dart';
import '../../router.dart';
import '../common/feed_icon.dart';
import '../common/time_ago.dart';
import '../common/unsubscribe.dart';

/// A subscribed list's feeds, what's wrong with any of them, and
/// **Unsubscribe** (D42, D43). An unlisted list's address is never shown
/// (ANSYBL-LIST §3.2).
class ListDetailsScreen extends ConsumerWidget {
  const ListDetailsScreen({super.key, required this.listId});

  final int listId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = ref.watch(subscribedListProvider(listId));
    if (entry == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('List details')),
        body: const SizedBox.shrink(),
      );
    }
    final list = entry.list;
    final now = ref.watch(clockProvider)();
    final error = Theme.of(context).colorScheme.error;
    final sources = sourcesOf(list);
    final roots = {for (final s in sources) s.feedRoot};
    final named = {for (final s in sources) s.fingerprint};
    final unavailable = [
      for (final s in sources)
        if (!entry.feeds.any(
          (f) => f.feed.url.endsWith(
            '/${s.fingerprint.replaceFirst('b3:', '')}/feed.ansybl',
          ),
        ))
          s,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          entry.displayTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          if (list.description case final text? when text.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(text),
            ),
          ListTile(
            title: Text(named.length == 1 ? '1 feed' : '${named.length} feeds'),
            subtitle: Text(
              [
                if (list.unlisted) 'Unlisted: shared by link',
                list.lastFetchAt == null
                    ? 'List not read yet'
                    : 'List read '
                          '${timeAgo(context, list.lastFetchAt!, now, midSentence: true)}',
              ].join(' · '),
            ),
          ),
          // Problems with the list itself; a source's are beside it below.
          for (final p in entry.problems)
            if (!roots.contains(p.where))
              ListTile(
                leading: Icon(Icons.warning_amber, color: error),
                title: const Text("The list couldn't be updated"),
                subtitle: Text(p.message),
              ),
          for (final f in entry.feeds)
            ListTile(
              leading: FeedIcon(title: f.displayTitle, iconUrl: f.feed.iconUrl),
              title: Text(f.displayTitle),
              subtitle: Text(
                [
                  '${f.unread} unread',
                  if (f.feed.listId == null) 'you follow it yourself too',
                ].join(' · '),
              ),
              trailing: f.warnings(now).isEmpty
                  ? null
                  : IconButton(
                      icon: Icon(Icons.warning_amber, color: error),
                      tooltip: 'Warnings',
                      onPressed: () =>
                          context.push(Routes.feedDetails(f.feed.id)),
                    ),
              onTap: () => context.push(Routes.feed(f.feed.id)),
            ),
          for (final s in unavailable)
            ListTile(
              leading: Icon(Icons.warning_amber, color: error),
              title: Text(s.title ?? Uri.parse(s.feedRoot).host),
              subtitle: Text(
                entry.problems
                        .where((p) => p.where == s.feedRoot)
                        .firstOrNull
                        ?.message ??
                    "Not followed: tried again at the list's next refresh",
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton(
                onPressed: () async {
                  final ok = await confirmUnsubscribe(
                    context,
                    entry.displayTitle,
                  );
                  if (!ok) return;
                  await ref.read(listFollowerProvider).unsubscribe(listId);
                  if (context.mounted) context.go(Routes.feeds);
                },
                child: const Text('Unsubscribe'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
