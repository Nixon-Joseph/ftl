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
    final outcome = await _guarded(url, etag, lastModified, null);
    final raw = outcome.raw;
    if (raw == null) return outcome.done!;
    final String body;
    try {
      body = utf8.decode(raw.bytes);
    } on FormatException {
      return FetchFailed(FetchError.notUtf8, 'The document is not UTF-8 text');
    }
    return FetchOk(
      body: body.startsWith('\uFEFF') ? body.substring(1) : body,
      finalUrl: raw.finalUrl,
      permanentUrl: raw.permanentUrl,
      etag: raw.headers['etag'],
      lastModified: raw.headers['last-modified'],
      contentType: raw.headers['content-type'],
    );
  }

  /// Fetches [url] as bytes, for the parts of an Ansybl 1.1 feed root
  /// (ANSYBL-CHUNK §10).
  ///
  /// With [rangeFrom], asks for the bytes from that offset on
  /// (`Range: bytes=N-`) with `Accept-Encoding: identity`, and never sends
  /// `If-Range`: every append changes the open chunk's ETag, and the chain
  /// shows whether the bytes continue what's held (ANSYBL-CHUNK §8, §8.1).
  Future<BytesFetch> fetchBytes(Uri url, {String? etag, int? rangeFrom}) async {
    final outcome = await _guarded(url, etag, null, rangeFrom);
    final raw = outcome.raw;
    if (raw != null) {
      if (raw.status == 416) return const BytesRangeNotSatisfiable();
      return BytesOk(
        bytes: raw.bytes,
        partial: raw.status == 206,
        finalUrl: raw.finalUrl,
        etag: raw.headers['etag'],
      );
    }
    return switch (outcome.done!) {
      FetchNotModified() => const BytesNotModified(),
      final FetchFailed f => BytesFailed(f),
      FetchOk() => throw StateError('unreachable'),
    };
  }

  Future<({FetchResult? done, _Raw? raw})> _guarded(
    Uri url,
    String? etag,
    String? lastModified,
    int? rangeFrom,
  ) async {
    if (!_isHttps(url)) {
      return (
        done: FetchFailed(
          FetchError.notHttps,
          'Only https:// addresses are supported: $url',
        ),
        raw: null,
      );
    }
    final abort = Completer<void>();
    void stop() {
      if (!abort.isCompleted) abort.complete();
    }

    FetchFailed failed(FetchError error, String message) {
      stop();
      return FetchFailed(error, message);
    }

    try {
      return await _fetch(
        url,
        etag,
        lastModified,
        rangeFrom,
        abort.future,
        stop,
      ).timeout(timeout);
    } on TimeoutException {
      return (
        done: failed(
          FetchError.timeout,
          'No complete answer within ${timeout.inSeconds} seconds',
        ),
        raw: null,
      );
    } on http.ClientException catch (e) {
      return (done: failed(FetchError.network, e.message), raw: null);
    } on Exception catch (e) {
      // TLS and socket errors a client doesn't wrap in ClientException.
      return (done: failed(FetchError.network, '$e'), raw: null);
    }
  }

  Future<({FetchResult? done, _Raw? raw})> _fetch(
    Uri url,
    String? etag,
    String? lastModified,
    int? rangeFrom,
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
              if (rangeFrom != null) ...{
                'Range': 'bytes=$rangeFrom-',
                'Accept-Encoding': 'identity',
              },
            });
      final response = await _client.send(request);
      final status = response.statusCode;

      if (const {301, 302, 303, 307, 308}.contains(status)) {
        _discard(response);
        final location = response.headers['location'];
        if (location == null) {
          return (
            done: FetchFailed(
              FetchError.httpError,
              'Redirect without a location',
              statusCode: status,
            ),
            raw: null,
          );
        }
        if (redirects >= maxRedirects) {
          return (
            done: FetchFailed(
              FetchError.tooManyRedirects,
              'More than $maxRedirects redirects',
            ),
            raw: null,
          );
        }
        final Uri next;
        try {
          next = current.resolve(location);
        } on FormatException {
          return (
            done: FetchFailed(
              FetchError.httpError,
              'Redirect to an invalid address',
              statusCode: status,
            ),
            raw: null,
          );
        }
        if (!_isHttps(next)) {
          return (
            done: FetchFailed(
              FetchError.insecureRedirect,
              'Redirected to an address that is not https: $next',
            ),
            raw: null,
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
        return (
          done: FetchNotModified(finalUrl: current, permanentUrl: permanentUrl),
          raw: null,
        );
      }

      if (status == 416 && rangeFrom != null) {
        _discard(response);
        return (
          done: null,
          raw: _Raw(
            status: status,
            bytes: Uint8List(0),
            finalUrl: current,
            permanentUrl: permanentUrl,
            headers: response.headers,
          ),
        );
      }

      if (status < 200 || status > 299) {
        _discard(response);
        return (
          done: FetchFailed(
            FetchError.httpError,
            'The server answered $status',
            statusCode: status,
          ),
          raw: null,
        );
      }

      final length = response.contentLength;
      if (length != null && length > maxBytes) {
        _discard(response);
        return (done: _tooLarge(), raw: null);
      }

      final bytes = BytesBuilder(copy: false);
      await for (final chunk in response.stream) {
        bytes.add(chunk);
        if (bytes.length > maxBytes) {
          stop();
          return (done: _tooLarge(), raw: null);
        }
      }

      return (
        done: null,
        raw: _Raw(
          status: status,
          bytes: bytes.takeBytes(),
          finalUrl: current,
          permanentUrl: permanentUrl,
          headers: response.headers,
        ),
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

/// A response before it's turned into a result.
final class _Raw {
  const _Raw({
    required this.status,
    required this.bytes,
    required this.finalUrl,
    required this.permanentUrl,
    required this.headers,
  });

  final int status;
  final Uint8List bytes;
  final Uri finalUrl;
  final Uri? permanentUrl;
  final Map<String, String> headers;
}

/// What a [FeedClient.fetchBytes] came to.
sealed class BytesFetch {
  const BytesFetch();
}

/// The bytes were fetched: all of them, or with [partial] the range asked
/// for (206).
final class BytesOk extends BytesFetch {
  const BytesOk({
    required this.bytes,
    required this.partial,
    required this.finalUrl,
    this.etag,
  });

  final Uint8List bytes;

  /// The server sent the range asked for. If not, [bytes] are the whole
  /// object: the host ignored the range (ANSYBL-CHUNK §8.1 step 2).
  final bool partial;

  final Uri finalUrl;
  final String? etag;
}

/// Nothing changed since the ETag was stored.
final class BytesNotModified extends BytesFetch {
  const BytesNotModified();
}

/// 416: the object is shorter than the range asked for: a stale cache, or
/// a rewrite (ANSYBL-CHUNK §8.1 step 3).
final class BytesRangeNotSatisfiable extends BytesFetch {
  const BytesRangeNotSatisfiable();
}

/// The fetch failed.
final class BytesFailed extends BytesFetch {
  const BytesFailed(this.failure);

  final FetchFailed failure;
}
