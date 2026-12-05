import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/core/di/core_providers.dart';
import 'package:pokedex/l10n/app_localizations.dart';

import 'locale_local_datasource.dart';

/// Memoria del idioma en Drift.
final localeLocalDataSourceProvider = Provider<LocaleLocalDataSource>((ref) {
  return LocaleLocalDataSource(ref.watch(databaseProvider));
});

/// Idioma elegido: null sigue el del telefono; si no, espanol o ingles. El
/// MaterialApp lo escucha y Ajustes lo cambia con [LocaleNotifier.choose].
final localeProvider = NotifierProvider<LocaleNotifier, Locale?>(
  LocaleNotifier.new,
);

/// Lee el idioma guardado al abrir la app y guarda cada cambio.
class LocaleNotifier extends Notifier<Locale?> {
  /// true cuando el usuario ya eligio: si lo guardado llega despues, no lo
  /// pisa.
  var _touched = false;

  @override
  Locale? build() {
    _restore();
    return null;
  }

  Future<void> _restore() async {
    final String? code;
    try {
      code = await ref.read(localeLocalDataSourceProvider).loadLanguageCode();
    } on Object {
      return; // Sin idioma guardado se sigue el del sistema.
    }
    if (!ref.mounted || _touched || code == null) return;
    state = _supported(code);
  }

  /// Cambia el idioma de la app; con null vuelve al del telefono.
  void choose(Locale? locale) {
    _touched = true;
    state = locale == null ? null : _supported(locale.languageCode);
    ref
        .read(localeLocalDataSourceProvider)
        .saveLanguageCode(state?.languageCode)
        .ignore();
  }

  /// Solo se aceptan los idiomas que tienen textos; otro codigo vuelve al
  /// del sistema.
  Locale? _supported(String code) {
    for (final locale in AppLocalizations.supportedLocales) {
      if (locale.languageCode == code) return locale;
    }
    return null;
  }
}
