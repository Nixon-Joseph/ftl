import 'package:ansybl/ansybl.dart' show SignatureStatus;
import 'package:drift/drift.dart';

/// Feeds FTL knows: followed ones, and unfollowed ones kept only because
/// they have starred items (D14).
class Feeds extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// The feed's address; updated when a permanent redirect moves it (F3).
  TextColumn get url => text().unique()();

  /// False keeps the row (and its starred items) after unfollowing (D14).
  BoolColumn get followed => boolean().withDefault(const Constant(true))();

  /// `version` as written, and how far FTL reads it (`Support` name).
  TextColumn get versionText => text().nullable()();
  TextColumn get support => text().nullable()();

  // Feed-level fields. None is covered by a signature in 1.0 (F4).
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get description => text().nullable()();
  TextColumn get iconUrl => text().nullable()();
  TextColumn get homePageUrl => text().nullable()();
  TextColumn get language => text().nullable()();
  TextColumn get authorName => text().nullable()();
  TextColumn get authorUrl => text().nullable()();
  TextColumn get authorAvatar => text().nullable()();

  /// Schema notes from the last read, as JSON: `[{"path":...,"message":...}]`.
  TextColumn get notesJson => text().withDefault(const Constant('[]'))();

  /// Validators for conditional requests.
  TextColumn get etag => text().nullable()();
  TextColumn get lastModified => text().nullable()();

  DateTimeColumn get addedAt => dateTime()();

  /// The last attempt to fetch, successful or not.
  DateTimeColumn get lastFetchAt => dateTime().nullable()();
  DateTimeColumn get lastSuccessAt => dateTime().nullable()();

  /// When the feed last had something new: for the feed list (F2).
  DateTimeColumn get lastChangeAt => dateTime().nullable()();

  /// The last failure (`FetchError` or `UnreadableKind` name), cleared on
  /// success, and its message.
  TextColumn get lastError => text().nullable()();
  TextColumn get lastErrorMessage => text().nullable()();

  /// Backoff after failures (F3).
  IntColumn get failureCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();

  /// The FTL version that found this feed's version unreadable: it's tried
  /// again only after FTL updates (F6).
  TextColumn get unsupportedByAppVersion => text().nullable()();

  /// The feed list this feed is followed through (D42): it's unfollowed
  /// when it leaves the list or the list is unsubscribed. `null` for a
  /// feed the person followed themselves, which a list never unfollows.
  IntColumn get listId => integer().nullable().references(
    FeedLists,
    #id,
    onDelete: KeyAction.setNull,
  )();
}

/// Feed lists the person subscribes to (D42): every source is followed,
/// and kept in step as the list changes (ANSYBL-LIST §5).
class FeedLists extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Where the list is. For an unlisted list this address is the secret:
  /// FTL never shows it to others, nor calls the list private
  /// (ANSYBL-LIST §3.2).
  TextColumn get url => text().unique()();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get description => text().nullable()();

  /// The publisher's feed root and fingerprint, as the list gives them.
  TextColumn get publisher => text().nullable()();
  TextColumn get fingerprint => text().nullable()();
  BoolColumn get unlisted => boolean().withDefault(const Constant(false))();

  /// The sources as last read: `[{"fingerprint":…,"feed_root":…,
  /// "title":…}]`.
  TextColumn get sourcesJson => text().withDefault(const Constant('[]'))();

  /// What went wrong last time, with the list or a source (a source
  /// serving someone else's feed is skipped and said so): like
  /// `sync_states.problems_json`.
  TextColumn get problemsJson => text().withDefault(const Constant('[]'))();

  DateTimeColumn get addedAt => dateTime()();
  DateTimeColumn get lastFetchAt => dateTime().nullable()();
}

/// How FTL regards a key a feed has used (D16).
enum KeyStatus {
  /// The feed's key: trusted when the feed was added, or by the person.
  trusted,

  /// A new key the feed now names, awaiting **Trust the new key** (D16).
  pending,

  /// A key the feed used before a change the person accepted.
  retired,
}

/// Every key seen per feed.
@TableIndex(name: 'feed_keys_key', columns: {#key})
class FeedKeys extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get feedId =>
      integer().references(Feeds, #id, onDelete: KeyAction.cascade)();

  /// `ed25519:<base64>`, as `Ed25519PublicKey.encoded` writes it.
  TextColumn get key => text()();
  TextColumn get status => textEnum<KeyStatus>()();
  DateTimeColumn get firstSeenAt => dateTime()();
  DateTimeColumn get lastSeenAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {feedId, key},
  ];
}

/// Every item of every known feed. Items that leave a feed stay (F4).
@TableIndex(name: 'items_feed_published', columns: {#feedId, #published})
@TableIndex(name: 'items_signed_by', columns: {#signedBy})
class Items extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get feedId =>
      integer().references(Feeds, #id, onDelete: KeyAction.cascade)();

  /// The item's Ansybl `id`: items are matched by it across refreshes (F4).
  TextColumn get itemId => text()();

  /// In a 1.1 feed, the item's place in the chain: what redactions name
  /// (ANSYBL-CORE §3.4). `null` for a 1.0 item. A 1.1 item is signed whole,
  /// so none of its fields is "not covered by the signature" (D41).
  TextColumn get guid => text().nullable()();

  TextColumn get url => text().nullable()();
  TextColumn get title => text().nullable()();
  TextColumn get summary => text().nullable()();
  TextColumn get contentText => text().nullable()();
  TextColumn get contentHtml => text().nullable()();
  TextColumn get contentMarkdown => text().nullable()();
  TextColumn get datePublished => text().nullable()();
  DateTimeColumn get published => dateTime().nullable()();
  DateTimeColumn get modified => dateTime().nullable()();

  /// The item's own author, if it carries one (D12).
  TextColumn get authorName => text().nullable()();
  TextColumn get authorKey => text().nullable()();
  TextColumn get authorUrl => text().nullable()();
  TextColumn get authorAvatar => text().nullable()();

  TextColumn get inReplyTo => text().nullable()();
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();
  TextColumn get attachmentsJson => text().withDefault(const Constant('[]'))();
  TextColumn get interactionsJson => text().nullable()();

  /// The item as published, so a later FTL can read and check it again.
  TextColumn get raw => text()();

  /// `signature` as written: when it changes, the signed content changed,
  /// and the item becomes unread again (F4).
  TextColumn get signature => text().nullable()();

  /// The check: status, the key it was checked against, whether that key
  /// came from the item itself, and why it couldn't be checked. The label
  /// (verified, unknown key, ...) is computed from these and the keys of
  /// followed feeds (D12), never stored.
  TextColumn get signatureStatus => textEnum<SignatureStatus>()();
  TextColumn get signedBy => text().nullable()();
  BoolColumn get keyFromItem => boolean().withDefault(const Constant(false))();
  TextColumn get checkProblem => text().nullable()();

  BoolColumn get read => boolean().withDefault(const Constant(false))();
  BoolColumn get starred => boolean().withDefault(const Constant(false))();

  /// Hidden by a 1.1 redaction (Phase 6).
  BoolColumn get removedByPublisher =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get firstSeenAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {feedId, itemId},
  ];
}

/// What FTL keeps of a followed Ansybl 1.1 feed between refreshes: the
/// reader's state (`FeedSync11` as JSON: identity key, head ETag, held
/// tips and line hashes) and the integrity problems of the last refresh,
/// shown as the feed's warning until one comes back clean (D10, F5).
class SyncStates extends Table {
  IntColumn get feedId =>
      integer().references(Feeds, #id, onDelete: KeyAction.cascade)();

  TextColumn get stateJson => text()();

  /// `[{"kind":...,"where":...,"message":...}]`; empty when the last
  /// refresh checked out.
  TextColumn get problemsJson => text().withDefault(const Constant('[]'))();

  /// Where the feed says it moved (CORE §9), until it's followed or
  /// refused.
  TextColumn get movedTo => text().nullable()();

  /// What the person is to be told about a move (CORE §9, PM §2.6), as
  /// JSON: `{"kind":"rotation","from":…,"to":…}` for a rotation followed,
  /// until they acknowledge it; `{"kind":"refused","to":…,"reason":…}` for
  /// a move FTL won't follow. `null` for nothing to tell.
  TextColumn get notice => text().nullable()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {feedId};
}

/// Small settings: load images (D19), list sort.
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
