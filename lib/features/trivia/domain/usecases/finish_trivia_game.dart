import '../entities/trivia_game.dart';
import '../repositories/trivia_repository.dart';
import '../trivia_rules.dart';

/// Balance de la partida: si fue record y que logros se ganaron.
class TriviaOutcome {
  const TriviaOutcome({required this.isRecord, required this.newAchievements});

  final bool isRecord;
  final Set<String> newAchievements;
}

/// Caso de uso cierre: guarda la partida, revisa si fue record y entrega
/// los logros que se ganaron con ella.
class FinishTriviaGame {
  const FinishTriviaGame(this._repository);

  final TriviaRepository _repository;

  Future<TriviaOutcome> call(TriviaGameResult game) async {
    // El record se mide contra lo que habia antes de guardar esta partida.
    final before = await _repository.loadSummary();
    await _repository.saveGame(game);
    final after = await _repository.loadSummary();

    final newAchievements = await _repository.unlockAchievements(
      TriviaRules.earnedAchievements(after),
    );
    return TriviaOutcome(
      isRecord: game.score > 0 && game.score > before.bestScore,
      newAchievements: newAchievements,
    );
  }
}
