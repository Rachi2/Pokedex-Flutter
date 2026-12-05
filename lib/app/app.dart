import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/core/l10n/locale_provider.dart';
import 'package:pokedex/features/pokemon/pokemon_providers.dart';
import 'package:pokedex/features/settings/domain/entities/app_settings.dart';
import 'package:pokedex/features/settings/presentation/providers/settings_provider.dart';
import 'package:pokedex/l10n/app_localizations.dart';

import 'app_shell.dart';
import 'theme.dart';

/// Envoltorio de la app: crea el MaterialApp con los temas claro y oscuro
/// y abre el AppShell.
class PokedexApp extends ConsumerStatefulWidget {
  const PokedexApp({super.key});

  @override
  ConsumerState<PokedexApp> createState() => _PokedexAppState();
}

class _PokedexAppState extends ConsumerState<PokedexApp> {
  @override
  void initState() {
    super.initState();
    // Encendido de la sincronizacion: sin await, la app abre de inmediato
    // y el catalogo se descarga en segundo plano.
    ref.read(catalogSyncCoordinatorProvider).start();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // Tema guardado en Ajustes; mientras se lee la base, el del telefono.
      themeMode:
          (ref.watch(themePreferenceProvider).value ?? ThemePreference.system)
              .themeMode,
      // Idiomas: espanol e ingles. Con locale null sigue el del telefono;
      // si el telefono esta en otro idioma, usa el primero de la lista (ingles).
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const AppShell(),
    );
  }
}
