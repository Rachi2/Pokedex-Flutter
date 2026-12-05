import 'package:flutter/material.dart';
import 'package:pokedex/core/l10n/l10n_context.dart';

import '../../domain/entities/pokemon.dart';
import 'pokemon_art_hero.dart';
import 'pokemon_image.dart';
import 'type_chip.dart';

/// Presentacion de datos: formato de un Pokémon para mostrarlo en pantalla.
/// También lo puede usar la página de detalle.
extension PokemonDisplay on Pokemon {
  /// Nombre bonito: PokeAPI lo manda en minúsculas ("bulbasaur", "mr-mime").
  String get displayName => name
      .split('-')
      .map(
        (part) =>
            part.isEmpty ? part : part[0].toUpperCase() + part.substring(1),
      )
      .join('-');

  /// Etiqueta de numero: Pokédex nacional con tres cifras (#001, #1025).
  String get dexLabel => '#${nationalDexNumber.toString().padLeft(3, '0')}';

  /// Tinte: fondo del cuadro de la imagen, el color del tipo principal.
  Color imageTint(ThemeData theme) => types.isEmpty
      ? theme.colorScheme.surfaceContainerHighest
      : TypeStyle.of(types.first.name).backgroundFor(theme.brightness);

  /// Tinta: color para lo que se dibuja encima de [imageTint].
  Color imageInk(ThemeData theme) => types.isEmpty
      ? theme.colorScheme.onSurfaceVariant
      : TypeStyle.of(types.first.name).foregroundFor(theme.brightness);

  /// Frase para el lector de pantalla: nombre, número y tipos, en el
  /// idioma de la app.
  String semanticSummaryOf(BuildContext context) {
    final texts = context.texts;
    final typeNames = types
        .map((t) => TypeStyle.of(t.name).labelOf(context))
        .join(texts.andSeparator);
    return typeNames.isEmpty
        ? texts.pokemonSummary(displayName, nationalDexNumber)
        : texts.pokemonSummaryTyped(displayName, nationalDexNumber, typeNames);
  }
}

/// Tarjeta de lista: imagen, nombre, número y tipos. Tocarla abre el detalle.
/// A la derecha va [trailing] (el corazón de favoritos) o, si no hay, una
/// flecha.
class PokemonListTile extends StatelessWidget {
  const PokemonListTile({
    super.key,
    required this.pokemon,
    required this.onTap,
    this.trailing,
    this.heroTag,
  });

  /// Alto de cada fila con el texto al 100 % (88 de tarjeta + 8 de
  /// separación). Las filas grises de carga, que no tienen texto, usan este.
  static const double height = 96;

  /// Alto a la medida: el alto de la fila con el tamaño de texto del
  /// teléfono. La lista lo usa como `itemExtent`, así sigue sin medir cada
  /// fila para saber dónde va el scroll, pero con texto grande la fila
  /// crece lo justo para el nombre y los tipos en vez de desbordarse.
  static double heightOf(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final name = lineHeight(
      textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      scaler,
    );
    // El chip suma 3 de relleno arriba y 3 abajo (TypeChip).
    final chip =
        lineHeight(
          textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
          scaler,
        ) +
        6;
    final content = (name + 6 + chip).clamp(_boxSize, double.infinity);
    // 12 + 12 de relleno de la tarjeta y 4 + 4 de margen.
    return (content + 24 + margin.vertical).ceilToDouble();
  }

  /// Regla del texto: cuánto mide una línea de [style] con [scaler].
  static double lineHeight(TextStyle? style, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: 'Ág', style: style),
      textScaler: scaler,
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final height = painter.height;
    painter.dispose();
    return height;
  }

  /// Margen de cada tarjeta; las filas grises de carga usan el mismo.
  static const EdgeInsets margin = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 4,
  );

  static const double _boxSize = 64;
  static const double _imageSize = 56;

  final Pokemon pokemon;
  final VoidCallback onTap;

  /// Lo que va a la derecha, con su propio toque y su propia etiqueta para
  /// el lector de pantalla.
  final Widget? trailing;

  /// Etiqueta del vuelo de la imagen al detalle; null = sin vuelo.
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final types = pokemon.types;

    return Card(
      margin: margin,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        // El lector de pantalla usa la etiqueta de adentro: sin esto veia
        // un boton extra, sin nombre, alrededor de la fila y el corazon.
        excludeFromSemantics: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              Expanded(
                // Una sola etiqueta para el lector de pantalla en vez de
                // leer cada pedazo por separado. El corazón queda fuera
                // para que se pueda tocar aparte.
                child: Semantics(
                  button: true,
                  label: pokemon.semanticSummaryOf(context),
                  onTap: onTap,
                  excludeSemantics: true,
                  child: Row(
                    children: [
                      Container(
                        width: _boxSize,
                        height: _boxSize,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: pokemon.imageTint(theme),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: PokemonArtHero(
                          tag: heroTag,
                          child: PokemonImage(
                            url: pokemon.imageUrl,
                            size: _imageSize,
                            semanticLabel: context.texts.imageOf(
                              pokemon.displayName,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Nombre y número en la misma línea, alineados
                            // por la base del texto aunque tengan distinto
                            // tamaño.
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Flexible(
                                  child: Text(
                                    pokemon.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  pokemon.dexLabel,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            TypeChipStrip(types: types),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              trailing ??
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(Icons.chevron_right, color: scheme.outline),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
