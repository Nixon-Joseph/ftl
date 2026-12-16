// Prints what the ansybl package sees in a feed: for debugging FTL, and for
// publishers checking their own feeds.
//
//   dart run ansybl:check https://example.com/feed.ansybl
//   dart run ansybl:check path/to/feed.ansybl
//
// Exit code: 0 every item matches, 1 some item doesn't match or couldn't be
// checked, 2 the feed couldn't be fetched or read.

import 'dart:io';

import 'package:ansybl/ansybl.dart';
import 'package:http/http.dart' as http;

const _userAgent = 'ansybl-check (+https://github.com/Nixon-Joseph/ftl)';

Future<void> main(List<String> args) async {
  if (args.length != 1 || args.first.startsWith('-')) {
    stderr.writeln('Usage: dart run ansybl:check <https URL or file>');
    exit(64);
  }
  final target = args.first;

  final String text;
  if (target.contains('://')) {
    final client = http.Client();
    try {
      final result = await FeedClient(
        client: client,
        userAgent: _userAgent,
      ).fetch(Uri.parse(target));
      switch (result) {
        case FetchOk(
          :final body,
          :final finalUrl,
          :final permanentUrl,
          :final contentType,
        ):
          text = body;
          stdout.writeln(
            'Fetched   $finalUrl (${contentType ?? 'no content type'})',
          );
          if (permanentUrl != null) {
            stdout.writeln('Moved to  $permanentUrl (permanent redirect)');
          }
        case FetchNotModified():
          stderr.writeln('Unexpected 304 Not Modified');
          exit(2);
        case FetchFailed(:final error, :final message):
          stderr.writeln('Could not fetch: ${error.name}: $message');
          exit(2);
      }
    } finally {
      client.close();
    }
  } else {
    final file = File(target);
    if (!file.existsSync()) {
      stderr.writeln('No such file: $target');
      exit(64);
    }
    text = file.readAsStringSync();
  }

  exit(await report(text, stdout));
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
