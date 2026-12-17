import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ftl/images/image_store.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late Directory dir;
  late List<http.Request> requests;
  late Map<String, Uint8List> images;
  var now = DateTime(2026, 12, 17, 12);

  ImageStore store({int maxBytes = 1000, int maxImageBytes = 500}) =>
      ImageStore(
        directory: () async => Directory('${dir.path}/images'),
        client: MockClient((request) async {
          requests.add(request);
          final body = images['${request.url}'];
          return body == null
              ? http.Response('', 404)
              : http.Response.bytes(body, 200);
        }),
        userAgent: 'FTL test',
        maxBytes: maxBytes,
        maxImageBytes: maxImageBytes,
        clock: () => now,
      );

  Uri url(String name) => Uri.parse('https://img.example/$name');
  Uint8List bytes(int n, [int fill = 1]) =>
      Uint8List.fromList(List.filled(n, fill));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ftl_images_');
    requests = [];
    images = {};
    now = DateTime(2026, 12, 17, 12);
  });
  tearDown(() => dir.delete(recursive: true));

  test('fetches once, then serves from the cache', () async {
    images['${url('a')}'] = bytes(100);
    final s = store();
    expect(await s.isCached(url('a')), isFalse);
    expect(await s.load(url('a')), bytes(100));
    expect(await s.isCached(url('a')), isTrue);
    expect(await s.load(url('a')), bytes(100));
    expect(requests, hasLength(1));
    expect(requests.single.headers['User-Agent'], 'FTL test');

    // A new store (the app restarted) finds it on disk.
    expect(await store().load(url('a')), bytes(100));
    expect(requests, hasLength(1));
  });

  test('loads of one image at the same time share one request', () async {
    images['${url('a')}'] = bytes(10);
    final s = store();
    await Future.wait([s.load(url('a')), s.load(url('a'))]);
    expect(requests, hasLength(1));
  });

  test('refuses http:// without a request (D15), and reports errors', () async {
    final s = store();
    await expectLater(
      s.load(Uri.parse('http://img.example/a')),
      throwsA(isA<ImageLoadException>()),
    );
    expect(requests, isEmpty);
    await expectLater(
      s.load(url('missing')),
      throwsA(
        isA<ImageLoadException>().having((e) => e.message, 'm', 'HTTP 404'),
      ),
    );
    expect(await s.isCached(url('missing')), isFalse);
  });

  test('refuses an image over the size limit, keeping nothing', () async {
    images['${url('big')}'] = bytes(501);
    final s = store();
    await expectLater(
      s.load(url('big')),
      throwsA(
        isA<ImageLoadException>().having(
          (e) => e.message,
          'm',
          'The image is too large',
        ),
      ),
    );
    expect(await s.size(), 0);
  });

  test('over the cap, the least recently used images go first', () async {
    for (final n in ['a', 'b', 'c', 'd']) {
      images['${url(n)}'] = bytes(300);
    }
    final s = store();
    await s.load(url('a'));
    now = now.add(const Duration(minutes: 1));
    await s.load(url('b'));
    now = now.add(const Duration(minutes: 1));
    await s.load(url('c'));
    now = now.add(const Duration(minutes: 1));
    // Using "a" again makes "b" the oldest.
    await s.load(url('a'));
    now = now.add(const Duration(minutes: 1));
    await s.load(url('d'));
    await s.trim();

    expect(await s.size(), lessThanOrEqualTo(1000));
    expect(await s.isCached(url('b')), isFalse);
    expect(await s.isCached(url('a')), isTrue);
    expect(await s.isCached(url('c')), isTrue);
    expect(await s.isCached(url('d')), isTrue);
  });

  test('a cache folder deleted under it is made again', () async {
    images['${url('a')}'] = bytes(10);
    images['${url('b')}'] = bytes(10);
    final s = store();
    await s.load(url('a'));
    await Directory('${dir.path}/images').delete(recursive: true);
    expect(await s.size(), 0);
    expect(await s.load(url('b')), bytes(10));
    expect(await s.isCached(url('b')), isTrue);
  });

  test('size and clear', () async {
    images['${url('a')}'] = bytes(120);
    images['${url('b')}'] = bytes(80);
    final s = store();
    await s.load(url('a'));
    await s.load(url('b'));
    expect(await s.size(), 200);
    await s.clear();
    expect(await s.size(), 0);
    expect(await s.isCached(url('a')), isFalse);
  });
}
