import 'dart:convert';

import 'package:ansybl/ansybl.dart' show Ed25519PublicKey;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/feed_store.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../trust/integrity.dart';
import '../../trust/labels.dart';
import '../add/messages.dart';
import '../common/feed_warnings.dart';
import '../common/label_views.dart';
import '../common/links.dart';
import '../common/refresh_feed.dart';
import '../common/time_ago.dart';
import '../common/trust_key.dart';
import '../common/version_messages.dart';
import '../item/item_details.dart' show webUri;

/// How FTL reads one feed, and why it has a warning (F11, D13): its
/// address, version and key, the last fetch, every check, and the schema
/// problems it read around.
class FeedDetailsScreen extends ConsumerWidget {
  const FeedDetailsScreen({super.key, required this.feedId});

  final int feedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(feedProvider(feedId)).value;
    final items = ref.watch(feedAllItemsProvider(feedId)).value;
    final keys = ref.watch(feedKeysProvider(feedId)).value ?? const [];
    final sync = ref.watch(syncStateProvider(feedId)).value;
    final trusted = ref.watch(trustedKeysProvider).value;
    final now = ref.watch(clockProvider)();

    if (feed == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Feed details')),
        body: const SizedBox.shrink(),
      );
    }

    final partial = feed.support == 'partial';
    final labels = <ItemLabel, int>{};
    if (trusted != null) {
      for (final e in items ?? const <dynamic>[]) {
        final label = trusted.labelOf(e.item, partialSupport: partial);
        labels[label] = (labels[label] ?? 0) + 1;
      }
    }
    final entry = FeedListEntry(
      feed: feed,
      unread: 0,
      failedChecks: items == null
          ? 0
          : items.where((e) => e.item.signatureStatus.name != 'valid').length,
      pendingKey: keys.any((k) => k.status == KeyStatus.pending),
      problems: switch (sync) {
        final s? => feedProblems(decodeProblems(s.problemsJson)),
        null => const [],
      },
      notice: FeedListEntry.decodeNotice(sync?.notice),
    );
    final warnings = entry.warnings(now);
    final state11 = sync == null ? null : _State11.of(sync);
    final title = entry.displayTitle;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (feed.followed)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh now',
              onPressed: () => refreshOneFeed(context, ref, feed, pull: false),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          if (warnings.isNotEmpty) ...[
            const _Heading('Warnings'),
            for (final w in warnings) ...[
              ListTile(
                leading: Icon(
                  Icons.warning_amber,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(warningText(entry, w)),
              ),
              if (w == FeedWarning.rotated || w == FeedWarning.moveRefused)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => ref
                          .read(feedWriterProvider)
                          .acknowledgeNotice11(feedId: feed.id),
                      child: const Text('OK'),
                    ),
                  ),
                ),
              if (w == FeedWarning.keyChanged)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.tonal(
                      onPressed: () => confirmTrustNewKey(
                        context,
                        ref,
                        feedId: feed.id,
                        feedTitle: title,
                      ),
                      child: const Text('Trust the new key'),
                    ),
                  ),
                ),
            ],
          ],
          if (feed.listId case final listId?)
            _ThroughList(feedId: feed.id, listId: listId),
          if (state11 != null && state11.follows && feed.followed)
            ListTile(
              leading: const Icon(Icons.people_outline),
              title: const Text('See who they follow'),
              subtitle: const Text(
                'The feeds this publisher follows, to follow too',
              ),
              onTap: () => context.push(
                Routes.addWith(
                  '${feed.url.replaceFirst(RegExp(r'/feed\.ansybl$'), '')}'
                  '/lists/follows.ansybl',
                ),
              ),
            ),
          const _Heading('Feed'),
          _Row(
            'Address',
            feed.url,
            trailing: IconButton(
              icon: const Icon(Icons.copy),
              tooltip: 'Copy address',
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: feed.url));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(content: Text('Address copied')),
                  );
              },
            ),
          ),
          if (webUri(feed.homePageUrl) case final home?)
            _Row(
              'Home page',
              '$home',
              onTap: () => confirmAndOpen(context, ref, home),
            ),
          _Row('Version', _versionLine(feed)),
          for (final k in keys) _KeyRow(k),
          _Row('Added', _when(context, feed.addedAt, now)),
          _Row(
            'Last fetch',
            feed.lastFetchAt == null
                ? 'Not yet'
                : '${_when(context, feed.lastFetchAt!, now)} · '
                      '${feed.lastError == null ? 'OK' : feed.lastErrorMessage ?? storedErrorSummary(feed.lastError!)}',
          ),
          if (feed.lastError != null && feed.lastSuccessAt != null)
            _Row('Last success', _when(context, feed.lastSuccessAt!, now)),
          if (feed.nextAttemptAt case final next? when next.isAfter(now))
            _Row(
              'Next try',
              '${_when(context, next, now)}, after '
                  '${feed.failureCount} failed '
                  '${feed.failureCount == 1 ? 'attempt' : 'attempts'}',
            ),
          _Row(
            'Last change',
            feed.lastChangeAt == null
                ? 'Nothing yet'
                : _when(context, feed.lastChangeAt!, now),
          ),
          _Row('Items stored', '${items?.length ?? 0}'),
          if (state11 != null) ...[
            _Row(
              'Entries (seq, total_count)',
              'Chunk ${state11.seq} open, ${state11.totalCount} '
                  '${state11.totalCount == 1 ? 'entry' : 'entries'} in all',
            ),
            ListTile(
              title: const Text("Head's tip"),
              subtitle: SelectableText(state11.tip),
            ),
          ],
          const _Heading('Checks'),
          if (labels.isEmpty)
            const _Row('Signatures', 'No items to check')
          else
            for (final label in ItemLabel.values)
              if (labels[label] case final n?)
                ListTile(
                  leading: LabelMark(label),
                  title: Text(
                    '$n ${n == 1 ? 'item' : 'items'}: ${label.short}',
                  ),
                  subtitle: Text(label.explanation),
                ),
          if (state11 != null)
            for (final check in checks11(
              decodeProblems(sync!.problemsJson),
              oldestChunk: state11.oldestChunk,
              newestChunk: state11.seq,
            ))
              ListTile(
                leading: check.problem == null
                    ? Icon(
                        Icons.check_circle_outline,
                        color: Theme.of(context).colorScheme.primary,
                        semanticLabel: 'Checks out',
                      )
                    : Icon(
                        Icons.error_outline,
                        color: Theme.of(context).colorScheme.error,
                        semanticLabel: "Doesn't check out",
                      ),
                title: Text(check.what),
                subtitle: Text(
                  check.problem == null
                      ? 'Checks out'
                      : '${check.problem!.message} (${check.problem!.where})'
                            '${check.more > 0 ? ', and ${check.more} more' : ''}',
                ),
              )
          else
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Feed details are not signed'),
              subtitle: const Text(
                "In Ansybl 1.0, a feed's title, description, icon and home "
                "page aren't covered by any signature FTL can check.",
              ),
            ),
          if (_notes(feed) case final notes when notes.isNotEmpty) ...[
            const _Heading('Read around'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Parts of this feed that don't follow the format. FTL reads "
                'around them; the publisher can fix them.',
                style: text.bodySmall,
              ),
            ),
            for (final (path, message) in notes)
              ListTile(dense: true, title: Text(path), subtitle: Text(message)),
          ],
          if (feed.followed) ...[
            const SizedBox(height: 24),
            Center(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.remove_circle_outline),
                label: const Text('Unfollow'),
                onPressed: () async {
                  if (!await confirmUnfollow(context, title)) return;
                  await ref.read(feedStoreProvider).unfollow(feed.id);
                  if (context.mounted) context.go(Routes.feeds);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _versionLine(Feed feed) {
    final name = versionName(feed.versionText ?? '1.0');
    return switch (feed.support) {
      'partial' => '$name · read in part, as the newest version FTL knows',
      'none' => "$name · FTL can't read it yet",
      _ => name,
    };
  }

  static List<(String, String)> _notes(Feed feed) {
    final decoded = jsonDecode(feed.notesJson);
    return [
      if (decoded is List)
        for (final n in decoded)
          if (n case {'path': final String p, 'message': final String m})
            (p.isEmpty ? '(the feed)' : p, m),
    ];
  }
}

/// What feed details shows of a 1.1 feed's held state (F11).
final class _State11 {
  const _State11({
    required this.seq,
    required this.totalCount,
    required this.tip,
    required this.oldestChunk,
    required this.follows,
  });

  static _State11? of(SyncState row) {
    final json = jsonDecode(row.stateJson);
    if (json case {
      'sync': {
        'posts': {
          'seq': final int seq,
          'total_count': final int total,
          'tip': final String tip,
        },
      },
    }) {
      return _State11(
        seq: seq,
        totalCount: total,
        tip: tip,
        oldestChunk: switch (json['oldest_seq']) {
          final int s when s <= seq => s,
          _ => seq,
        },
        // A publisher's lists/follows.ansybl: "follow who they follow"
        // (D42, ANSYBL-LIST §4).
        follows: switch (json['manifest']) {
          {'lists': final List lists} => lists.contains('follows'),
          _ => false,
        },
      );
    }
    return null;
  }

  final int seq;
  final int totalCount;
  final String tip;
  final int oldestChunk;
  final bool follows;
}

/// A feed followed through a subscribed list (D42): which, and how to keep
/// it or let the list go.
class _ThroughList extends ConsumerWidget {
  const _ThroughList({required this.feedId, required this.listId});

  final int feedId;
  final int listId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(feedListByIdProvider(listId)).value;
    if (list == null) return const SizedBox.shrink();
    final name = list.title.isEmpty ? 'a feed list' : list.title;
    final lists = ref.read(listFollowerProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: const Icon(Icons.list_alt),
          title: Text('Followed through $name'),
          subtitle: const Text(
            "It's unfollowed if it leaves the list, or when you unsubscribe "
            'from the list.',
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            children: [
              TextButton(
                onPressed: () => lists.keepFollowing(feedId),
                child: const Text('Keep following it yourself'),
              ),
              TextButton(
                onPressed: () async {
                  final ok =
                      await showDialog<bool>(
                        context: context,
                        builder: (dialog) => AlertDialog(
                          title: Text('Unsubscribe from $name?'),
                          content: const Text(
                            'Feeds you follow through it are unfollowed. '
                            "Items you've starred are kept, and so are feeds "
                            'you follow yourself.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(dialog).pop(false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.of(dialog).pop(true),
                              child: const Text('Unsubscribe'),
                            ),
                          ],
                        ),
                      ) ??
                      false;
                  if (!ok) return;
                  await lists.unsubscribe(listId);
                  if (context.mounted) context.go(Routes.feeds);
                },
                child: const Text('Unsubscribe from the list'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

String _when(BuildContext context, DateTime time, DateTime now) {
  final loc = MaterialLocalizations.of(context);
  final local = time.toLocal();
  final clock = loc.formatTimeOfDay(
    TimeOfDay.fromDateTime(local),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  return '${loc.formatMediumDate(local)}, $clock · '
      '${timeAgo(context, time, now, midSentence: true)}';
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: Theme.of(context).colorScheme.primary),
      ),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.trailing, this.onTap});

  final String label;
  final String value;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(label),
    subtitle: Text(value),
    trailing: trailing,
    onTap: onTap,
  );
}

/// A key the feed has named, with its fingerprint and status (D16).
class _KeyRow extends StatelessWidget {
  const _KeyRow(this.k);

  final FeedKey k;

  @override
  Widget build(BuildContext context) {
    String? fingerprint;
    try {
      fingerprint = Ed25519PublicKey.parse(k.key).fingerprint;
    } on Object {
      fingerprint = null;
    }
    final label = switch (k.status) {
      KeyStatus.trusted => 'Key',
      KeyStatus.pending => 'New key, not trusted yet',
      KeyStatus.retired => 'Earlier key',
    };
    return ListTile(
      title: Text(label),
      subtitle: SelectableText(
        [
          k.key,
          if (fingerprint != null)
            'Fingerprint ${shortFingerprint(fingerprint)}',
        ].join('\n'),
      ),
    );
  }
}

/// `b3:6c310412…0062`: enough to compare by eye.
String shortFingerprint(String fingerprint) {
  const prefix = 'b3:';
  final hex = fingerprint.startsWith(prefix)
      ? fingerprint.substring(prefix.length)
      : fingerprint;
  return hex.length <= 12
      ? fingerprint
      : '$prefix${hex.substring(0, 8)}…${hex.substring(hex.length - 4)}';
}
