import 'package:pokedex/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:pokedex/features/settings/domain/entities/app_settings.dart';
import 'package:pokedex/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._local);

  final SettingsLocalDataSource _local;

  @override
  Future<void> setLanguage(LanguagePreference lang) {
    return _local.saveValue(SettingsLocalDataSource.languageKey, lang.name);
  }

  @override
  Future<void> setTheme(ThemePreference theme) {
    return _local.saveValue(SettingsLocalDataSource.themeKey, theme.name);
  }

  @override
  Stream<LanguagePreference> watchLanguage() {
    return _local
        .watchValue(SettingsLocalDataSource.languageKey)
        .map(
          (value) => LanguagePreference.values.firstWhere(
            (l) => l.name == value,
            orElse: () => LanguagePreference.system,
          ),
        )
        .distinct();
  }

  @override
  Stream<ThemePreference> watchTheme() {
    return _local
        .watchValue(SettingsLocalDataSource.themeKey)
        .map(
          (value) => ThemePreference.values.firstWhere(
            (t) => t.name == value,
            orElse: () => ThemePreference.system,
          ),
        )
        .distinct();
  }
}
