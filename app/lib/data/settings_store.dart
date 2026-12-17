import 'database.dart';

/// When remote images load (D19).
enum LoadImages {
  /// As soon as they're shown: the default.
  always,

  /// Only after a tap on the placeholder, which shows the image's host.
  whenTapped,
}

/// Settings that aren't about one list or screen.
final class SettingsStore {
  SettingsStore(this._db);

  final AppDatabase _db;

  static const _loadImagesKey = 'images.load';

  Stream<LoadImages> watchLoadImages() =>
      (_db.select(
        _db.settings,
      )..where((s) => s.key.equals(_loadImagesKey))).watchSingleOrNull().map(
        (row) => LoadImages.values.asNameMap()[row?.value] ?? LoadImages.always,
      );

  Future<void> setLoadImages(LoadImages value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: _loadImagesKey, value: value.name),
      );
}
