import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/item_store.dart';
import '../../providers.dart';
import '../../images/remote_image.dart';
import '../../render/item_content.dart';
import '../common/feed_icon.dart';
import '../common/links.dart';
import '../common/time_ago.dart';
import 'item_details.dart';
import '../../trust/labels.dart';
import '../common/label_views.dart';
import '../common/trust_key.dart';

/// One item: title, author, dates, body, attachments, tags, what it replies
/// to and its counts (F8). Fields the signature doesn't cover say so (F7).
class ItemScreen extends ConsumerStatefulWidget {
  const ItemScreen({super.key, required this.id});

  final int id;

  @override
  ConsumerState<ItemScreen> createState() => _ItemScreenState();
}

class _ItemScreenState extends ConsumerState<ItemScreen> {
  @override
  void initState() {
    super.initState();
    // Opening an item marks it read (F9).
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(itemStoreProvider).setRead(widget.id, read: true),
    );
  }

  Future<void> _toggleStar(ItemEntry e) async {
    final store = ref.read(itemStoreProvider);
    final starring = !e.item.starred;
    if (!starring && !e.feed.followed) {
      // Kept only for its star (D14): unstarring removes it.
      final ok = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Unstar and remove?'),
          content: Text(
            "You no longer follow ${e.feedTitle}, so this item was kept only "
            'because it was starred. Unstarring removes it from this phone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialog).pop(true),
              child: const Text('Remove'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
      Navigator.of(context).pop();
    }
    await store.setStarred(widget.id, starred: starring);
  }

  @override
  Widget build(BuildContext context) {
    final entry = ref.watch(itemProvider(widget.id));
    final e = entry.value;
    final url = webUri(e?.item.url);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          e?.feedTitle ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (e != null)
            IconButton(
              isSelected: e.item.starred,
              icon: const Icon(Icons.star_border),
              selectedIcon: const Icon(Icons.star),
              tooltip: e.item.starred ? 'Unstar' : 'Star',
              onPressed: () => _toggleStar(e),
            ),
          if (e != null && url != null)
            IconButton(
              icon: const Icon(Icons.share_outlined),
              tooltip: 'Share',
              onPressed: () {
                final title = e.item.title?.trim() ?? '';
                ref.read(sharerProvider)(
                  title.isEmpty ? '$url' : '$title\n$url',
                  title.isEmpty ? null : title,
                );
              },
            ),
          if (url != null)
            IconButton(
              icon: const Icon(Icons.open_in_browser),
              tooltip: 'Open in browser',
              onPressed: () => confirmAndOpen(context, ref, url),
            ),
          if (e != null)
            PopupMenuButton<void>(
              tooltip: 'More',
              itemBuilder: (_) => [
                PopupMenuItem(
                  onTap: () => ref
                      .read(itemStoreProvider)
                      .setRead(widget.id, read: !e.item.read),
                  child: Text(e.item.read ? 'Mark as unread' : 'Mark as read'),
                ),
              ],
            ),
        ],
      ),
      body: switch (entry) {
        AsyncData(value: final e?) => _ItemBody(entry: e),
        AsyncData() => const Center(child: Text('This item is gone')),
        AsyncError(:final error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text("Couldn't open the item: $error"),
          ),
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

class _ItemBody extends ConsumerWidget {
  const _ItemBody({required this.entry});

  final ItemEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final item = entry.item;
    final now = ref.watch(clockProvider)();
    final title = item.title?.trim() ?? '';
    final author = (item.authorName ?? entry.feed.authorName)?.trim() ?? '';
    final replyTo = webUri(item.inReplyTo);
    final label = labelOf(ref, entry);
    final attachments = item.attachments;
    final images = [
      for (final a in attachments)
        if (a.isImage) a,
    ];
    final files = [
      for (final a in attachments)
        if (!a.isImage) a,
    ];
    final tags = item.tags;
    final counts = item.interactions;
    // A 1.1 item is signed whole: no field of it is "not covered by the
    // signature" (D41).
    final signedWhole = item.guid != null;
    final edited =
        item.modified != null &&
        (item.published == null ||
            item.modified!.isAfter(
              item.published!.add(const Duration(minutes: 1)),
            ));

    return SelectionArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            children: [
              FeedIcon(
                title: entry.feedTitle,
                iconUrl: entry.feed.iconUrl,
                size: 24,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  entry.feedTitle,
                  style: text.labelLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (title.isNotEmpty) ...[
            Semantics(
              header: true,
              child: Text(title, style: text.headlineSmall),
            ),
            const SizedBox(height: 8),
          ],
          if (author.isNotEmpty)
            Text(
              // A name next to a key FTL doesn't know is only a claim (D12).
              label == ItemLabel.unknownKey
                  ? 'by $author (unconfirmed)'
                  : 'by $author',
              style: text.titleSmall,
            ),
          Text(
            item.published == null
                ? 'No publication date'
                : '${_fullDate(context, item.published!)} · '
                      '${timeAgo(context, item.published!, now, midSentence: true)}',
            style: text.bodySmall,
          ),
          if (edited)
            _Unsigned(
              'Edited ${_fullDate(context, item.modified!)}',
              note: 'the edit date',
              signed: signedWhole,
            ),
          if (label != null) ...[
            const SizedBox(height: 12),
            LabelBanner(label, checkProblem: item.checkProblem),
          ],
          // Signed by the feed's new key, awaiting the person's say (D16).
          if (label == ItemLabel.unknownKey &&
              (ref.watch(trustedKeysProvider).value?.signedByPendingKey(item) ??
                  false)) ...[
            const SizedBox(height: 8),
            Text(
              "It's signed by this feed's new key: the feed's key has "
              'changed since you followed it.',
              style: text.bodySmall,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                onPressed: () => confirmTrustNewKey(
                  context,
                  ref,
                  feedId: entry.feed.id,
                  feedTitle: entry.feedTitle,
                ),
                child: const Text('Trust the new key'),
              ),
            ),
          ],
          const Divider(height: 32),
          ItemContent(item: item),
          // Image attachments show inline, sized from width and height (F8).
          for (final a in images) ...[
            const SizedBox(height: 16),
            Center(
              child: RemoteImage(
                url: a.url,
                // Only alt_text is signed; the title never stands in.
                alt: a.altText,
                width: a.width,
                height: a.height,
              ),
            ),
          ],
          if (replyTo != null) ...[
            const SizedBox(height: 24),
            _LinkTile(icon: Icons.reply, title: 'In reply to', uri: replyTo),
          ],
          if (files.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Attachments', style: text.titleSmall),
            for (final a in files)
              _LinkTile(
                icon: Icons.attach_file,
                title: a.fileName,
                subtitle: [
                  [
                    a.mimeType,
                    if (a.sizeInBytes != null) formatBytes(a.sizeInBytes!),
                  ].join(' · '),
                  if (a.unsignedDetails.isNotEmpty)
                    signedWhole
                        ? a.unsignedDetails
                        : '${a.unsignedDetails} · not covered by the signature',
                ].join('\n'),
                uri: a.url,
              ),
          ],
          if (tags.isNotEmpty) ...[
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [for (final t in tags) Chip(label: Text('#$t'))],
            ),
            if (!signedWhole) const _Unsigned(null, note: 'tags'),
          ],
          if (counts != null) ...[
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              children: [
                _Count(counts.replies, 'reply', 'replies', counts.repliesUrl),
                _Count(counts.likes, 'like', 'likes', counts.likesUrl),
                _Count(counts.shares, 'share', 'shares', counts.sharesUrl),
              ],
            ),
            if (!signedWhole) const _Unsigned(null, note: 'counts'),
          ],
        ],
      ),
    );
  }
}

String _fullDate(BuildContext context, DateTime time) {
  final local = time.toLocal();
  final loc = MaterialLocalizations.of(context);
  final clock = loc.formatTimeOfDay(
    TimeOfDay.fromDateTime(local),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  return '${loc.formatMediumDate(local)}, $clock';
}

/// A field the signature doesn't cover, marked as such (F7): anyone could
/// have changed it without the check noticing.
class _Unsigned extends StatelessWidget {
  const _Unsigned(this.text, {required this.note, this.signed = false});

  final String? text;
  final String note;

  /// Covered after all, in a 1.1 item: [text] is shown plainly.
  final bool signed;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    if (signed) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(text ?? '', style: style),
      );
    }
    final remark = 'Not covered by the signature';
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text == null ? '$remark: $note' : '$text · ${remark.toLowerCase()}',
        style: style,
      ),
    );
  }
}

class _LinkTile extends ConsumerWidget {
  const _LinkTile({
    required this.icon,
    required this.title,
    required this.uri,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Uri uri;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon),
    title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: Text(
      subtitle ?? '${uri.host}${uri.path}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    onTap: () => confirmAndOpen(context, ref, uri),
  );
}

class _Count extends ConsumerWidget {
  const _Count(this.count, this.one, this.many, this.uri);

  final int count;
  final String one;
  final String many;
  final Uri? uri;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = Text('$count ${count == 1 ? one : many}');
    final link = uri;
    return link == null
        ? Chip(label: label)
        : ActionChip(
            label: label,
            avatar: const Icon(Icons.open_in_new, size: 16),
            onPressed: () => confirmAndOpen(context, ref, link),
          );
  }
}
