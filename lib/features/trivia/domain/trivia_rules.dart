import 'dart:math';

import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';

import 'entities/trivia_game.dart';
import 'entities/trivia_stats.dart';

/// Reglamento de la trivia: todos los numeros del juego en un solo lugar,
/// y las funciones puras que los aplican. No sabe de pantallas ni de base
/// de datos, asi que se puede probar sin la app.
abstract final class TriviaRules {
  /// Preguntas por partida.
  static const questionsPerGame = 10;

  /// Opciones por pregunta: la correcta y tres distractores.
  static const optionsPerQuestion = 4;

  /// Tiempo limite de cada pregunta, en segundos.
  static const secondsPerQuestion = 15;

  /// Puntos fijos por acierto.
  static const pointsPerCorrect = 100;

  /// Bono por rapidez: puntos por cada segundo que sobra al acertar.
  static const pointsPerSecondLeft = 5;

  /// Minimo de Pokemon con imagen guardada para poder jugar. Con menos, las
  /// preguntas y los distractores se repetirian demasiado.
  static const minPlayablePokemon = 20;

  /// Puntaje maximo posible: 10 aciertos con los 15 s completos = 1750.
  static const maxScore =
      questionsPerGame *
      (pointsPerCorrect + pointsPerSecondLeft * secondsPerQuestion);

  /// Umbrales de los logros.
  static const tenGamesThreshold = 10;
  static const fiftyCorrectThreshold = 50;
  static const highScoreThreshold = 1200;

  /// Logros que existen, en el orden en que se muestran.
  static const achievementIds = [
    'first_game',
    'ten_games',
    'fifty_correct',
    'high_score',
    'perfect_game',
  ];

  /// Puntos de una respuesta: 0 si fallo; si acerto, 100 mas 5 por cada
  /// segundo que sobro. Un acierto vale entre 100 y 175.
  static int pointsFor({required bool correct, required int secondsLeft}) {
    if (!correct) return 0;
    final left = secondsLeft.clamp(0, secondsPerQuestion);
    return pointsPerCorrect + pointsPerSecondLeft * left;
  }

  /// Puerta de la trivia: si hay suficientes Pokemon para jugar.
  static bool canPlay(int playablePokemon) =>
      playablePokemon >= minPlayablePokemon;

  /// Armado de la partida: elige 10 Pokemon distintos al azar y, para cada
  /// uno, 3 distractores de entre los demas. [random] se puede fijar en las
  /// pruebas para que salga siempre lo mismo.
  static List<TriviaQuestion> buildQuestions(
    List<Pokemon> candidates, {
    Random? random,
  }) {
    if (!canPlay(candidates.length)) {
      throw ArgumentError.value(
        candidates.length,
        'candidates',
        'Hacen falta al menos $minPlayablePokemon Pokemon',
      );
    }
    final rng = random ?? Random();
    final pool = [...candidates]..shuffle(rng);

    return [
      for (final answer in pool.take(questionsPerGame))
        TriviaQuestion(answer: answer, options: _optionsFor(answer, pool, rng)),
    ];
  }

  /// Opciones de una pregunta: la correcta mas 3 distintas, mezcladas para
  /// que la correcta no quede siempre en el mismo boton.
  static List<Pokemon> _optionsFor(
    Pokemon answer,
    List<Pokemon> pool,
    Random rng,
  ) {
    final others = pool.where((p) => p.id != answer.id).toList()..shuffle(rng);
    return [answer, ...others.take(optionsPerQuestion - 1)]..shuffle(rng);
  }

  /// Logros que corresponden a estos totales. Se calcula con los totales
  /// despues de guardar la partida; el repositorio solo guarda los nuevos.
  static Set<String> earnedAchievements(TriviaSummary summary) => {
    if (summary.games >= 1) 'first_game',
    if (summary.games >= tenGamesThreshold) 'ten_games',
    if (summary.correctAnswers >= fiftyCorrectThreshold) 'fifty_correct',
    if (summary.bestScore >= highScoreThreshold) 'high_score',
    if (summary.perfectGames >= 1) 'perfect_game',
  };
}
