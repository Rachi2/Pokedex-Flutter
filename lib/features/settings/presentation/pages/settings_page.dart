import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/core/l10n/locale_provider.dart';
import 'package:pokedex/l10n/app_localizations.dart';

import '../../../../core/di/core_providers.dart';
import '../../../../core/network/api_outage_simulator.dart';
import '../../../trivia/presentation/pages/trivia_preview_page.dart';
import '../../domain/entities/app_settings.dart';
import '../providers/settings_provider.dart';

/// Tablero de ajustes: el tema, el idioma y, solo en modo depuracion, el
/// simulador de API caida. Cada cambio se guarda en la base y la app lo
/// aplica al momento, sin reiniciar.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        _SectionTitle(texts.themeTitle),
        const _ThemeChooser(),
        const Divider(),
        _SectionTitle(texts.languageTitle),
        const _LanguageChooser(),
        if (kDebugMode) ...[
          const Divider(),
          _SectionTitle(texts.settingsDebug),
          SwitchListTile(
            secondary: const Icon(Icons.cloud_off_outlined),
            title: Text(texts.simulateOutage),
            subtitle: Text(texts.simulateOutageBody),
            value: ref.watch(apiOutageSimulatorProvider),
            onChanged: (enabled) {
              ref.read(apiOutageSimulatorProvider.notifier).setEnabled(enabled);
              // El monitor comprueba la API cada 30 s; asi lo hace ya.
              ref.read(connectivityRepositoryProvider).recheck();
            },
          ),
          ListTile(
            leading: const Icon(Icons.quiz_outlined),
            title: Text(texts.triviaPreview),
            subtitle: Text(texts.triviaPreviewBody),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const TriviaPreviewPage(),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Muestrario de temas: las tres opciones de tema como botones de radio.
/// Lee el tema guardado y, al elegir otro, lo guarda; la app entera cambia
/// porque el MaterialApp escucha el mismo provider.
class _ThemeChooser extends ConsumerWidget {
  const _ThemeChooser();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final current =
        ref.watch(themePreferenceProvider).value ?? ThemePreference.system;

    return RadioGroup<ThemePreference>(
      groupValue: current,
      onChanged: (theme) {
        if (theme != null) ref.read(setThemeProvider)(theme);
      },
      child: Column(
        children: [
          _Option(
            value: ThemePreference.system,
            icon: Icons.brightness_auto_outlined,
            label: texts.themeSystem,
          ),
          _Option(
            value: ThemePreference.light,
            icon: Icons.light_mode_outlined,
            label: texts.themeLight,
          ),
          _Option(
            value: ThemePreference.dark,
            icon: Icons.dark_mode_outlined,
            label: texts.themeDark,
          ),
        ],
      ),
    );
  }
}

/// Atril de idiomas: sistema, español o inglés. Usa el localeProvider de
/// core/l10n, que guarda el idioma y cambia los textos al momento.
class _LanguageChooser extends ConsumerWidget {
  const _LanguageChooser();

  /// Codigo de la opcion «según el sistema» (localeProvider usa null).
  static const _system = 'system';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final current = ref.watch(localeProvider)?.languageCode ?? _system;

    return RadioGroup<String>(
      groupValue: current,
      onChanged: (code) {
        if (code == null) return;
        ref
            .read(localeProvider.notifier)
            .choose(code == _system ? null : Locale(code));
      },
      child: Column(
        children: [
          _Option(
            value: _system,
            icon: Icons.phone_android_outlined,
            label: texts.languageSystem,
          ),
          _Option(
            value: 'es',
            icon: Icons.translate_outlined,
            label: texts.languageSpanish,
          ),
          _Option(
            value: 'en',
            icon: Icons.translate_outlined,
            label: texts.languageEnglish,
          ),
        ],
      ),
    );
  }
}

/// Renglon de una opcion: icono, texto y el boton de radio. Toda la fila
/// es tocable (mas de 48 de alto) y el lector de pantalla la lee como un
/// boton de radio con su estado.
class _Option<T> extends StatelessWidget {
  const _Option({required this.value, required this.icon, required this.label});

  final T value;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<T>(
      value: value,
      secondary: Icon(icon),
      title: Text(label),
      controlAffinity: ListTileControlAffinity.trailing,
    );
  }
}

/// Titular de cada grupo de ajustes, en el color principal del tema.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
