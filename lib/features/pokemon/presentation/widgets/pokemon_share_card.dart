import 'package:flutter/material.dart';
import 'package:pokedex/app/theme.dart';
import 'package:pokedex/core/l10n/l10n_context.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';

import 'detail/detail_labels.dart';
import 'pokemon_image.dart';
import 'pokemon_list_tile.dart';
import 'type_chip.dart';

/// Pokémon Card: la tarjeta que se comparte como imagen. Marco del color del
/// tipo principal, la imagen, las seis estadísticas y tres datos.
///
/// Tiene tamaño fijo ([width] x [height]) y siempre se dibuja con el tema
/// claro y sin escalar el texto: es una imagen para mandar, tiene que verse
/// igual en cualquier teléfono. Para el lector de pantalla se resume en una
/// sola frase.
class PokemonShareCard extends StatelessWidget {
  const PokemonShareCard({super.key, required this.detail});

  final PokemonDetail detail;

  /// Medidas lógicas de la tarjeta (proporción 5:7, como un naipe). Al
  /// capturarla con pixelRatio 3 queda de 1080 x 1512 px.
  static const double width = 360;
  static const double height = 504;

  @override
  Widget build(BuildContext context) {
    final pokemon = detail.pokemon;
    final types = [...pokemon.types]..sort((a, b) => a.slot - b.slot);
    final primary = TypeStyle.of(types.isEmpty ? 'normal' : types.first.name);
    final secondary = types.length > 1 ? TypeStyle.of(types[1].name) : primary;

    // Pares del tema claro: el tono fuerte para el marco y los acentos, el
    // suave para el fondo.
    final frame = primary.foregroundFor(Brightness.light);
    final paper = primary.backgroundFor(Brightness.light);
    final paperEnd = secondary.backgroundFor(Brightness.light);

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: _summaryOf(context),
      child: MediaQuery.withNoTextScaling(
        child: Theme(
          data: AppTheme.light,
          child: Builder(
            builder: (context) {
              final textTheme = Theme.of(context).textTheme;

              return Container(
                width: width,
                height: height,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: frame,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        paper,
                        Color.lerp(paperEnd, Colors.white, 0.35)!,
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Header(detail: detail, ink: frame, textTheme: textTheme),
                      const SizedBox(height: 8),
                      Row(
                        spacing: 6,
                        children: [
                          // Borde fino: el chip del tipo principal tiene el
                          // mismo color que el fondo y sin él se perdería.
                          for (final t in types)
                            DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: frame.withValues(alpha: 0.3),
                                ),
                              ),
                              child: TypeChip(type: t),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Expanded(child: _ArtWindow(detail: detail)),
                      const SizedBox(height: 12),
                      _StatBars(detail: detail, ink: frame),
                      const SizedBox(height: 10),
                      Divider(height: 1, color: frame.withValues(alpha: 0.2)),
                      const SizedBox(height: 8),
                      _Facts(detail: detail, ink: frame),
                      const SizedBox(height: 8),
                      Text(
                        context.texts.cardFooter,
                        textAlign: TextAlign.center,
                        style: textTheme.labelSmall?.copyWith(
                          color: frame.withValues(alpha: 0.6),
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Lo que lee el lector de pantalla en vez de recorrer cada texto.
  String _summaryOf(BuildContext context) {
    final pokemon = detail.pokemon;
    final types = pokemon.types.map(
      (t) => TypeStyle.of(t.name).labelOf(context),
    );
    return context.texts.cardSemantics(
      pokemon.displayName,
      pokemon.nationalDexNumber,
      types.join(context.texts.andSeparator),
      detail.totalBaseStats,
    );
  }
}

/// Encabezado: nombre a la izquierda y número a la derecha.
class _Header extends StatelessWidget {
  const _Header({
    required this.detail,
    required this.ink,
    required this.textTheme,
  });

  final PokemonDetail detail;
  final Color ink;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final pokemon = detail.pokemon;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text(
            pokemon.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.headlineSmall?.copyWith(
              color: ink,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          pokemon.dexLabel,
          style: textTheme.titleMedium?.copyWith(
            color: ink.withValues(alpha: 0.7),
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// Ventana de la imagen: un recuadro blanco translúcido con un halo al
/// centro, para que el artwork resalte sobre cualquier color de tipo.
class _ArtWindow extends StatelessWidget {
  const _ArtWindow({required this.detail});

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context) {
    final pokemon = detail.pokemon;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.95),
            Colors.white.withValues(alpha: 0.35),
          ],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = constraints.biggest.shortestSide - 16;
          return Center(
            child: PokemonImage(
              url: pokemon.imageUrl,
              size: side,
              semanticLabel: context.texts.imageOf(pokemon.displayName),
            ),
          );
        },
      ),
    );
  }
}

/// Barras de las seis estadísticas, con el total al final.
class _StatBars extends StatelessWidget {
  const _StatBars({required this.detail, required this.ink});

  final PokemonDetail detail;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final label = textTheme.labelSmall?.copyWith(
      color: ink.withValues(alpha: 0.75),
      fontWeight: FontWeight.w600,
    );
    final value = textTheme.labelMedium?.copyWith(
      color: ink,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final stats = [...detail.stats]..sort((a, b) => a.id - b.id);

    return Column(
      spacing: 3,
      children: [
        for (final stat in stats)
          SizedBox(
            height: 15,
            child: Row(
              children: [
                SizedBox(
                  width: 66,
                  child: Text(
                    DetailLabels.of(context).statShort(stat.name),
                    style: label,
                  ),
                ),
                SizedBox(
                  width: 30,
                  child: Text(
                    '${stat.baseStat}',
                    textAlign: TextAlign.right,
                    style: value,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Bar(ratio: stat.ratio, color: ink),
                ),
              ],
            ),
          ),
        SizedBox(
          height: 17,
          child: Row(
            children: [
              SizedBox(
                width: 66,
                child: Text(context.texts.cardTotal, style: label),
              ),
              SizedBox(
                width: 30,
                child: Text(
                  '${detail.totalBaseStats}',
                  textAlign: TextAlign.right,
                  style: value,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Barra de una estadística: el riel claro y lo lleno del color del tipo.
class _Bar extends StatelessWidget {
  const _Bar({required this.ratio, required this.color});

  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 7,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: color.withValues(alpha: 0.15)),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: ratio.clamp(0.0, 1.0),
              child: ColoredBox(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tres datos al pie: altura, peso y habilidad principal.
class _Facts extends StatelessWidget {
  const _Facts({required this.detail, required this.ink});

  final PokemonDetail detail;
  final Color ink;

  /// 1.7 -> "1,7" (o "1.7" en ingles); sin dato, una raya.
  static String _decimal(BuildContext context, double? value, String unit) =>
      value == null ? '—' : '${context.decimal(value)} $unit';

  /// La primera habilidad que no es oculta (si todas lo son, la primera).
  String _mainAbilityOf(BuildContext context) {
    if (detail.abilities.isEmpty) return '—';
    final sorted = [...detail.abilities]
      ..sort((a, b) {
        if (a.isHidden != b.isHidden) return a.isHidden ? 1 : -1;
        return a.slot - b.slot;
      });
    return DetailLabels.of(context).ability(sorted.first);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _Fact(
            label: context.texts.infoHeight,
            value: _decimal(context, detail.heightMeters, 'm'),
            ink: ink,
          ),
        ),
        Expanded(
          child: _Fact(
            label: context.texts.infoWeight,
            value: _decimal(context, detail.weightKilograms, 'kg'),
            ink: ink,
          ),
        ),
        Expanded(
          flex: 2,
          child: _Fact(
            label: context.texts.cardAbility,
            value: _mainAbilityOf(context),
            ink: ink,
          ),
        ),
      ],
    );
  }
}

/// Un dato del pie: etiqueta pequeña arriba y valor debajo.
class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value, required this.ink});

  final String label;
  final String value;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: ink.withValues(alpha: 0.65),
          ),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.labelLarge?.copyWith(
            color: ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
