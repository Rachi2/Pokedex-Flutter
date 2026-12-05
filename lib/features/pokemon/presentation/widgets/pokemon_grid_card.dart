import 'package:flutter/material.dart';
import 'package:pokedex/core/l10n/l10n_context.dart';

import '../../domain/entities/pokemon.dart';
import 'pokemon_art_hero.dart';
import 'pokemon_image.dart';
import 'pokemon_list_tile.dart';
import 'type_chip.dart';

/// Ficha de cuadricula: la vista en dos columnas del catalogo. Arriba la
/// imagen sobre el color del tipo principal, con el numero y una Pokeball
/// de marca de agua; abajo el nombre y los tipos.
class PokemonGridCard extends StatelessWidget {
  const PokemonGridCard({
    super.key,
    required this.pokemon,
    required this.onTap,
    this.trailing,
    this.heroTag,
  });

  /// Altura de ficha con el texto al 100 %.
  static const double height = 220;

  /// Medida elástica: la altura de la ficha con el tamaño de texto del
  /// teléfono. La cuadricula la usa como `mainAxisExtent` para no medir
  /// cada una (igual que la lista con [PokemonListTile.heightOf]); con texto
  /// grande, la ficha crece lo que crecen el nombre y los tipos, y la imagen
  /// conserva su espacio.
  static double heightOf(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    double lines(TextScaler scaler) =>
        PokemonListTile.lineHeight(
          textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          scaler,
        ) +
        PokemonListTile.lineHeight(
          textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
          scaler,
        );
    final extra =
        lines(MediaQuery.textScalerOf(context)) - lines(TextScaler.noScaling);
    return (height + extra.clamp(0, double.infinity)).ceilToDouble();
  }

  final Pokemon pokemon;
  final VoidCallback onTap;

  /// Lo que va en la esquina de la imagen (el corazon de favoritos).
  final Widget? trailing;

  /// Etiqueta del vuelo de la imagen al detalle; null = sin vuelo.
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ink = pokemon.imageInk(theme);

    return Card(
      margin: const EdgeInsets.all(4),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        // Igual que la fila: la etiqueta la pone el Semantics de adentro.
        excludeFromSemantics: true,
        child: Stack(
          children: [
            Semantics(
              button: true,
              label: pokemon.semanticSummaryOf(context),
              onTap: onTap,
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: pokemon.imageTint(theme),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -18,
                            bottom: -18,
                            child: SizedBox.square(
                              dimension: 96,
                              child: CustomPaint(
                                painter: _WatermarkPainter(
                                  ink.withValues(alpha: 0.12),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 10,
                            top: 8,
                            child: Text(
                              pokemon.dexLabel,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: ink,
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: PokemonArtHero(
                                tag: heroTag,
                                child: PokemonImage(
                                  url: pokemon.imageUrl,
                                  size: 96,
                                  semanticLabel: context.texts.imageOf(
                                    pokemon.displayName,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pokemon.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TypeChipStrip(types: pokemon.types),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null)
              Positioned(
                top: 4,
                right: 4,
                child: DecoratedBox(
                  // Circulo claro detras del corazon para que se vea sobre
                  // cualquier color de tipo.
                  decoration: BoxDecoration(
                    color: scheme.surface.withValues(alpha: 0.7),
                    shape: BoxShape.circle,
                  ),
                  child: trailing,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Marca de agua: contorno de una Pokeball en un solo color.
class _WatermarkPainter extends CustomPainter {
  _WatermarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final stroke = size.width * 0.08;
    final radius = size.width / 2 - stroke / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = color;

    final button = radius * 0.3;
    canvas.drawCircle(center, radius, paint);
    canvas.drawCircle(center, button, paint);
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx - button, center.dy),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx + button, center.dy),
      Offset(center.dx + radius, center.dy),
      paint,
    );
  }

  @override
  bool shouldRepaint(_WatermarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
