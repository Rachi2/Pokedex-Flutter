import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/app_settings.dart';
import '../../settings_providers.dart';

/// Paleta en vivo: el tema activo. Escucha el stream de Drift para
/// actualizar la app en vivo cuando cambia desde Ajustes.
final themePreferenceProvider = StreamProvider<ThemePreference>((ref) {
  return ref.watch(settingsRepositoryProvider).watchTheme();
});

/// Pincel del tema: la accion para guardar el tema elegido. Al escribir en
/// Drift, [themePreferenceProvider] emite el nuevo valor solo.
final setThemeProvider = Provider<Future<void> Function(ThemePreference)>((
  ref,
) {
  final repository = ref.watch(settingsRepositoryProvider);
  return repository.setTheme;
});

/// Traductor al tema de Flutter: el dominio no conoce ThemeMode, asi que
/// la conversion se hace aqui, en la presentacion.
extension ThemePreferenceMode on ThemePreference {
  ThemeMode get themeMode => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };
}
