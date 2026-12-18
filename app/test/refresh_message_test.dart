import 'package:flutter_test/flutter_test.dart';
import 'package:ftl/features/common/refresh_message.dart';
import 'package:ftl/sync/refresher.dart';

void main() {
  const ok = RefreshResult.updated;
  const failed = RefreshResult.failed;
  const offline = RefreshResult.offline;

  test('refresh messages (F3, F10)', () {
    expect(refreshMessage([]), isNull);
    expect(refreshMessage([ok, RefreshResult.notModified]), isNull);
    expect(refreshMessage([offline, offline]), offlineMessage);
    expect(refreshMessage([ok, failed]), "1 feed couldn't be refreshed");
    expect(refreshMessage([failed, failed]), "2 feeds couldn't be refreshed");
  });
}
