import '../entities/trivia_game.dart';
import '../repositories/trivia_repository.dart';
import '../trivia_rules.dart';

/// Caso de uso arranque: arma las 10 preguntas de una partida nueva.
class StartTriviaGame {
  const StartTriviaGame(this._repository);

  final TriviaRepository _repository;

  /// Devuelve null si no hay suficientes Pokemon con imagen para jugar.
  Future<List<TriviaQuestion>?> call() async {
    final pokemon = await _repository.loadPlayablePokemon();
    if (!TriviaRules.canPlay(pokemon.length)) return null;
    return TriviaRules.buildQuestions(pokemon);
  }
}
