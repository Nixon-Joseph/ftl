import 'dart:isolate';

import 'package:ansybl/ansybl.dart';

/// Fetches a feed, then reads and checks it off the main thread (F7).
///
/// Writes nothing: refreshing stores the result, and Add feed shows it as a
/// preview first (F1).
final class FeedLoader {
  FeedLoader(
    this._client, {
    Future<Checked> Function(String body)? readAndCheck,
  }) : _readAndCheck = readAndCheck ?? readAndCheckInIsolate;

  final FeedClient _client;
  final Future<Checked> Function(String body) _readAndCheck;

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
    switch (fetched) {
      case FetchFailed():
        return LoadFailed(fetched);
      case FetchNotModified(:final finalUrl, :final permanentUrl):
        return LoadNotModified(finalUrl: finalUrl, permanentUrl: permanentUrl);
      case FetchOk(:final body):
        return Loaded(fetch: fetched, checked: await _readAndCheck(body));
    }
  }
}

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
