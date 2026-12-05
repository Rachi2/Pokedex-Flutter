import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';

import '../entities/trivia_game.dart';
import '../entities/trivia_stats.dart';

/// Contrato de la trivia: lo que la partida necesita de los datos, sin
/// saber que hay Drift ni una cache de imagenes por debajo.
abstract class TriviaRepository {
  /// Emite cuantos Pokemon sirven para preguntar, en vivo.
  Stream<int> watchPlayableCount();

  /// Pokemon que sirven para preguntar: forma normal y con la imagen
  /// guardada en el telefono (o descargada, si hay conexion).
  Future<List<Pokemon>> loadPlayablePokemon();

  /// Guarda la partida y sus respuestas, todo junto o nada.
  Future<void> saveGame(TriviaGameResult game);

  /// Lee los totales de todas las partidas guardadas.
  Future<TriviaSummary> loadSummary();

  /// Emite las mejores partidas, de mayor a menor puntaje.
  Stream<List<TriviaRecord>> watchRanking();

  /// Emite los logros ganados, del id a la fecha en que se gano.
  Stream<Map<String, DateTime>> watchAchievements();

  /// Guarda los logros de [ids] que faltan y devuelve solo los nuevos.
  Future<Set<String>> unlockAchievements(Set<String> ids);
}
