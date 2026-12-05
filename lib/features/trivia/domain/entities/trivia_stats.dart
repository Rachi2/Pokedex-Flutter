/// Resumen del jugador: los totales de todas las partidas guardadas. Con
/// ellos se arma la portada y se deciden los logros.
class TriviaSummary {
  const TriviaSummary({
    required this.games,
    required this.correctAnswers,
    required this.bestScore,
    required this.perfectGames,
  });

  /// Sin partidas: todo en cero.
  static const empty = TriviaSummary(
    games: 0,
    correctAnswers: 0,
    bestScore: 0,
    perfectGames: 0,
  );

  final int games;
  final int correctAnswers;
  final int bestScore;
  final int perfectGames;
}

/// Linea del ranking: una partida guardada.
class TriviaRecord {
  const TriviaRecord({
    required this.score,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.playedAt,
  });

  final int score;
  final int correctAnswers;
  final int totalQuestions;
  final DateTime playedAt;
}
