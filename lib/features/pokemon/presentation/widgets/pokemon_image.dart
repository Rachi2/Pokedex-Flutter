import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:pokedex/core/images/pokemon_image_cache.dart';
import 'package:pokedex/core/l10n/l10n_context.dart';

/// Imagen persistente: la de un Pokémon, guardada en la caché de disco para
/// que se vea también sin conexión.
///
/// - [size] es el lado del cuadrado donde se dibuja; con él se calcula
///   `memCacheWidth` para no decodificar un artwork de 475 px en un espacio
///   de 72.
/// - Si no hay URL, o no está en caché y no hay red, muestra el respaldo
///   "Imagen no disponible".
class PokemonImage extends StatelessWidget {
  const PokemonImage({
    super.key,
    required this.url,
    required this.size,
    required this.semanticLabel,
    this.pixelated = false,
  });

  final String? url;
  final double size;

  /// Lo que lee el lector de pantalla, p. ej. "Imagen de Bulbasaur".
  final String semanticLabel;

  /// Para el sprite: al agrandarlo se conservan los píxeles nítidos en vez de
  /// suavizarlos.
  final bool pixelated;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    if (url == null || url.isEmpty) {
      return _ImageFallback(size: size);
    }

    // Píxeles reales que ocupa la imagen en esta pantalla.
    final cacheWidth = (size * MediaQuery.devicePixelRatioOf(context)).round();

    return Semantics(
      label: semanticLabel,
      image: true,
      child: CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.contain,
        cacheManager: PokemonImageCache.instance,
        // El sprite mide 96 px, menos que su espacio: no hace falta reducirlo.
        memCacheWidth: pixelated ? null : cacheWidth,
        filterQuality: pixelated ? FilterQuality.none : FilterQuality.low,
        fadeInDuration: const Duration(milliseconds: 150),
        placeholder: (_, _) => SizedBox.square(dimension: size),
        errorWidget: (_, _, _) => _ImageFallback(size: size),
      ),
    );
  }
}

/// Respaldo visual: recuadro punteado con ícono. El texto solo aparece si
/// hay espacio; en tamaños pequeños queda en la etiqueta de accesibilidad.
class _ImageFallback extends StatelessWidget {
  const _ImageFallback({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final showText = size >= 96;

    return Semantics(
      label: context.texts.imageUnavailable,
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _DashedBorderPainter(color: scheme.outline),
          // Con texto grande el contenido se achica hasta caber en el
          // cuadro en vez de desbordarse; el lector de pantalla igual dice
          // la etiqueta completa.
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.image_not_supported_outlined,
                    size: size * (showText ? 0.28 : 0.4),
                    color: scheme.onSurfaceVariant,
                  ),
                  if (showText) ...[
                    const SizedBox(height: 6),
                    // Salto de línea fijo: con texto grande se achica
                    // entero en vez de cortar las palabras por la mitad.
                    Text(
                      context.texts.imageUnavailableShort,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Borde punteado del respaldo: trazos de 4 px con huecos de 4 px.
class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(12),
    ).deflate(1);
    final path = Path()..addRRect(rect);

    // Recorre el contorno dibujando trazos de 4 px con huecos de 4 px.
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 8) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
