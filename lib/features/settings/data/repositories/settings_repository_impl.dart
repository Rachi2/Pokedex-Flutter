import 'package:pokedex/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:pokedex/features/settings/domain/entities/app_settings.dart';
import 'package:pokedex/features/settings/domain/repositories/settings_repository.dart';

/// Encargado de ajustes: cumple SettingsRepository convirtiendo entre el
/// texto guardado y el enum.
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._local);

  final SettingsLocalDataSource _local;

  @override
  Future<void> setTheme(ThemePreference theme) {
    return _local.saveValue(SettingsLocalDataSource.themeKey, theme.name);
  }

  @override
  Stream<ThemePreference> watchTheme() {
    return _local
        .watchValue(SettingsLocalDataSource.themeKey)
        // Sin fila o con un texto desconocido, se sigue al telefono.
        .map(
          (value) => ThemePreference.values.firstWhere(
            (t) => t.name == value,
            orElse: () => ThemePreference.system,
          ),
        )
        // Sin repetidos: preferences tambien guarda el filtro del catalogo
        // y el idioma, y cada escritura ahi haria emitir de nuevo.
        .distinct();
  }
}
