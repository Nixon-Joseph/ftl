import 'package:ansybl/ansybl.dart' show AnsyblVersion;

/// The version a feed declares, as people read it ("1.2"), from `version`
/// as written; "a newer version" when it can't be read.
String versionName(String? declaredText) {
  final v = declaredText == null ? null : AnsyblVersion.tryParse(declaredText);
  return v == null ? 'a newer version' : 'Ansybl $v';
}

/// The banner on a newer 1.x feed and its preview (F6, D9).
String partialSupportMessage(String? declaredText) =>
    'This feed uses ${versionName(declaredText)}, which this version of FTL '
    "doesn't fully support. Some content may be missing.";

/// The message for a new major version (F6, D9).
String noSupportMessage(String? declaredText) =>
    'This feed uses ${versionName(declaredText)}, which FTL can\'t read yet. '
    'It will be tried again after FTL updates.';
