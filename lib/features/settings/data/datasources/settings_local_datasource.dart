import 'package:pokedex/core/database/app_database.dart';

/// Estante de ajustes: lee y escribe ajustes en la tabla preferences
/// (clave-valor). Solo maneja texto, no sabe de enums, asi sirve para
/// cualquier ajuste nuevo sin migrar.
class SettingsLocalDataSource {
  SettingsLocalDataSource(this._db);

  final AppDatabase _db;

  /// Clave de la fila del tema en preferences.
  static const themeKey = 'theme';

  /// El valor guardado con [key] y cada cambio; null si todavia no hay fila.
  Stream<String?> watchValue(String key) {
    final table = _db.preferencesTable;
    return (_db.select(table)..where((t) => t.key.equals(key)))
        .watchSingleOrNull()
        .map((row) => row?.value);
  }

  /// Escribe [value] con [key]: si la fila existe la pisa, nunca duplica.
  Future<void> saveValue(String key, String value) {
    return _db
        .into(_db.preferencesTable)
        .insertOnConflictUpdate(
          PreferencesTableCompanion.insert(key: key, value: value),
        );
  }
}
