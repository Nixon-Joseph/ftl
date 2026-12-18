// Prints what the ansybl package sees in a feed: for debugging FTL, and for
// publishers checking their own feeds.
//
//   dart run ansybl:check https://example.com/feed.ansybl      a 1.0 feed
//   dart run ansybl:check https://example.com/feeds/<hex>      a 1.1 feed root
//   dart run ansybl:check path/to/feed.ansybl                  a 1.0 feed on disk
//   dart run ansybl:check path/to/feeds/<hex>                  a 1.1 feed root on disk
//   dart run ansybl:check --list <file or URL> [--keys <file or URL>]
//                                                              a 1.1 feed list
//
// Exit code: 0 everything checks out, 1 something doesn't match or couldn't
// be checked, 2 the feed couldn't be fetched or read.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ansybl/ansybl.dart';
import 'package:http/http.dart' as http;

const _userAgent = 'ansybl-check (+https://github.com/Nixon-Joseph/ftl)';

const _usage =
    'Usage: dart run ansybl:check <https URL, file or feed root directory>\n'
    '       dart run ansybl:check --list <file or URL> [--keys <file or URL>]';

Future<void> main(List<String> args) async {
  if (args.isNotEmpty && args.first == '--list') {
    if (args.length != 2 && !(args.length == 4 && args[2] == '--keys')) {
      stderr.writeln(_usage);
      exit(64);
    }
    exit(await _mainList(args[1], args.length == 4 ? args[3] : null));
  }
  if (args.length != 1 || args.first.startsWith('-')) {
    stderr.writeln(_usage);
    exit(64);
  }
  final target = args.first;

  if (!target.contains('://')) {
    if (Directory(target).existsSync()) {
      final dir = Directory(target).absolute;
      exit(
        await report11(
          (path) async {
            final file = File('${dir.path}/$path');
            return file.existsSync() ? file.readAsBytesSync() : null;
          },
          dir.uri,
          stdout,
        ),
      );
    }
    final file = File(target);
    if (!file.existsSync()) {
      stderr.writeln('No such file or directory: $target');
      exit(64);
    }
    exit(await report(file.readAsStringSync(), stdout));
  }

  final client = http.Client();
  try {
    final feeds = FeedClient(client: client, userAgent: _userAgent);
    final url = Uri.parse(target);
    // A 1.1 feed root, or its manifest.
    final root = FeedReader11.rootOf(url);
    final manifest = await feeds.fetchBytes(
      Uri.parse(
        '${root.toString().replaceAll(RegExp(r'/+$'), '')}/feed.ansybl',
      ),
    );
    if (manifest case BytesOk(:final bytes) when _isManifest(bytes)) {
      stdout.writeln('Fetched   $root');
      exit(
        await report11(
          (path) async {
            final got = await feeds.fetchBytes(
              Uri.parse(
                '${root.toString().replaceAll(RegExp(r'/+$'), '')}/$path',
              ),
            );
            return switch (got) {
              BytesOk(:final bytes) => bytes,
              BytesFailed(:final failure) when failure.statusCode == 404 =>
                null,
              BytesFailed(:final failure) => throw HttpException(
                '$path: ${failure.message}',
              ),
              _ => null,
            };
          },
          root,
          stdout,
        ),
      );
    }

    final result = await feeds.fetch(url);
    switch (result) {
      case FetchOk(
        :final body,
        :final finalUrl,
        :final permanentUrl,
        :final contentType,
      ):
        stdout.writeln(
          'Fetched   $finalUrl (${contentType ?? 'no content type'})',
        );
        if (permanentUrl != null) {
          stdout.writeln('Moved to  $permanentUrl (permanent redirect)');
        }
        exit(await report(body, stdout));
      case FetchNotModified():
        stderr.writeln('Unexpected 304 Not Modified');
        exit(2);
      case FetchFailed(:final error, :final message):
        stderr.writeln('Could not fetch: ${error.name}: $message');
        exit(2);
    }
  } on HttpException catch (e) {
    stderr.writeln('Could not fetch ${e.message}');
    exit(2);
  } finally {
    client.close();
  }
}

bool _isManifest(Uint8List bytes) {
  try {
    return detectVersion(jsonDecode(utf8.decode(bytes))).shape ==
        DocumentShape.manifest;
  } on FormatException {
    return false;
  }
}

/// Reads [target], a file or an https URL, as JSON; `null` if it can't.
Future<Map<String, Object?>?> _loadJson(String target) async {
  String? text;
  if (target.contains('://')) {
    final client = http.Client();
    try {
      final got = await FeedClient(
        client: client,
        userAgent: _userAgent,
      ).fetch(Uri.parse(target));
      if (got case FetchOk(:final body)) text = body;
    } finally {
      client.close();
    }
  } else if (File(target).existsSync()) {
    text = File(target).readAsStringSync();
  }
  if (text == null) return null;
  try {
    final decoded = jsonDecode(text);
    return decoded is Map<String, Object?> ? decoded : null;
  } on FormatException {
    return null;
  }
}

Future<int> _mainList(String listTarget, String? keysTarget) async {
  final list = await _loadJson(listTarget);
  if (list == null) {
    stderr.writeln('Could not read a feed list at $listTarget');
    return 2;
  }
  final publisher = list['publisher'];
  final keysAt =
      keysTarget ??
      (publisher is String
          ? '${publisher.replaceAll(RegExp(r'/+$'), '')}/keys.ansybl'
          : null);
  final bundle = keysAt == null ? null : await _loadJson(keysAt);
  if (bundle == null) {
    stderr.writeln("Could not read the publisher's key bundle at $keysAt");
    return 2;
  }
  return reportList(list, bundle, stdout);
}

/// Writes a report of a feed list checked against its publisher's key
/// bundle (ANSYBL-LIST §5 step 1); returns the exit code.
Future<int> reportList(
  Map<String, Object?> list,
  Map<String, Object?> bundle,
  IOSink out,
) async {
  final check = await checkFeedList11(list, bundle);
  out
    ..writeln('List      ${check.title ?? '(no title)'}')
    ..writeln('By        ${check.fingerprint ?? '?'}')
    ..writeln(
      'Sources   ${check.sources.length}${check.unlisted ? ' (unlisted: shared by link)' : ''}',
    );
  for (final s in check.sources) {
    out.writeln('  - ${s.title ?? s.feedRoot}  ${s.fingerprint}');
  }
  return _verdict(check.problems, out);
}

int _verdict(List<Problem> problems, IOSink out) {
  if (problems.isEmpty) {
    out.writeln('\nPASS');
    return 0;
  }
  out.writeln('\nProblems (${problems.length}):');
  for (final p in problems) {
    out.writeln('  - $p');
  }
  out.writeln('FAIL');
  return 1;
}

/// Writes a report of the 1.1 feed root read through [files], found at
/// [feedRoot]; returns the exit code.
Future<int> report11(FeedFiles files, Uri feedRoot, IOSink out) async {
  final check = await checkFeedRoot11(files, feedRoot: feedRoot);
  final manifest = check.manifest;
  if (check.key == null && manifest == null) {
    out.writeln('Not a feed root: ${check.problems.join('; ')}');
    return 2;
  }
  out
    ..writeln('Version   ${manifest?['version'] ?? 'none'}')
    ..writeln('Title     ${manifest?['title'] ?? '(none)'}')
    ..writeln('Identity  ${check.fingerprint ?? '(unreadable key)'}');
  for (final MapEntry(key: type, value: feed) in check.feeds.entries) {
    final state = feed.state;
    final withdrawn = {
      for (final e in feed.entries)
        if (e.kind == EntryKind.redaction) e.target,
    };
    final items = feed.entries.where((e) => e.kind == EntryKind.item);
    final gone = items.where((e) => withdrawn.contains(e.guid)).length;
    out.writeln(
      '$type: ${feed.entries.length} entries in '
      '${state == null ? '?' : state.seq + 1} chunks: ${items.length} items'
      '${gone == 0 ? '' : ', $gone withdrawn by the publisher'}',
    );
    if (feed.stale) {
      out.writeln(
        '  The open chunk is shorter than the head says: a cache serving an '
        'older copy, to retry later (ANSYBL-CHUNK §8.1).',
      );
    }
    final unknown = feed.entries.where((e) => e.kind == EntryKind.unknown);
    if (unknown.isNotEmpty) {
      out.writeln(
        '  ${unknown.length} entries of types this version does not know, '
        'checked and skipped: ${{for (final e in unknown) e.raw['type']}.join(', ')}',
      );
    }
  }
  for (final MapEntry(key: name, value: list) in check.lists.entries) {
    out.writeln('List      $name: ${list.sources.length} sources');
  }
  if (check.movedTo != null) out.writeln('Moved to  ${check.movedTo}');
  return _verdict(check.problems, out);
}

/// Writes a report of [text] to [out]; returns the exit code.
Future<int> report(String text, IOSink out) async {
  final result = readFeedDocument(text);
  final version = result.version;
  out.writeln(
    'Version   ${version.declaredText ?? 'none'}'
    ' (${version.shape.name}, ${version.support.name} support)',
  );

  final Feed feed;
  switch (result) {
    case FeedUnreadable(:final kind, :final reason):
      out.writeln('Unreadable: ${kind.name}: $reason');
      return 2;
    case FeedNotSupported():
      out.writeln(
        "Not supported: this version of the ansybl package can't read it yet",
      );
      return 2;
    case FeedIsList():
      out.writeln('A 1.1 feed list: check it with --list');
      return 2;
    case FeedIsRoot11():
      out.writeln(
        'A 1.1 manifest: check its feed root instead (the folder holding it, '
        'or its URL)',
      );
      return 2;
    case FeedRead(feed: final f):
      feed = f;
  }

  out
    ..writeln('Title     ${feed.title}')
    ..writeln(
      'Author    ${feed.author.name} ${feed.author.publicKeyText ?? '(no key)'}',
    )
    ..writeln('Items     ${feed.items.length}');

  if (feed.notes.isNotEmpty) {
    out.writeln('\nDoesn\'t follow the format exactly (${feed.notes.length}):');
    for (final note in feed.notes) {
      out.writeln('  - $note');
    }
  }

  final checks = await checkFeed10(feed);
  final partial = version.support == Support.partial;
  var problems = 0;
  out.writeln('\nItems:');
  for (final (i, check) in checks.indexed) {
    final item = feed.items[i];
    final label = switch (check.status) {
      SignatureStatus.valid
          when check.keyFromItem && check.key != feed.author.publicKey =>
        'valid, signed by its own key',
      SignatureStatus.valid => 'valid',
      SignatureStatus.mismatch when partial =>
        "couldn't be checked (newer version)",
      SignatureStatus.mismatch => "DOESN'T MATCH",
      SignatureStatus.malformed => "couldn't be checked: ${check.problem}",
    };
    if (check.status != SignatureStatus.valid) problems++;
    out
      ..writeln(
        '  ${check.status == SignatureStatus.valid ? 'ok' : '!!'} ${item.title ?? item.id}',
      )
      ..writeln('     $label')
      ..writeln('     ${item.id}');
    if (check.keyFromItem) {
      out.writeln(
        '     author ${item.author?.name ?? '?'} ${check.key ?? item.author?.publicKeyText ?? '(no key)'}',
      );
    }
  }

  out.writeln(
    problems == 0
        ? '\nAll ${checks.length} items match their signatures.'
        : '\n$problems of ${checks.length} items don\'t match or couldn\'t be checked.',
  );
  return problems == 0 ? 0 : 1;
}
