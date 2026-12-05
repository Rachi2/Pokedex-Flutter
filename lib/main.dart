import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/features/pokemon/presentation/providers/catalog_layout_provider.dart';

import 'app/app.dart';
import 'core/l10n/locale_provider.dart';
import 'features/settings/presentation/providers/settings_provider.dart';

/// Punto de partida: crea el contenedor de Riverpod, donde viven todos los
/// providers, y abre la app.
///
/// Antes del primer cuadro lee el tema y el idioma guardados (mientras se
/// ve la pantalla de carga del sistema). Sin esto la app abria un instante
/// con el tema y el idioma del telefono y luego saltaba a los elegidos.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer();
  await _preloadPreferences(container);
  runApp(
    UncontrolledProviderScope(container: container, child: const PokedexApp()),
  );
}

/// Arranque con preferencias: espera a que el tema y el idioma salgan de la
/// base. Si tarda mas de 2 s o falla, la app abre igual y los aplica al
/// llegar.
Future<void> _preloadPreferences(ProviderContainer container) async {
  try {
    // Leer localeProvider arranca su lectura de la base; leer el codigo
    // aqui despues entra en la misma cola de Drift, asi que cuando termina
    // el provider ya tiene el idioma guardado.
    container.read(localeProvider);
    await Future.wait([
      container.read(themePreferenceProvider.future),
      container.read(localeLocalDataSourceProvider).loadLanguageCode(),
      container.read(catalogLayoutProvider.future),
    ]).timeout(const Duration(seconds: 2));
    // Un turno mas para que el provider del idioma publique su estado.
    await Future<void>.delayed(Duration.zero);
  } on Object catch (error) {
    debugPrint('[Arranque] Preferencias sin precargar: $error');
  }
}
