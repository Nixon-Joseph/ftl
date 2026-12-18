/// The Ansybl versions this package reads, oldest first.
///
/// This list only ever grows: a version once read is read for good (FTL's
/// decision D7). Ansybl 1.1 is read from FTL's Phase 6 (D41).
const List<String> supportedVersions = ['1.0', '1.1'];

/// The versions written as one feed document (the 1.0 layout). Since 1.1 a
/// feed is a feed root, so a one-document feed declaring 1.1 or later is a
/// newer 1.x read as 1.0 (D9).
const List<String> documentVersions = ['1.0'];
