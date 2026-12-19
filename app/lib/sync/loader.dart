import 'dart:isolate';

import 'package:ansybl/ansybl.dart';
import 'package:http/http.dart' as http;

/// Fetches a feed, then reads and checks it off the main thread (F7).
///
/// Writes nothing: refreshing stores the result, and Add feed shows it as a
/// preview first (F1).
final class FeedLoader {
  FeedLoader(
    this._client, {
    Future<Checked> Function(String body)? readAndCheck,
    Run11? run11,
    this.history11 = 100,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       _readAndCheck = readAndCheck ?? readAndCheckInIsolate,
       _run11 = run11 ?? runInIsolate11(_client.userAgent);

  final FeedClient _client;
  final Future<Checked> Function(String body) _readAndCheck;
  final Run11 _run11;

  /// The time 1.1 reads go by: when the manifest is due again (daily).
  final DateTime Function() _clock;

  /// How many entries a first fetch of a 1.1 feed reads, at least: whole
  /// chunks, newest first (CHUNK §10.1). Older ones wait for Load older.
  final int history11;

  /// Reads a 1.1 feed for the first time: [address] is its feed root or
  /// manifest (F1, ANSYBL-CHUNK §10.1).
  Future<Sync11> follow11(Uri address) {
    // Locals only: a task that names a field captures this loader and its
    // HTTP client, which can't be sent to the background isolate.
    final now = _clock();
    final history = history11;
    return _run11(
      (reader) => reader.follow(address, history: history, now: now),
    );
  }

  /// Checks the move a followed 1.1 feed announces, and reads the new feed
  /// root when it's to be followed (CORE §9).
  Future<MoveChecked?> checkMove11(FeedSync11 held) {
    final now = _clock();
    final history = history11; // Not the field: see [follow11].
    return _run11(
      (reader) => reader.checkMove(held, history: history, now: now),
    );
  }

  /// Reads and checks the feed list at [url] (D42, ANSYBL-LIST §5).
  Future<ListRead> readList11(Uri url) =>
      _run11((reader) => reader.readList(url));

  /// Reads the sealed chunk [seq] of a followed 1.1 feed: **Load older**
  /// (F5).
  Future<Sync11> loadOlder11(FeedSync11 held, int seq) =>
      _run11((reader) => reader.loadOlder(held, seq));

  /// Polls a followed 1.1 feed: one small request when nothing changed
  /// (F5, ANSYBL-CHUNK §10.2).
  Future<Sync11> poll11(FeedSync11 held) {
    final now = _clock();
    return _run11((reader) => reader.poll(held, now: now));
  }

  Future<LoadOutcome> load(
    Uri url, {
    String? etag,
    String? lastModified,
  }) async {
    final fetched = await _client.fetch(
      url,
      etag: etag,
      lastModified: lastModified,
    );
    final LoadOutcome outcome;
    switch (fetched) {
      case FetchFailed():
        outcome = LoadFailed(fetched);
      case FetchNotModified(:final finalUrl, :final permanentUrl):
        return LoadNotModified(finalUrl: finalUrl, permanentUrl: permanentUrl);
      case FetchOk(:final body, :final finalUrl):
        final checked = await _readAndCheck(body);
        if (checked.result is FeedIsList) {
          final read = await readList11(finalUrl);
          if (read.failure case final failure?) return LoadFailed(failure);
          return LoadedList(read);
        }
        if (checked.result is FeedIsRoot11) {
          return switch (await follow11(finalUrl)) {
            final SyncChecked read => Loaded11(read),
            SyncFailed(:final failure) => LoadFailed(failure),
            _ => Loaded(fetch: fetched, checked: checked),
          };
        }
        outcome = Loaded(fetch: fetched, checked: checked);
    }
    // A 1.1 feed root is a folder: its own address may answer with a web
    // page or nothing at all. Its manifest is `<root>/feed.ansybl` (F1).
    if (_mayBeRoot(url, outcome)) {
      if (await follow11(url) case final SyncChecked read) {
        return Loaded11(read);
      }
    }
    return outcome;
  }

  static bool _mayBeRoot(Uri url, LoadOutcome outcome) {
    if (url.path.endsWith('.ansybl')) return false;
    return switch (outcome) {
      LoadFailed(:final failure) => failure.statusCode == 404,
      Loaded(:final checked) => switch (checked.result) {
        FeedUnreadable(:final kind) => kind != UnreadableKind.missingRequired,
        _ => false,
      },
      _ => false,
    };
  }
}

/// Runs a task with a [FeedReader11]: where, decides the caller. The task
/// may be sent to another isolate, so it must capture only plain data.
typedef Run11 = Future<T> Function<T>(Future<T> Function(FeedReader11) task);

/// Runs 1.1 reads in a background isolate with a client of its own: each
/// entry's signature is checked as it's read, and that mustn't stall the
/// interface (F7).
Run11 runInIsolate11(String userAgent) =>
    <T>(task) => Isolate.run<T>(() async {
      final client = http.Client();
      try {
        return await task(
          FeedReader11(FeedClient(client: client, userAgent: userAgent)),
        );
      } finally {
        client.close();
      }
    });

/// Runs 1.1 reads on the current isolate, with [client]: for tests.
Run11 runHere11(FeedClient client) =>
    <T>(task) => task(FeedReader11(client));

/// A document read, with every item checked when it could be read.
final class Checked {
  const Checked(this.result, this.checks);

  final ReadResult result;

  /// One per item of a [FeedRead], in order; empty otherwise.
  final List<ItemCheck> checks;
}

/// Reads and checks [body] in a background isolate.
Future<Checked> readAndCheckInIsolate(String body) =>
    Isolate.run(() => readAndCheck(body));

/// Reads and checks [body] on the current isolate.
Future<Checked> readAndCheck(String body) async {
  final result = readFeedDocument(body);
  return Checked(
    result,
    result is FeedRead ? await checkFeed10(result.feed) : const [],
  );
}

/// What loading a feed came to.
sealed class LoadOutcome {
  const LoadOutcome();
}

/// Fetched, read and checked. The document may still be unreadable or of an
/// unsupported version: see [Checked.result].
final class Loaded extends LoadOutcome {
  const Loaded({required this.fetch, required this.checked});

  final FetchOk fetch;
  final Checked checked;
}

/// A 1.1 feed root, read and checked for the first time (F5). Its entries
/// and [SyncChecked.problems] are what a refresh would store.
final class Loaded11 extends LoadOutcome {
  const Loaded11(this.read);

  final SyncChecked read;

  /// The feed as FTL shows it, and one check per item; `null` when the
  /// manifest or key bundle couldn't be read.
  ({Feed feed, List<ItemCheck> checks})? get feed {
    final manifest = read.manifest;
    if (manifest == null || read.state.identity.isEmpty) return null;
    final key = read.state.key;
    final feed = readFeed11(
      manifest: manifest,
      key: key,
      entries: read.entries,
    );
    return (feed: feed, checks: itemChecks11(feed, read.entries, key));
  }

  /// Where the feed's manifest is: the address to store.
  Uri get url => Uri.parse('${read.state.feedRoot}/feed.ansybl');
}

/// A 1.1 feed list, read and checked against its publisher's key bundle
/// (D42). Its sources are checked as they're followed.
final class LoadedList extends LoadOutcome {
  const LoadedList(this.read);

  final ListRead read;
}

/// Nothing changed since the stored validators (a 304).
final class LoadNotModified extends LoadOutcome {
  const LoadNotModified({required this.finalUrl, this.permanentUrl});

  final Uri finalUrl;
  final Uri? permanentUrl;
}

/// Couldn't be fetched.
final class LoadFailed extends LoadOutcome {
  const LoadFailed(this.failure);

  final FetchFailed failure;
}
