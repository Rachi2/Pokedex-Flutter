import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/core/widgets/fade_on_change.dart';
import 'package:pokedex/features/connectivity/presentation/widgets/connectivity_indicator.dart';
import 'package:pokedex/features/favorites/presentation/pages/favorites_page.dart';
import 'package:pokedex/features/pokemon/presentation/pages/catalog_page.dart';
import 'package:pokedex/features/pokemon/presentation/providers/catalog_provider.dart';
import 'package:pokedex/features/settings/presentation/pages/settings_page.dart';
import 'package:pokedex/features/trivia/presentation/pages/trivia_page.dart';
import 'package:pokedex/features/trivia/presentation/providers/trivia_game_provider.dart';
import 'package:pokedex/l10n/app_localizations.dart';

/// Armazon de las pantallas principales: el indicador de conectividad fijo
/// arriba y la barra de navegacion inferior.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  var _selectedIndex = 0;

  static const _triviaTab = 2;

  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // App en segundo plano: el reloj de la trivia también se detiene.
    _lifecycle = AppLifecycleListener(
      onHide: () => ref.read(triviaGameProvider.notifier).pause(),
      onShow: _syncTriviaClock,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Guardián del cronómetro: la trivia solo cuenta el tiempo mientras su
  /// pestaña está a la vista.
  void _syncTriviaClock() {
    final game = ref.read(triviaGameProvider.notifier);
    _selectedIndex == _triviaTab ? game.resume() : game.pause();
  }

  @override
  Widget build(BuildContext context) {
    final syncStatus = ref.watch(catalogSyncStatusProvider).value;
    final texts = AppLocalizations.of(context);
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return Scaffold(
      appBar: AppBar(
        title: const _BrandTitle(),
        actions: [
          if (isLandscape)
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                // Si el texto es largo se pone pequeno en vez de salirse de la barra.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ConnectivityIndicator(
                    syncStatus: syncStatus,
                    compact: true,
                  ),
                ),
              ),
            ),
          // Sin botón de actualizar: con la API disponible la app actualiza
          // sola (Online-Preferred), y a mano se desliza la lista hacia abajo.
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          if (!isLandscape) ConnectivityIndicator(syncStatus: syncStatus),
          Expanded(
            // IndexedStack mantiene cada pestaña viva al cambiar de una a otra,
            // asi el catalogo no pierde la posicion del scroll. El fundido
            // suaviza el cambio sin reconstruir las pestañas.
            child: FadeOnChange(
              value: _selectedIndex,
              child: IndexedStack(
                index: _selectedIndex,
                children: [
                  const CatalogPage(),
                  const FavoritesPage(),
                  // Desde el aviso de pocos Pokémon se salta al catálogo.
                  TriviaPage(
                    onOpenCatalog: () {
                      setState(() => _selectedIndex = 0);
                      _syncTriviaClock();
                    },
                  ),
                  const SettingsPage(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
          _syncTriviaClock();
        },
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.catching_pokemon_outlined),
            selectedIcon: Icon(Icons.catching_pokemon),
            label: texts.navCatalog,
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: texts.navFavorites,
          ),
          NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            selectedIcon: Icon(Icons.quiz),
            label: texts.navTrivia,
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: texts.navSettings,
          ),
        ],
      ),
    );
  }
}

/// Emblema de la cabecera: la Pokéball + "Pokédex", como en el diseño.
class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 32,
          child: CustomPaint(
            // Borde negro en los dos temas, como una Pokéball de verdad.
            painter: _PokeballPainter(outline: const Color(0xFF231919)),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'Pokédex',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}

/// Trazado de la Pokéball a color: mitad de arriba roja, de abajo blanca,
/// franja y botón.
class _PokeballPainter extends CustomPainter {
  _PokeballPainter({required this.outline});

  final Color outline;

  static const _red = Color(0xFFC62839);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final stroke = size.width * 0.067;
    final radius = size.width / 2 - stroke / 2;
    final circle = Rect.fromCircle(center: center, radius: radius);

    final fill = Paint()..style = PaintingStyle.fill;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = outline;

    // Mitades: arcos de 180° (pi). El de arriba empieza a la izquierda.
    canvas.drawArc(circle, pi, pi, true, fill..color = _red);
    canvas.drawArc(circle, 0, pi, true, fill..color = Colors.white);
    canvas.drawCircle(center, radius, line);

    // Franja del medio, cortada por el botón.
    final button = radius * 0.32;
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx - button, center.dy),
      line,
    );
    canvas.drawLine(
      Offset(center.dx + button, center.dy),
      Offset(center.dx + radius, center.dy),
      line,
    );
    canvas.drawCircle(center, button, fill..color = Colors.white);
    canvas.drawCircle(center, button, line);
  }

  @override
  bool shouldRepaint(_PokeballPainter oldDelegate) =>
      oldDelegate.outline != outline;
}
