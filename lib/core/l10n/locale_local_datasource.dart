import 'package:pokedex/core/database/app_database.dart';

/// Memoria del idioma: guarda en la tabla preferences el idioma que eligio
/// el usuario ('es' o 'en'). Sin fila, la app sigue el idioma del telefono.
class LocaleLocalDataSource {
  LocaleLocalDataSource(this._db);

  final AppDatabase _db;

  /// Clave de la fila en preferences.
  static const localeKey = 'locale';

  /// Lee el codigo guardado, o null si se usa el del sistema.
  Future<String?> loadLanguageCode() async {
    final row = await (_db.select(
      _db.preferencesTable,
    )..where((t) => t.key.equals(localeKey))).getSingleOrNull();
    return row?.value;
  }

  /// Guarda el codigo; con null borra la fila y vuelve al del sistema.
  Future<void> saveLanguageCode(String? code) async {
    final table = _db.preferencesTable;
    if (code == null) {
      await (_db.delete(table)..where((t) => t.key.equals(localeKey))).go();
      return;
    }
    await _db
        .into(table)
        .insertOnConflictUpdate(
          PreferencesTableCompanion.insert(key: localeKey, value: code),
        );
  }
}
