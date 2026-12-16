/// Reading and checking Ansybl feeds: signed feeds, an alternative to RSS.
///
/// Plain Dart, with no Flutter and no I/O besides an injected HTTP client.
library;

export 'src/canonical_json.dart';
export 'src/client.dart';
export 'src/crypto.dart';
export 'src/detect.dart';
export 'src/model/feed.dart';
export 'src/model/item.dart';
export 'src/read.dart';
export 'src/v1_0/check.dart';
export 'src/v1_0/parser.dart' show UnreadableFeedException, parseFeed10;
export 'src/v1_0/signing.dart' show SigningDataException, itemSigningData10;
export 'src/versions.dart';
