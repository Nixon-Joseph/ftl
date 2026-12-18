import '../crypto.dart';
import '../detect.dart';
import '../model/feed.dart';
import '../model/item.dart';
import '../v1_0/check.dart' show ItemCheck, SignatureStatus;
import '../v1_0/parser.dart' show readItem11;
import 'check.dart';

/// The guids an entry list withdraws: the targets of its tombstones
/// (ANSYBL-CHUNK §9.1). Their items are hidden and their local copies
/// deleted; that is never shown as deletion by the publisher's host, nor
/// as tampering.
Set<String> withdrawnGuids(Iterable<Entry11> entries) => {
  for (final e in entries)
    if (e.kind == EntryKind.redaction && e.target != null) e.target!,
};

/// The guids whose content a hard redaction removed (ANSYBL-CHUNK §9.2):
/// shown as removed content, never as tampering.
Set<String> removedGuids(Iterable<Entry11> entries) => {
  for (final e in entries)
    if (e.kind == EntryKind.redacted) e.guid,
};

/// The feed FTL shows from a checked 1.1 feed: the manifest's details and
/// the content items among [entries], newest first, as a [Feed] like a 1.0
/// one (ANSYBL-CORE §7.2).
///
/// - The feed's author carries the identity [key]: in 1.1 every entry is
///   checked against it, never against an item's own `author.public_key`
///   (ANSYBL-CORE §4.3), so an item's own author is display information.
/// - Items withdrawn by a tombstone in [entries] are left out. Control
///   entries (`redaction`, `redacted`, `moved`, unknown types) never become
///   items.
/// - Every member of a 1.1 item is signed, so none is "not covered by the
///   signature" as in 1.0.
/// - Items are read as leniently as 1.0 items: what doesn't follow the
///   format becomes a [SchemaNote] (F4).
Feed readFeed11({
  required Map<String, Object?> manifest,
  required Ed25519PublicKey key,
  required List<Entry11> entries,
}) {
  final notes = <SchemaNote>[];
  String? text(Map<String, Object?> object, String name, String path) {
    final value = object[name];
    if (value == null) return null;
    if (value is String) return value;
    notes.add(SchemaNote(path, 'should be text'));
    return null;
  }

  final title = text(manifest, 'title', 'title');
  if (title == null || title.isEmpty) {
    notes.add(const SchemaNote('title', 'is missing'));
  }
  final root = text(manifest, 'feed_root', 'feed_root');
  final rawAuthor = manifest['author'];
  final author = rawAuthor is Map<String, Object?>
      ? rawAuthor
      : const <String, Object?>{};

  final withdrawn = withdrawnGuids(entries);
  final items = <Item>[];
  final seen = <String>{};
  for (final e in entries) {
    if (e.kind != EntryKind.item || withdrawn.contains(e.guid)) continue;
    final path =
        'posts/chunk/${e.seq.toString().padLeft(6, '0')}.ansybl:${e.line}';
    final read = readItem11(e.raw, path);
    notes.addAll(read.notes);
    final item = read.item;
    if (item == null) continue;
    if (!seen.add(item.id)) {
      notes.add(
        SchemaNote(path, 'repeats the id "${item.id}" and is left out'),
      );
      continue;
    }
    items.add(item);
  }

  return Feed(
    version: AnsyblVersion.tryParse(
      manifest['version'] is String ? manifest['version']! as String : '',
    ),
    title: title ?? '',
    homePageUrl: text(manifest, 'home_page_url', 'home_page_url'),
    feedUrl: root == null
        ? null
        : '${root.endsWith('/') ? root.substring(0, root.length - 1) : root}/feed.ansybl',
    description: text(manifest, 'description', 'description'),
    icon: text(manifest, 'icon', 'icon'),
    language: text(manifest, 'language', 'language'),
    author: Author(
      name: text(author, 'name', 'author.name') ?? '',
      publicKeyText: key.encoded,
      publicKey: key,
      url: text(author, 'url', 'author.url'),
      avatar: text(author, 'avatar', 'author.avatar'),
    ),
    // Oldest first on the wire; newest first here, as a 1.0 feed is.
    items: items.reversed.toList(),
    extensions: {
      for (final MapEntry(:key, :value) in manifest.entries)
        if (key.startsWith('_')) key: value,
    },
    notes: notes,
  );
}

/// One check per item of [feed] (read by [readFeed11] from [entries]), in
/// the same order, as a 1.0 feed's checks are: each against the identity
/// [key], never a key of the item's own (ANSYBL-CORE §4.3).
List<ItemCheck> itemChecks11(
  Feed feed,
  List<Entry11> entries,
  Ed25519PublicKey key,
) {
  final status = {
    for (final e in entries)
      if (e.kind == EntryKind.item) e.guid: e.status,
  };
  return [
    for (final item in feed.items)
      ItemCheck(
        status: status[item.guid] ?? SignatureStatus.malformed,
        key: key,
        keyFromItem: false,
        problem: status[item.guid] == SignatureStatus.malformed
            ? "The entry's signature is malformed"
            : null,
      ),
  ];
}
