import 'package:pokedex/features/settings/domain/entities/app_settings.dart';

abstract class SettingsRepository {
  Stream<ThemePreference> watchTheme();

  Future<void> setTheme(ThemePreference theme);

  Stream<LanguagePreference> watchLanguage();

  Future<void> setLanguage(LanguagePreference lang);
}
