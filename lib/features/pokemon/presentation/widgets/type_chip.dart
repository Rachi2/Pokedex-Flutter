import 'package:flutter/material.dart';
import 'package:pokedex/core/l10n/l10n_context.dart';

import '../../domain/entities/pokemon_type.dart';

/// Estilo de tipo: colores y nombre en español e inglés. PokeAPI manda la
/// clave en inglés ("grass"); la traducción es solo de presentación.
class TypeStyle {
  const TypeStyle(
    this.labelEs,
    this.labelEn,
    this._lightBackground,
    this._lightForeground,
  );

  final String labelEs;
  final String labelEn;

  /// Nombre del tipo en el idioma de la app.
  String labelOf(BuildContext context) => context.isEnglish ? labelEn : labelEs;

  // Par del tema claro: fondo suave + texto oscuro del mismo tono.
  final Color _lightBackground;
  final Color _lightForeground;

  /// Busca el estilo de un tipo por su nombre de PokeAPI. Si llega un tipo
  /// desconocido se muestra con colores neutros y el nombre tal cual.
  static TypeStyle of(String apiName) =>
      _styles[apiName] ??
      TypeStyle(
        apiName,
        apiName,
        const Color(0xFFECE4E3),
        const Color(0xFF3A3030),
      );

  /// Fondo del chip o del cuadro de la imagen según el tema.
  /// En oscuro se usa el tono del tipo apagado, para no encandilar.
  Color backgroundFor(Brightness brightness) => brightness == Brightness.dark
      ? Color.lerp(_lightForeground, darkSurface, 0.45)!
      : _lightBackground;

  /// Fondo del tema oscuro con el que se apagan los colores.
  static const darkSurface = Color(0xFF1A1111);

  /// Color del texto según el tema. En oscuro se invierte el par: el fondo
  /// claro pasa a ser el texto, así el contraste se mantiene.
  Color foregroundFor(Brightness brightness) =>
      brightness == Brightness.dark ? _lightBackground : _lightForeground;

  /// Tabla de traduccion: nombre de PokeAPI -> etiqueta y colores.
  static const _styles = {
    'normal': TypeStyle(
      'Normal',
      'Normal',
      Color(0xFFEDE7DD),
      Color(0xFF4A4535),
    ),
    'fire': TypeStyle('Fuego', 'Fire', Color(0xFFFFE1CF), Color(0xFF8A3608)),
    'water': TypeStyle('Agua', 'Water', Color(0xFFD7E6FF), Color(0xFF1D4C96)),
    'grass': TypeStyle('Planta', 'Grass', Color(0xFFDDF0D2), Color(0xFF2B5A1B)),
    'electric': TypeStyle(
      'Eléctrico',
      'Electric',
      Color(0xFFFFF1BF),
      Color(0xFF6B5300),
    ),
    'ice': TypeStyle('Hielo', 'Ice', Color(0xFFD6F2F2), Color(0xFF145656)),
    'fighting': TypeStyle(
      'Lucha',
      'Fighting',
      Color(0xFFF7D9D5),
      Color(0xFF7D231B),
    ),
    'poison': TypeStyle(
      'Veneno',
      'Poison',
      Color(0xFFF0DDF3),
      Color(0xFF682A78),
    ),
    'ground': TypeStyle(
      'Tierra',
      'Ground',
      Color(0xFFF3E6CC),
      Color(0xFF6B4A12),
    ),
    'flying': TypeStyle(
      'Volador',
      'Flying',
      Color(0xFFE5E3FA),
      Color(0xFF463C96),
    ),
    'psychic': TypeStyle(
      'Psíquico',
      'Psychic',
      Color(0xFFFDDCE8),
      Color(0xFF8A1F4B),
    ),
    'bug': TypeStyle('Bicho', 'Bug', Color(0xFFE8F0C8), Color(0xFF4B5A10)),
    'rock': TypeStyle('Roca', 'Rock', Color(0xFFEDE5CF), Color(0xFF5E5022)),
    'ghost': TypeStyle(
      'Fantasma',
      'Ghost',
      Color(0xFFE4DDF0),
      Color(0xFF45336B),
    ),
    'dragon': TypeStyle(
      'Dragón',
      'Dragon',
      Color(0xFFDDD9FB),
      Color(0xFF3A23A0),
    ),
    'dark': TypeStyle(
      'Siniestro',
      'Dark',
      Color(0xFFE6DFDA),
      Color(0xFF3E3229),
    ),
    'steel': TypeStyle('Acero', 'Steel', Color(0xFFE1E6EC), Color(0xFF3B4756)),
    'fairy': TypeStyle('Hada', 'Fairy', Color(0xFFFBDDF1), Color(0xFF85246A)),
  };
}

/// Insignia de tipo: color de fondo + nombre escrito, para no depender solo
/// del color.
class TypeChip extends StatelessWidget {
  const TypeChip({super.key, required this.type, this.large = false});

  final PokemonType type;

  /// Versión más grande para la página de detalle.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = TypeStyle.of(type.name);
    final textStyle = large
        ? theme.textTheme.labelLarge
        : theme.textTheme.labelMedium;

    return Container(
      padding: large
          ? const EdgeInsets.symmetric(horizontal: 14, vertical: 5)
          : const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: style.backgroundFor(theme.brightness),
        borderRadius: BorderRadius.circular(large ? 10 : 8),
      ),
      child: Text(
        style.labelOf(context),
        style: textStyle?.copyWith(
          color: style.foregroundFor(theme.brightness),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Tira de tipos: los chips en una sola linea. Si no caben (texto grande),
/// se recortan en vez de saltar a otra linea y desbordar la tarjeta, que
/// tiene alto fijo.
class TypeChipStrip extends StatelessWidget {
  const TypeChipStrip({super.key, required this.types});

  final List<PokemonType> types;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Row(
          spacing: 6,
          children: [for (final t in types) TypeChip(type: t)],
        ),
      ),
    );
  }
}
