import 'dart:async';
import 'dart:convert';

import 'package:ansybl/ansybl.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

const ua = 'FTL/0.1.0 (+https://github.com/Nixon-Joseph/ftl)';
final feedUrl = Uri.parse('https://example.com/feed.ansybl');

/// A fake server: answers by path, and records every request.
class FakeServer {
  final requests = <http.BaseRequest>[];
  final routes = <String, http.Response Function(http.Request)>{};

  late final client = MockClient((request) async {
    requests.add(request);
    final route = routes[request.url.toString()];
    return route == null ? http.Response('not found', 404) : route(request);
  });

  void ok(String url, String body, {Map<String, String> headers = const {}}) =>
      routes[url] = (_) =>
          http.Response.bytes(utf8.encode(body), 200, headers: headers);

  void redirect(String from, int status, String to) =>
      routes[from] = (_) =>
          http.Response('', status, headers: {'location': to});
}

FeedClient feedClient(http.Client client, {Duration? timeout, int? maxBytes}) =>
    FeedClient(
      client: client,
      userAgent: ua,
      timeout: timeout ?? const Duration(seconds: 20),
      maxBytes: maxBytes ?? 10 * 1024 * 1024,
    );

Future<FetchFailed> failed(Future<FetchResult> result, FetchError error) async {
  final r = await result;
  expect(r, isA<FetchFailed>());
  expect((r as FetchFailed).error, error, reason: r.message);
  return r;
}

void main() {
  late FakeServer server;
  setUp(() => server = FakeServer());

  group('a plain fetch', () {
    test('returns the body, final URL and validators', () async {
      server.ok(
        '$feedUrl',
        '{"a":1}',
        headers: {
          'etag': '"v1"',
          'last-modified': 'Wed, 16 Dec 2026 10:00:00 GMT',
          'content-type': 'application/ansybl+json',
        },
      );
      final r = await feedClient(server.client).fetch(feedUrl) as FetchOk;
      expect(r.body, '{"a":1}');
      expect(r.finalUrl, feedUrl);
      expect(r.permanentUrl, isNull);
      expect(r.etag, '"v1"');
      expect(r.lastModified, 'Wed, 16 Dec 2026 10:00:00 GMT');
      expect(r.contentType, 'application/ansybl+json');
    });

    test('sends a plain User-Agent and an Accept for Ansybl, and nothing else about the person', () async {
      server.ok('$feedUrl', '{}');
      await feedClient(server.client).fetch(feedUrl);
      final headers = server.requests.single.headers;
      expect(headers['User-Agent'], ua);
      expect(headers['Accept'], startsWith('application/ansybl+json'));
      expect(
        headers.keys.map((k) => k.toLowerCase()),
        unorderedEquals(['user-agent', 'accept']),
      );
    });

    test('decodes UTF-8 and drops a byte order mark', () async {
      final bom = String.fromCharCode(0xFEFF);
      server.ok('$feedUrl', '$bom{"title":"Café ✓"}');
      final r = await feedClient(server.client).fetch(feedUrl) as FetchOk;
      expect(r.body, '{"title":"Café ✓"}');
    });

    test('a body that is not UTF-8 fails', () async {
      server.routes['$feedUrl'] = (_) =>
          http.Response.bytes([0x7B, 0xFF, 0xFE, 0x7D], 200);
      await failed(
        feedClient(server.client).fetch(feedUrl),
        FetchError.notUtf8,
      );
    });
  });

  group('conditional requests (F3)', () {
    test('sends the stored validators', () async {
      server.ok('$feedUrl', '{}');
      await feedClient(server.client).fetch(
        feedUrl,
        etag: '"v1"',
        lastModified: 'Wed, 16 Dec 2026 10:00:00 GMT',
      );
      final headers = server.requests.single.headers;
      expect(headers['If-None-Match'], '"v1"');
      expect(headers['If-Modified-Since'], 'Wed, 16 Dec 2026 10:00:00 GMT');
    });

    test('a 304 is not modified', () async {
      server.routes['$feedUrl'] = (_) => http.Response('', 304);
      final r = await feedClient(server.client).fetch(feedUrl, etag: '"v1"');
      expect(r, isA<FetchNotModified>());
      expect((r as FetchNotModified).finalUrl, feedUrl);
    });
  });

  group('only https (D15)', () {
    test('other addresses are refused without a request', () async {
      for (final url in [
        'http://example.com/feed',
        'ftp://example.com/feed',
        'https:///feed',
        'feed.ansybl',
      ]) {
        await failed(
          feedClient(server.client).fetch(Uri.parse(url)),
          FetchError.notHttps,
        );
      }
      expect(server.requests, isEmpty);
    });

    test('a redirect to http:// is refused', () async {
      server.redirect('$feedUrl', 302, 'http://example.com/feed');
      await failed(
        feedClient(server.client).fetch(feedUrl),
        FetchError.insecureRedirect,
      );
      expect(server.requests, hasLength(1));
    });
  });

  group('redirects (F3)', () {
    test('a chain of permanent redirects moves the feed to its end', () async {
      server
        ..redirect('$feedUrl', 301, 'https://example.org/a')
        ..redirect('https://example.org/a', 308, '/b')
        ..ok('https://example.org/b', '{}');
      final r = await feedClient(server.client).fetch(feedUrl) as FetchOk;
      expect(r.finalUrl, Uri.parse('https://example.org/b'));
      expect(r.permanentUrl, Uri.parse('https://example.org/b'));
    });

    test('a temporary redirect stops the move where it starts', () async {
      server
        ..redirect('$feedUrl', 301, 'https://example.org/a')
        ..redirect('https://example.org/a', 302, 'https://cdn.example.org/a')
        ..redirect(
          'https://cdn.example.org/a',
          301,
          'https://cdn.example.org/b',
        )
        ..ok('https://cdn.example.org/b', '{}');
      final r = await feedClient(server.client).fetch(feedUrl) as FetchOk;
      expect(r.finalUrl, Uri.parse('https://cdn.example.org/b'));
      expect(r.permanentUrl, Uri.parse('https://example.org/a'));
    });

    test('a temporary first redirect never moves the feed', () async {
      for (final status in [302, 303, 307]) {
        server
          ..routes.clear()
          ..redirect('$feedUrl', status, 'https://example.org/x')
          ..ok('https://example.org/x', '{}');
        final r = await feedClient(server.client).fetch(feedUrl) as FetchOk;
        expect(r.permanentUrl, isNull, reason: '$status');
      }
    });

    test(
      'relative locations are resolved against the current address',
      () async {
        server
          ..redirect('$feedUrl', 302, 'other/feed.ansybl?x=1')
          ..ok('https://example.com/other/feed.ansybl?x=1', '{}');
        final r = await feedClient(server.client).fetch(feedUrl) as FetchOk;
        expect(
          r.finalUrl.toString(),
          'https://example.com/other/feed.ansybl?x=1',
        );
      },
    );

    test('up to 5 redirects are followed, a 6th fails', () async {
      for (var i = 0; i < 5; i++) {
        server.redirect(
          'https://example.com/$i',
          302,
          'https://example.com/${i + 1}',
        );
      }
      server.ok('https://example.com/5', '{}');
      final ok = await feedClient(server.client)
          .fetch(Uri.parse('https://example.com/0'));
      expect(ok, isA<FetchOk>());

      server.redirect('https://example.com/5', 302, 'https://example.com/6');
      await failed(
        feedClient(server.client).fetch(Uri.parse('https://example.com/0')),
        FetchError.tooManyRedirects,
      );
    });

    test('a redirect loop ends as too many redirects', () async {
      server
        ..redirect('$feedUrl', 302, 'https://example.com/b')
        ..redirect('https://example.com/b', 302, '$feedUrl');
      await failed(
        feedClient(server.client).fetch(feedUrl),
        FetchError.tooManyRedirects,
      );
    });

    test('a redirect without a location is an HTTP error', () async {
      server.routes['$feedUrl'] = (_) => http.Response('', 301);
      final f = await failed(
        feedClient(server.client).fetch(feedUrl),
        FetchError.httpError,
      );
      expect(f.statusCode, 301);
    });

    test('a 304 after a permanent redirect still reports the move', () async {
      server
        ..redirect('$feedUrl', 301, 'https://example.org/feed')
        ..routes['https://example.org/feed'] = (_) => http.Response('', 304);
      final r = await feedClient(
        server.client,
      ).fetch(feedUrl, etag: '"v"') as FetchNotModified;
      expect(r.permanentUrl, Uri.parse('https://example.org/feed'));
    });
  });

  group('errors', () {
    test('HTTP error statuses', () async {
      for (final status in [400, 403, 404, 410, 500, 503]) {
        server.routes['$feedUrl'] = (_) => http.Response('error', status);
        final f = await failed(
          feedClient(server.client).fetch(feedUrl),
          FetchError.httpError,
        );
        expect(f.statusCode, status);
      }
    });

    test('a client exception is a network error', () async {
      final client = MockClient(
        (_) async => throw http.ClientException('Connection refused'),
      );
      final f = await failed(
        feedClient(client).fetch(feedUrl),
        FetchError.network,
      );
      expect(f.message, contains('Connection refused'));
    });

    test('any other exception is a network error too', () async {
      final client = MockClient(
        (_) async => throw const FormatException('TLS'),
      );
      await failed(feedClient(client).fetch(feedUrl), FetchError.network);
    });
  });

  group('size limit', () {
    test('a declared length over the limit fails before reading', () async {
      final client = MockClient.streaming(
        (request, _) async => http.StreamedResponse(
          const Stream.empty(),
          200,
          contentLength: 101,
        ),
      );
      await failed(
        feedClient(client, maxBytes: 100).fetch(feedUrl),
        FetchError.tooLarge,
      );
    });

    test('a body that grows past the limit fails while streaming', () async {
      var chunksSent = 0;
      final client = MockClient.streaming((request, _) async {
        Stream<List<int>> body() async* {
          for (var i = 0; i < 1000; i++) {
            chunksSent++;
            yield List.filled(10, 0x20);
          }
        }

        return http.StreamedResponse(body(), 200);
      });
      await failed(
        feedClient(client, maxBytes: 100).fetch(feedUrl),
        FetchError.tooLarge,
      );
      expect(chunksSent, lessThan(20), reason: 'reading stops at the limit');
    });

    test('exactly the limit is fine', () async {
      server.ok('$feedUrl', ' ' * 100);
      expect(
        await feedClient(server.client, maxBytes: 100).fetch(feedUrl),
        isA<FetchOk>(),
      );
    });

    test('the default limit is 10 MB', () {
      expect(feedClient(server.client).maxBytes, 10 * 1024 * 1024);
    });
  });

  group('time limit', () {
    const short = Duration(milliseconds: 50);

    test('no answer at all', () async {
      final client = MockClient((_) => Completer<http.Response>().future);
      await failed(
        feedClient(client, timeout: short).fetch(feedUrl),
        FetchError.timeout,
      );
    });

    test('a body that never finishes', () async {
      final client = MockClient.streaming((request, _) async {
        final body = StreamController<List<int>>()..add([0x7B]);
        return http.StreamedResponse(body.stream, 200);
      });
      await failed(
        feedClient(client, timeout: short).fetch(feedUrl),
        FetchError.timeout,
      );
    });

    test('the default is 20 seconds', () {
      expect(feedClient(server.client).timeout, const Duration(seconds: 20));
    });
  });

  group('readFeedDocument reasons (F1)', () {
    UnreadableKind kindOf(String text) =>
        (readFeedDocument(text) as FeedUnreadable).kind;

    test('an HTML page is a web page', () {
      expect(
        kindOf('<!DOCTYPE html><html><head></head></html>'),
        UnreadableKind.webPage,
      );
      expect(
        kindOf('\n  <!-- hi --> <html lang="en">'),
        UnreadableKind.webPage,
      );
      expect(kindOf('<HTML>'), UnreadableKind.webPage);
    });

    test('other text, like RSS, is not JSON', () {
      expect(
        kindOf('<?xml version="1.0"?><rss version="2.0"></rss>'),
        UnreadableKind.notJson,
      );
      expect(kindOf('hello'), UnreadableKind.notJson);
      expect(kindOf(''), UnreadableKind.notJson);
    });

    test('JSON that is not Ansybl, and a feed missing what it needs', () {
      expect(kindOf('{"rss":"2.0"}'), UnreadableKind.notAnsybl);
      expect(kindOf('[]'), UnreadableKind.notAnsybl);
      expect(
        kindOf('{"version":"1.0","items":[]}'),
        UnreadableKind.missingRequired,
      );
    });
  });
}
