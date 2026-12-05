import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';

/// Tarjeta de pregunta: el Pokemon de la silueta y las opciones que se
/// muestran, ya mezcladas (una de ellas es [answer]).
class TriviaQuestion {
  const TriviaQuestion({required this.answer, required this.options});

  final Pokemon answer;
  final List<Pokemon> options;
}

/// Respuesta anotada: por quien se pregunto y si se acerto.
class TriviaAnswer {
  const TriviaAnswer({required this.pokemonId, required this.correct});

  final int pokemonId;
  final bool correct;
}

/// Partida terminada: los puntos y cada respuesta, en orden. Es lo que se
/// guarda en la base al final.
class TriviaGameResult {
  const TriviaGameResult({required this.score, required this.answers});

  final int score;
  final List<TriviaAnswer> answers;

  int get totalQuestions => answers.length;
  int get correctAnswers => answers.where((a) => a.correct).length;
}
