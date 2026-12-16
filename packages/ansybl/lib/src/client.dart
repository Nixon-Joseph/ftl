import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Fetches feed documents over an injected [http.Client] (F3).
///
/// When to fetch, backoff and how many at once are the app's business; this
/// does one fetch well: https only (D15), conditional requests, redirects
/// checked hop by hop, a time limit and a size limit. It never throws:
/// every outcome is a [FetchResult].
final class FeedClient {
  FeedClient({
    required this._client,
    required this.userAgent,
    this.timeout = const Duration(seconds: 20),
    this.maxBytes = 10 * 1024 * 1024,
    this.maxRedirects = 5,
  });

  final http.Client _client;

  /// Names the app and its version, and nothing about the person (F3),
  /// such as `FTL/0.1.0 (+https://github.com/Nixon-Joseph/ftl)`.
  final String userAgent;

  /// For the whole fetch, redirects and body included.
  final Duration timeout;

  /// The largest document accepted, after decompression.
  final int maxBytes;

  final int maxRedirects;

  static const _accept =
      'application/ansybl+json, application/json;q=0.9, */*;q=0.1';

  /// Fetches [url]. Pass the [etag] and [lastModified] stored from the last
  /// fetch to get [FetchNotModified] when nothing changed.
  Future<FetchResult> fetch(
    Uri url, {
    String? etag,
    String? lastModified,
  }) async {
    if (!_isHttps(url)) {
      return FetchFailed(
        FetchError.notHttps,
        'Only https:// addresses are supported: $url',
      );
    }
    final abort = Completer<void>();
    void stop() {
      if (!abort.isCompleted) abort.complete();
    }

    try {
      return await _fetch(
        url,
        etag,
        lastModified,
        abort.future,
        stop,
      ).timeout(timeout);
    } on TimeoutException {
      stop();
      return FetchFailed(
        FetchError.timeout,
        'No complete answer within ${timeout.inSeconds} seconds',
      );
    } on http.ClientException catch (e) {
      stop();
      return FetchFailed(FetchError.network, e.message);
    } on Exception catch (e) {
      // TLS and socket errors a client doesn't wrap in ClientException.
      stop();
      return FetchFailed(FetchError.network, '$e');
    }
  }

  Future<FetchResult> _fetch(
    Uri url,
    String? etag,
    String? lastModified,
    Future<void> abortTrigger,
    void Function() stop,
  ) async {
    var current = url;
    Uri? permanentUrl;
    var onlyPermanentSoFar = true;

    for (var redirects = 0; ; redirects++) {
      final request =
          http.AbortableRequest('GET', current, abortTrigger: abortTrigger)
            ..followRedirects = false
            ..headers.addAll({
              'User-Agent': userAgent,
              'Accept': _accept,
              'If-None-Match': ?etag,
              'If-Modified-Since': ?lastModified,
            });
      final response = await _client.send(request);
      final status = response.statusCode;

      if (const {301, 302, 303, 307, 308}.contains(status)) {
        _discard(response);
        final location = response.headers['location'];
        if (location == null) {
          return FetchFailed(
            FetchError.httpError,
            'Redirect without a location',
            statusCode: status,
          );
        }
        if (redirects >= maxRedirects) {
          return FetchFailed(
            FetchError.tooManyRedirects,
            'More than $maxRedirects redirects',
          );
        }
        final Uri next;
        try {
          next = current.resolve(location);
        } on FormatException {
          return FetchFailed(
            FetchError.httpError,
            'Redirect to an invalid address',
            statusCode: status,
          );
        }
        if (!_isHttps(next)) {
          return FetchFailed(
            FetchError.insecureRedirect,
            'Redirected to an address that is not https: $next',
          );
        }
        // Only redirects that are permanent from the start move the feed.
        if (onlyPermanentSoFar && (status == 301 || status == 308)) {
          permanentUrl = next;
        } else {
          onlyPermanentSoFar = false;
        }
        current = next;
        continue;
      }

      if (status == 304) {
        _discard(response);
        return FetchNotModified(finalUrl: current, permanentUrl: permanentUrl);
      }

      if (status < 200 || status > 299) {
        _discard(response);
        return FetchFailed(
          FetchError.httpError,
          'The server answered $status',
          statusCode: status,
        );
      }

      final length = response.contentLength;
      if (length != null && length > maxBytes) {
        _discard(response);
        return _tooLarge();
      }

      final bytes = BytesBuilder(copy: false);
      await for (final chunk in response.stream) {
        bytes.add(chunk);
        if (bytes.length > maxBytes) {
          stop();
          return _tooLarge();
        }
      }

      final String body;
      try {
        body = utf8.decode(bytes.takeBytes());
      } on FormatException {
        return FetchFailed(
          FetchError.notUtf8,
          'The document is not UTF-8 text',
        );
      }

      return FetchOk(
        body: body.startsWith('\uFEFF') ? body.substring(1) : body,
        finalUrl: current,
        permanentUrl: permanentUrl,
        etag: response.headers['etag'],
        lastModified: response.headers['last-modified'],
        contentType: response.headers['content-type'],
      );
    }
  }

  FetchFailed _tooLarge() => FetchFailed(
    FetchError.tooLarge,
    'The feed is larger than ${maxBytes ~/ (1024 * 1024)} MB',
  );

  static bool _isHttps(Uri url) => url.isScheme('https') && url.host.isNotEmpty;

  /// Stops reading a body FTL doesn't need. The cancel isn't awaited:
  /// nothing depends on it, and awaiting it can stall in zones that don't
  /// run root-zone microtasks, such as Flutter's widget tests.
  static void _discard(http.StreamedResponse response) =>
      unawaited(response.stream.listen(null).cancel());
}

/// What a fetch came to.
sealed class FetchResult {
  const FetchResult();
}

/// The document was fetched.
final class FetchOk extends FetchResult {
  const FetchOk({
    required this.body,
    required this.finalUrl,
    this.permanentUrl,
    this.etag,
    this.lastModified,
    this.contentType,
  });

  /// The document's text, without a byte order mark.
  final String body;

  /// Where the document was found, after redirects.
  final Uri finalUrl;

  /// Where the feed has moved for good, when the redirects at the start of
  /// the chain were permanent (301, 308): store this as the feed's URL (F3).
  final Uri? permanentUrl;

  /// Validators to send next time.
  final String? etag;
  final String? lastModified;
  final String? contentType;
}

/// Nothing changed since the [FeedClient.fetch] validators were stored.
final class FetchNotModified extends FetchResult {
  const FetchNotModified({required this.finalUrl, this.permanentUrl});

  final Uri finalUrl;
  final Uri? permanentUrl;
}

/// Why a fetch failed, so the app can say it plainly (F1).
enum FetchError {
  /// The address isn't https:// (D15).
  notHttps,

  /// No connection, DNS or TLS failure.
  network,

  /// No complete answer within the time limit.
  timeout,

  /// The server answered with an error status, or a broken redirect.
  httpError,

  /// Larger than the size limit.
  tooLarge,

  tooManyRedirects,

  /// A redirect to an address that isn't https://.
  insecureRedirect,

  /// The body isn't UTF-8, so it can't be JSON.
  notUtf8,
}

/// The fetch failed; stored items are never affected (F3).
final class FetchFailed extends FetchResult {
  const FetchFailed(this.error, this.message, {this.statusCode});

  final FetchError error;

  /// Details for feed details and logs, in plain words.
  final String message;

  /// The HTTP status, for [FetchError.httpError].
  final int? statusCode;

  @override
  String toString() => 'FetchFailed($error: $message)';
}
