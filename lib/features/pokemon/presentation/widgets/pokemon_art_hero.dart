import 'package:flutter/material.dart';

/// De donde se abrio el detalle. Va en la etiqueta del Hero porque el
/// catalogo y Favoritos viven a la vez en el IndexedStack: si los dos usaran
/// solo el id, un Pokemon favorito tendria dos Hero con la misma etiqueta y
/// Flutter lo marca como error.
enum HeroSource { catalog, favorites }

/// Vuelo de la imagen: envuelve la imagen de un Pokémon en un Hero para que
/// «vuele» de la lista o la ficha al cuadro grande del detalle, y de vuelta
/// al regresar. Sin [tag] no hace nada (por ejemplo, al abrir una evolución).
class PokemonArtHero extends StatelessWidget {
  const PokemonArtHero({super.key, required this.tag, required this.child});

  /// Etiqueta compartida por las dos pantallas; ver [tagFor].
  final Object? tag;
  final Widget child;

  /// Etiqueta de un Pokémon según de dónde se abrió.
  static String tagFor(HeroSource source, int pokemonId) =>
      'pokemon-art-${source.name}-$pokemonId';

  @override
  Widget build(BuildContext context) {
    final tag = this.tag;
    if (tag == null) return child;

    return Hero(
      tag: tag,
      // Durante el vuelo se dibuja la imagen de la pantalla de salida, que ya
      // está cargada (la de llegada puede estar aún decodificándose y el
      // vuelo se vería vacío). FittedBox la escala desde su tamaño original:
      // sin él, el recuadro «Imagen no disponible» se desborda al encogerse.
      flightShuttleBuilder: (_, _, _, fromContext, _) {
        final size = (fromContext.findRenderObject() as RenderBox?)?.size;
        final child = (fromContext.widget as Hero).child;
        if (size == null || size.isEmpty) return child;
        return FittedBox(
          child: SizedBox.fromSize(size: size, child: child),
        );
      },
      child: child,
    );
  }
}
