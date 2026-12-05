import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/app_settings.dart';
import '../../settings_providers.dart';

/// Preferencia de tema activa. Escucha el stream de Drift para actualizar
/// la app en vivo cuando cambia desde Ajustes.
final themePreferenceProvider = StreamProvider<ThemePreference>((ref) {
  return ref.watch(settingsRepositoryProvider).watchTheme();
});

/// Preferencia de idioma activa. Escucha el stream de Drift para actualizar
/// los textos de la app en vivo cuando cambia desde Ajustes.
final languagePreferenceProvider = StreamProvider<LanguagePreference>((ref) {
  return ref.watch(settingsRepositoryProvider).watchLanguage();
});

/// Accion para guardar el tema elegido. Al escribir en Drift, el stream de
/// [themePreferenceProvider] emite el nuevo valor automaticamente.
final setThemeProvider = Provider<Future<void> Function(ThemePreference)>((
  ref,
) {
  final repository = ref.watch(settingsRepositoryProvider);
  return repository.setTheme;
});

/// Accion para guardar el idioma elegido. Al escribir en Drift, el stream de
/// [languagePreferenceProvider] emite el nuevo valor automaticamente.
final setLanguageProvider = Provider<Future<void> Function(LanguagePreference)>(
  (ref) {
    final repository = ref.watch(settingsRepositoryProvider);
    return repository.setLanguage;
  },
);
