import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

/// Why an image couldn't be loaded.
final class ImageLoadException implements Exception {
  const ImageLoadException(this.message);
  final String message;

  @override
  String toString() => 'ImageLoadException: $message';
}

/// FTL's one image loader and its disk cache (D19, F10, D39).
///
/// Images are fetched through FTL's own HTTP client, `https://` only (D15),
/// and kept as files in [directory]. A file's modification time is when it
/// was last used; once the files pass [maxBytes], the least recently used go
/// first.
final class ImageStore {
  ImageStore({
    required this._directory,
    required this._client,
    required this._userAgent,
    this.maxBytes = 200 * 1000 * 1000,
    this.maxImageBytes = 20 * 1000 * 1000,
    this.timeout = const Duration(seconds: 20),
    this._clock = DateTime.now,
  });

  final Future<Directory> Function() _directory;
  final http.Client _client;
  final String _userAgent;
  final DateTime Function() _clock;

  /// The cache's size cap: 200 MB (F10).
  final int maxBytes;

  /// The largest single image FTL downloads.
  final int maxImageBytes;
  final Duration timeout;

  Directory? _dir;
  final _inFlight = <Uri, Future<Uint8List>>{};
  Future<void>? _trimming;

  Future<Directory> _cacheDir() async {
    if (_dir case final dir?) return dir;
    final dir = await _directory();
    await dir.create(recursive: true);
    return _dir = dir;
  }

  File _fileIn(Directory dir, Uri url) => File(
    '${dir.path}${Platform.pathSeparator}'
    '${sha256.convert(utf8.encode('$url'))}',
  );

  /// Whether [url] is already on the phone, so showing it sends nothing.
  Future<bool> isCached(Uri url) async =>
      _fileIn(await _cacheDir(), url).exists();

  /// The bytes of the image at [url]: from the cache, or fetched and kept.
  Future<Uint8List> load(Uri url) =>
      // The callback must not return the removed future: whenComplete would
      // wait for it, that is, for itself.
      _inFlight[url] ??= _load(url).whenComplete(() {
        _inFlight.remove(url);
      });

  Future<Uint8List> _load(Uri url) async {
    final dir = await _cacheDir();
    final file = _fileIn(dir, url);
    if (await file.exists()) {
      try {
        final bytes = await file.readAsBytes();
        // Mark it as just used, for the oldest-first trimming.
        await file.setLastModified(_clock());
        return bytes;
      } on FileSystemException {
        // Removed by a trim in the meantime: fetch it again.
      }
    }

    final bytes = await _fetch(url);
    // Android may have cleared the cache folder since it was made.
    await dir.create(recursive: true);
    final part = File('${file.path}.part');
    await part.writeAsBytes(bytes, flush: true);
    await part.rename(file.path);
    await file.setLastModified(_clock());
    // In the background; a failed trim is tried again after the next
    // download, and must not surface as an unhandled error.
    unawaited(trim().catchError((Object _) {}));
    return bytes;
  }

  Future<Uint8List> _fetch(Uri url) async {
    if (!url.isScheme('https') || url.host.isEmpty) {
      throw const ImageLoadException('FTL only loads https:// images');
    }
    final request = http.Request('GET', url)
      ..headers['User-Agent'] = _userAgent
      ..headers['Accept'] = 'image/*';
    final http.StreamedResponse response;
    try {
      response = await _client.send(request).timeout(timeout);
    } on TimeoutException {
      throw const ImageLoadException('The image took too long to load');
    } on Exception catch (e) {
      throw ImageLoadException("Couldn't reach the server: $e");
    }
    if (response.statusCode != 200) {
      throw ImageLoadException('HTTP ${response.statusCode}');
    }
    if ((response.contentLength ?? 0) > maxImageBytes) {
      throw const ImageLoadException('The image is too large');
    }
    final builder = BytesBuilder(copy: false);
    await for (final chunk in response.stream.timeout(timeout)) {
      builder.add(chunk);
      if (builder.length > maxImageBytes) {
        throw const ImageLoadException('The image is too large');
      }
    }
    return builder.takeBytes();
  }

  /// Deletes the least recently used images until the cache fits
  /// [maxBytes]. One trim runs at a time.
  Future<void> trim() => _trimming ??= _trim().whenComplete(() {
    _trimming = null;
  });

  Future<void> _trim() async {
    final files = await _files();
    var total = files.fold<int>(0, (sum, f) => sum + f.size);
    if (total <= maxBytes) return;
    files.sort((a, b) => a.modified.compareTo(b.modified));
    for (final f in files) {
      if (total <= maxBytes) break;
      try {
        await f.file.delete();
        total -= f.size;
      } on FileSystemException {
        // Already gone.
      }
    }
  }

  /// The cache's total size in bytes, for Settings.
  Future<int> size() async =>
      (await _files()).fold<int>(0, (sum, f) => sum + f.size);

  /// Deletes every cached image.
  Future<void> clear() async {
    for (final f in await _files()) {
      try {
        await f.file.delete();
      } on FileSystemException {
        // Already gone.
      }
    }
  }

  Future<List<({File file, int size, DateTime modified})>> _files() async {
    final dir = await _cacheDir();
    final result = <({File file, int size, DateTime modified})>[];
    try {
      await for (final entity in dir.list()) {
        if (entity is! File || entity.path.endsWith('.part')) continue;
        try {
          final stat = await entity.stat();
          result.add((file: entity, size: stat.size, modified: stat.modified));
        } on FileSystemException {
          // Deleted while listing.
        }
      }
    } on FileSystemException {
      // The folder itself is gone (Android can clear an app's cache).
    }
    return result;
  }
}
