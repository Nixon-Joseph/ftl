import 'versions.dart';

/// An Ansybl format version, such as 1.0.
final class AnsyblVersion implements Comparable<AnsyblVersion> {
  const AnsyblVersion(this.major, this.minor);

  /// Parses `https://ansybl.org/version/<major>.<minor>`, or a bare
  /// `<major>.<minor>`; `null` for anything else.
  static AnsyblVersion? tryParse(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) return null;
    return AnsyblVersion(int.parse(match[1]!), int.parse(match[2]!));
  }

  static final _pattern = RegExp(
    r'^(?:https://ansybl\.org/version/)?(0|[1-9][0-9]{0,5})\.(0|[1-9][0-9]{0,5})$',
  );

  final int major;
  final int minor;

  /// The version as the format writes it.
  String get uri => 'https://ansybl.org/version/$major.$minor';

  @override
  int compareTo(AnsyblVersion other) =>
      major != other.major ? major - other.major : minor - other.minor;

  @override
  bool operator ==(Object other) =>
      other is AnsyblVersion && other.major == major && other.minor == minor;

  @override
  int get hashCode => Object.hash(major, minor);

  @override
  String toString() => '$major.$minor';
}

/// The layout of a document.
enum DocumentShape {
  /// One JSON document with a `version` string and an `items` array (1.0).
  feedDocument,

  /// A 1.1 feed manifest (`feed_manifest`).
  manifest,

  /// A 1.1 feed list (`feed_list`, ANSYBL-LIST §2).
  list,

  /// Not an Ansybl document FTL recognises.
  unknown,
}

/// How far FTL can read a document (D9).
enum Support {
  /// A version FTL reads fully.
  full,

  /// A newer 1.x, read as the newest version FTL knows: some content may be
  /// missing, and failed checks are "couldn't be checked".
  partial,

  /// Not readable by this version of FTL: a new major version, or a layout
  /// it doesn't read yet.
  none,
}

/// What [detectVersion] found.
final class VersionInfo {
  const VersionInfo({
    required this.shape,
    required this.support,
    this.declared,
    this.declaredText,
  });

  final DocumentShape shape;
  final Support support;

  /// The version the document declares, if FTL recognises how it's written.
  final AnsyblVersion? declared;

  /// The `version` value as written, if it's a string.
  final String? declaredText;
}

/// The newest of [versions] with [major] as its major version.
AnsyblVersion? _newest(List<String> versions, int major) {
  AnsyblVersion? newest;
  for (final text in versions) {
    final v = AnsyblVersion.tryParse(text)!;
    if (v.major == major && (newest == null || v > newest)) newest = v;
  }
  return newest;
}

/// The manifest versions: every supported version from 1.1 on.
final manifestVersions = [
  for (final v in supportedVersions)
    if (AnsyblVersion.tryParse(v)!.compareTo(const AnsyblVersion(1, 1)) >= 0) v,
];

/// Full for one of [versions], partial for a newer one of the same major
/// version, none otherwise (D9).
Support _support(AnsyblVersion declared, List<String> versions) {
  if (versions.contains('$declared')) return Support.full;
  final newest = _newest(versions, declared.major);
  if (newest == null) return Support.none;
  if (declared > newest) return Support.partial;
  return Support.none;
}

extension on AnsyblVersion {
  bool operator >(AnsyblVersion other) => compareTo(other) > 0;
}

/// Tells which version a decoded document is, and how far FTL can read it
/// (D7, D9).
///
/// The layout decides: `"type": "feed_manifest"` is 1.1; a `version` string with an
/// `items` array is the 1.0 layout. In the 1.0 layout, a missing or
/// unrecognised version is read as 1.0 (the parser notes it), a newer 1.x is
/// read partially, and a new major version isn't read.
VersionInfo detectVersion(Object? document) {
  if (document is! Map<String, Object?>) {
    return const VersionInfo(
      shape: DocumentShape.unknown,
      support: Support.none,
    );
  }

  final versionText = document['version'] is String
      ? document['version'] as String
      : null;
  final declared = versionText == null
      ? null
      : AnsyblVersion.tryParse(versionText);

  if (document['type'] == 'feed_manifest') {
    // A 1.1 manifest (ANSYBL-CORE §8.1): its feed root is read with
    // FeedReader11. A newer 1.x is read as 1.1 (D9).
    final version = declared ?? const AnsyblVersion(1, 1);
    return VersionInfo(
      shape: DocumentShape.manifest,
      support: _support(version, manifestVersions),
      declared: version,
      declaredText: versionText,
    );
  }

  if (document['type'] == 'feed_list') {
    final version = declared ?? const AnsyblVersion(1, 1);
    return VersionInfo(
      shape: DocumentShape.list,
      support: _support(version, manifestVersions),
      declared: version,
      declaredText: versionText,
    );
  }

  if (document['items'] is! List) {
    return VersionInfo(
      shape: DocumentShape.unknown,
      support: Support.none,
      declared: declared,
      declaredText: versionText,
    );
  }

  return VersionInfo(
    shape: DocumentShape.feedDocument,
    support: declared == null
        ? Support.full
        : _support(declared, documentVersions),
    declared: declared,
    declaredText: versionText,
  );
}
