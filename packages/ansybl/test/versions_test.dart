import 'package:ansybl/ansybl.dart';
import 'package:test/test.dart';

void main() {
  test('supported versions are unique and listed oldest first', () {
    expect(supportedVersions.toSet(), hasLength(supportedVersions.length));
    final sorted = [...supportedVersions]..sort(_compareVersions);
    expect(supportedVersions, sorted);
  });
}

int _compareVersions(String a, String b) {
  final pa = a.split('.').map(int.parse).toList();
  final pb = b.split('.').map(int.parse).toList();
  for (var i = 0; i < pa.length && i < pb.length; i++) {
    if (pa[i] != pb[i]) return pa[i].compareTo(pb[i]);
  }
  return pa.length.compareTo(pb.length);
}
