import 'package:pokedex/features/settings/domain/entities/app_settings.dart';

/// Contrato de ajustes: lo que la app puede pedir sobre el tema. watchTheme
/// es un stream para que la app cambie al momento.
abstract class SettingsRepository {
  /// El tema guardado y cada cambio; sin nada guardado, system.
  Stream<ThemePreference> watchTheme();

  /// Guarda el tema encima del anterior.
  Future<void> setTheme(ThemePreference theme);
}
