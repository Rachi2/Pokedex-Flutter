import 'package:pokedex/core/database/app_database.dart';

class SettingsLocalDataSource {
  SettingsLocalDataSource(this._db);

  final AppDatabase _db;

  static const themeKey = 'theme';
  static const languageKey = 'language';

  Stream<String?> watchValue(String key) {
    final table = _db.preferencesTable;
    return (_db.select(table)..where((t) => t.key.equals(key)))
        .watchSingleOrNull()
        .map((row) => row?.value);
  }

  Future<void> saveValue(String key, String value) {
    return _db
        .into(_db.preferencesTable)
        .insertOnConflictUpdate(
          PreferencesTableCompanion.insert(key: key, value: value),
        );
  }
}
