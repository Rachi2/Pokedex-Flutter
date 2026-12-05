import 'package:flutter/widgets.dart';
import 'package:pokedex/core/l10n/l10n_context.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/l10n/app_localizations.dart';

/// Rotulacion del detalle: traduce los nombres que PokeAPI manda como
/// claves en ingles ("special-attack", "use-item"...) al idioma de la app.
/// Es solo de presentacion; si llega un nombre desconocido se muestra
/// embellecido tal cual.
///
/// Las tablas traen el espanol y el ingles juntos porque son datos (una
/// clave de PokeAPI y sus dos nombres); las frases de la interfaz estan en
/// los archivos .arb.
class DetailLabels {
  DetailLabels.of(BuildContext context)
    : _texts = context.texts,
      _english = context.isEnglish;

  final AppLocalizations _texts;
  final bool _english;

  /// Nombre de PokeAPI en minusculas y con guiones -> "Special Attack".
  static String pretty(String apiName) => apiName
      .split('-')
      .where((part) => part.isNotEmpty)
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join(' ');

  /// El nombre del par en el idioma de la app.
  String? _pick((String, String)? pair) =>
      pair == null ? null : (_english ? pair.$2 : pair.$1);

  String stat(String apiName) => _pick(_stats[apiName]) ?? pretty(apiName);

  /// Version corta para la columna de la barra.
  String statShort(String apiName) =>
      _pick(_statsShort[apiName]) ?? stat(apiName);

  String eggGroup(String apiName) =>
      _pick(_eggGroups[apiName]) ?? pretty(apiName);

  String damageClass(String? apiName) =>
      _pick(_damageClasses[apiName]) ??
      (apiName == null ? '' : pretty(apiName));

  /// Objeto: en espanol, de la tabla; en ingles, el nombre de PokeAPI ya
  /// sirve embellecido salvo un par de excepciones.
  String item(String apiName) => _english
      ? (_itemsEn[apiName] ?? pretty(apiName))
      : (_items[apiName] ?? pretty(apiName));

  String method(MoveLearnMethod method) => switch (method) {
    MoveLearnMethod.levelUp => _texts.methodLevel,
    MoveLearnMethod.machine => _texts.methodMachine,
    MoveLearnMethod.tutor => _texts.methodTutor,
    MoveLearnMethod.egg => _texts.methodEgg,
    MoveLearnMethod.other => _texts.methodOther,
  };

  /// Generacion en numeros romanos, como en los juegos (I a IX).
  static String generation(int id) {
    const roman = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX'];
    return id >= 1 && id <= roman.length ? roman[id - 1] : '$id';
  }

  /// Nombre de una habilidad en el idioma de la app. En ingles, si falta,
  /// sirve el de PokeAPI embellecido (ya esta en ingles); en espanol se
  /// prueba antes el ingles.
  String ability(PokemonAbility ability) => _english
      ? ability.nameEn ?? pretty(ability.name)
      : ability.nameEs ?? ability.nameEn ?? pretty(ability.name);

  /// Nombre de un movimiento con la misma preferencia de idioma.
  String move(PokemonMove move) => _english
      ? move.nameEn ?? pretty(move.name)
      : move.nameEs ?? move.nameEn ?? pretty(move.name);

  /// Efecto en el idioma de la app (o el otro) recortado a 160 caracteres
  /// sin partir palabras.
  String? abilityEffect(PokemonAbility ability) {
    final text = _english
        ? ability.effectEn ?? ability.effectEs
        : ability.effectEs ?? ability.effectEn;
    if (text == null || text.length <= 160) return text;
    final cut = text.substring(0, 159);
    final lastSpace = cut.lastIndexOf(' ');
    return '${cut.substring(0, lastSpace > 100 ? lastSpace : 159)}…';
  }

  /// Requisito para evolucionar en una frase corta: "Nivel 16",
  /// "Piedra Agua", "Amistad · de dia"...
  String evolutionMethod(EvolutionMethod method) {
    final parts = <String>[];
    switch (method.trigger) {
      case 'level-up':
        if (method.minLevel != null) {
          parts.add(_texts.evoLevel(method.minLevel!));
        }
      case 'use-item':
        if (method.item != null) parts.add(item(method.item!));
      case 'trade':
        parts.add(_texts.evoTrade);
      default:
        parts.add(_pick(_triggers[method.trigger]) ?? pretty(method.trigger));
    }
    if (method.heldItem != null) {
      parts.add(_texts.evoHolding(item(method.heldItem!)));
    }
    if (method.minHappiness != null) parts.add(_texts.evoFriendship);
    if (method.timeOfDay == 'day') parts.add(_texts.evoDay);
    if (method.timeOfDay == 'night') parts.add(_texts.evoNight);
    if (parts.isEmpty) parts.add(_texts.evoLevelUp);
    return parts.join(' · ');
  }

  /// Nombre corto de una forma, sin la especie delante:
  /// ("charizard", "charizard-mega-x") -> "Mega X". La normal es «Normal».
  String form(PokemonForm form, String speciesName) {
    if (form.isDefault) return _texts.formNormal;
    final name = form.name.startsWith('$speciesName-')
        ? form.name.substring(speciesName.length + 1)
        : form.name;
    return pretty(name.replaceAll('gmax', 'gigamax'));
  }

  // Tablas: clave de PokeAPI -> (espanol, ingles).

  static const _stats = {
    'hp': ('PS', 'HP'),
    'attack': ('Ataque', 'Attack'),
    'defense': ('Defensa', 'Defense'),
    'special-attack': ('Ataque especial', 'Special Attack'),
    'special-defense': ('Defensa especial', 'Special Defense'),
    'speed': ('Velocidad', 'Speed'),
  };

  static const _statsShort = {
    'special-attack': ('At. esp.', 'Sp. Atk'),
    'special-defense': ('Def. esp.', 'Sp. Def'),
  };

  static const _eggGroups = {
    'monster': ('Monstruo', 'Monster'),
    'water1': ('Agua 1', 'Water 1'),
    'water2': ('Agua 2', 'Water 2'),
    'water3': ('Agua 3', 'Water 3'),
    'bug': ('Bicho', 'Bug'),
    'flying': ('Volador', 'Flying'),
    'ground': ('Campo', 'Field'),
    'fairy': ('Hada', 'Fairy'),
    'plant': ('Planta', 'Grass'),
    'humanshape': ('Humanoide', 'Human-Like'),
    'mineral': ('Mineral', 'Mineral'),
    'indeterminate': ('Amorfo', 'Amorphous'),
    'ditto': ('Ditto', 'Ditto'),
    'dragon': ('Dragón', 'Dragon'),
    'no-eggs': ('Desconocido', 'Undiscovered'),
  };

  static const _damageClasses = {
    'physical': ('Físico', 'Physical'),
    'special': ('Especial', 'Special'),
    'status': ('Estado', 'Status'),
  };

  static const _triggers = {
    'shed': ('Muda', 'Shed'),
    'spin': ('Girar', 'Spin'),
    'tower-of-darkness': ('Torre de la Oscuridad', 'Tower of Darkness'),
    'tower-of-waters': ('Torre del Agua', 'Tower of Waters'),
    'three-critical-hits': ('Tres golpes críticos', 'Three critical hits'),
    'take-damage': ('Recibir daño', 'Take damage'),
    'agile-style-move': ('Estilo rápido', 'Agile style'),
    'strong-style-move': ('Estilo fuerte', 'Strong style'),
    'recoil-damage': ('Daño de retroceso', 'Recoil damage'),
    'other': ('Condición especial', 'Special condition'),
  };

  /// Objetos en ingles que no salen bien embellecidos.
  static const _itemsEn = {'kings-rock': "King's Rock", 'up-grade': 'Up-Grade'};

  static const _items = {
    'water-stone': 'Piedra Agua',
    'thunder-stone': 'Piedra Trueno',
    'fire-stone': 'Piedra Fuego',
    'leaf-stone': 'Piedra Hoja',
    'ice-stone': 'Piedra Hielo',
    'moon-stone': 'Piedra Lunar',
    'sun-stone': 'Piedra Solar',
    'shiny-stone': 'Piedra Día',
    'dusk-stone': 'Piedra Noche',
    'dawn-stone': 'Piedra Alba',
    'kings-rock': 'Roca del Rey',
    'metal-coat': 'Revestimiento Metálico',
    'dragon-scale': 'Escama Dragón',
    'up-grade': 'Mejora',
    'dubious-disc': 'Disco Extraño',
    'protector': 'Protector',
    'electirizer': 'Electrizador',
    'magmarizer': 'Magmatizador',
    'reaper-cloth': 'Tela Terrible',
    'razor-claw': 'Garra Afilada',
    'razor-fang': 'Colmillo Agudo',
    'oval-stone': 'Piedra Oval',
  };
}

/// Espejo shiny: el mismo Pokemon con las imagenes shiny. PokeAPI las guarda
/// en una carpeta "shiny" junto a las normales, asi que la URL se deriva.
extension PokemonShiny on Pokemon {
  Pokemon get shiny => Pokemon(
    id: id,
    name: name,
    nationalDexNumber: nationalDexNumber,
    artworkUrl: _shinyUrl(artworkUrl),
    spriteUrl: _shinyUrl(spriteUrl),
    types: types,
  );

  static String? _shinyUrl(String? url) {
    if (url == null) return null;
    final slash = url.lastIndexOf('/');
    return '${url.substring(0, slash + 1)}shiny/${url.substring(slash + 1)}';
  }
}
