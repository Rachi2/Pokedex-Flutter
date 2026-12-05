import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_game.dart';

/// Momentos de la partida: lo que tiene que mostrar la pestana de trivia.
///
/// Es sellada: la pantalla usa un switch y Dart obliga a cubrir todos.
sealed class TriviaGameState {
  const TriviaGameState();
}

/// Portada: no hay partida en curso.
final class TriviaIdle extends TriviaGameState {
  const TriviaIdle();
}

/// Barajando: se buscan los Pokemon y se arman las preguntas.
final class TriviaPreparing extends TriviaGameState {
  const TriviaPreparing();
}

/// Sin cartas: no hay suficientes Pokemon con imagen para jugar.
final class TriviaNotEnough extends TriviaGameState {
  const TriviaNotEnough({required this.available, required this.needed});

  final int available;
  final int needed;
}

/// Ronda en curso: la pregunta actual con su tiempo y los puntos.
final class TriviaPlaying extends TriviaGameState {
  const TriviaPlaying({
    required this.questions,
    required this.index,
    required this.score,
    required this.secondsLeft,
    required this.answers,
    this.selectedId,
    this.earnedPoints = 0,
  });

  final List<TriviaQuestion> questions;

  /// Pregunta actual, desde 0.
  final int index;
  final int score;
  final int secondsLeft;

  /// Respuestas dadas hasta ahora, en orden.
  final List<TriviaAnswer> answers;

  /// Opcion elegida en la pregunta actual (null si no eligio o se acabo
  /// el tiempo).
  final int? selectedId;

  /// Puntos que dio la pregunta actual.
  final int earnedPoints;

  TriviaQuestion get question => questions[index];
  Pokemon get pokemon => question.answer;
  int get number => index + 1;
  int get total => questions.length;

  /// La pregunta actual ya se respondio (o se le acabo el tiempo).
  bool get answered => answers.length > index;
  bool get isLast => index == questions.length - 1;

  TriviaPlaying copyWith({
    int? index,
    int? score,
    int? secondsLeft,
    List<TriviaAnswer>? answers,
    int? Function()? selectedId,
    int? earnedPoints,
  }) {
    return TriviaPlaying(
      questions: questions,
      index: index ?? this.index,
      score: score ?? this.score,
      secondsLeft: secondsLeft ?? this.secondsLeft,
      answers: answers ?? this.answers,
      selectedId: selectedId != null ? selectedId() : this.selectedId,
      earnedPoints: earnedPoints ?? this.earnedPoints,
    );
  }
}

/// Marcador final: la partida ya se guardo.
final class TriviaFinished extends TriviaGameState {
  const TriviaFinished({
    required this.score,
    required this.correct,
    required this.total,
    required this.isRecord,
    required this.newAchievements,
  });

  final int score;
  final int correct;
  final int total;
  final bool isRecord;
  final List<String> newAchievements;
}
