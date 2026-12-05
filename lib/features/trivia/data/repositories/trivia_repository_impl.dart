import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/data/datasources/pokemon_local_datasource.dart';
import 'package:pokedex/features/pokemon/data/mappers/pokemon_mapper.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';

import '../../domain/entities/trivia_game.dart';
import '../../domain/entities/trivia_stats.dart';
import '../../domain/repositories/trivia_repository.dart';
import '../../domain/trivia_rules.dart';
import '../datasources/trivia_image_source.dart';
import '../datasources/trivia_local_datasource.dart';

/// Intermediario de la trivia: cumple el contrato con el datasource local y
/// la cache de imagenes, y convierte las filas en entidades.
class TriviaRepositoryImpl implements TriviaRepository {
  TriviaRepositoryImpl({required this._local, required this._images});

  final TriviaLocalDataSource _local;
  final TriviaImageSource _images;

  /// Tamano del mazo: cuantos Pokemon con imagen se juntan para armar una
  /// partida. Con 40 sobran opciones y no hace falta revisar los 1025.
  static const _deckSize = TriviaRules.minPlayablePokemon * 2;

  @override
  Stream<int> watchPlayableCount() => _local.watchCandidateCount();

  @override
  Future<List<Pokemon>> loadPlayablePokemon() async {
    final rows = await _local.shuffledCandidates();
    final deck = <Pokemon>[];
    final missing = <PokemonRow>[];

    // Primero los que ya tienen la imagen en el telefono: sirven sin red.
    for (final row in rows) {
      if (deck.length >= _deckSize) break;
      if (await _images.isSaved(row.artworkUrl!)) {
        deck.add(_toEntity(row));
      } else {
        missing.add(row);
      }
    }

    // Si faltan, se intenta descargar; el primer fallo indica que no hay
    // red, y ahi se para para no esperar uno por uno.
    for (final row in missing) {
      if (deck.length >= TriviaRules.minPlayablePokemon) break;
      if (!await _images.download(row.artworkUrl!)) break;
      deck.add(_toEntity(row));
    }
    return deck;
  }

  @override
  Future<void> saveGame(TriviaGameResult game) {
    return _local.saveResult(
      TriviaResultsTableCompanion.insert(
        score: game.score,
        correctAnswers: game.correctAnswers,
        totalQuestions: game.totalQuestions,
      ),
      [
        for (final answer in game.answers)
          (pokemonId: answer.pokemonId, correct: answer.correct),
      ],
    );
  }

  @override
  Future<TriviaSummary> loadSummary() async {
    final totals = await _local.totals();
    return TriviaSummary(
      games: totals.games,
      correctAnswers: totals.corrects,
      bestScore: totals.bestScore,
      perfectGames: totals.perfect,
    );
  }

  @override
  Stream<List<TriviaRecord>> watchRanking() {
    return _local.watchRanking().map(
      (rows) => [
        for (final row in rows)
          TriviaRecord(
            score: row.score,
            correctAnswers: row.correctAnswers,
            totalQuestions: row.totalQuestions,
            playedAt: row.playedAt,
          ),
      ],
    );
  }

  @override
  Stream<Map<String, DateTime>> watchAchievements() {
    return _local.watchAchievements().map(
      (rows) => {for (final row in rows) row.id: row.unlockedAt},
    );
  }

  @override
  Future<Set<String>> unlockAchievements(Set<String> ids) => _local.unlock(ids);

  /// Fila a entidad: la trivia solo usa nombre e imagen, asi que va sin
  /// tipos.
  Pokemon _toEntity(PokemonRow row) =>
      PokemonMapper.toEntity(PokemonWithTypes(pokemon: row, types: const []));
}
