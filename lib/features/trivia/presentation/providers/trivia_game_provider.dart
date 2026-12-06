import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_game.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_stats.dart';
import 'package:pokedex/features/trivia/domain/trivia_rules.dart';
import 'package:pokedex/features/trivia/trivia_providers.dart';

import 'trivia_game_state.dart';

/// Cuantos Pokemon sirven para jugar, en vivo (portada y aviso).
final triviaPlayableCountProvider = StreamProvider<int>((ref) {
  return ref.watch(triviaRepositoryProvider).watchPlayableCount();
});

/// Totales del jugador para la portada. Se vuelve a leer al terminar cada
/// partida.
final triviaSummaryProvider = FutureProvider<TriviaSummary>((ref) {
  return ref.watch(triviaRepositoryProvider).loadSummary();
});

/// Mejores partidas, en vivo.
final triviaRankingProvider = StreamProvider<List<TriviaRecord>>((ref) {
  return ref.watch(triviaRepositoryProvider).watchRanking();
});

/// Logros ganados con su fecha, en vivo.
final triviaAchievementsProvider = StreamProvider<Map<String, DateTime>>((ref) {
  return ref.watch(triviaRepositoryProvider).watchAchievements();
});

/// Arbitro de la partida: la pregunta actual, el cronometro, los puntos y
/// el final.
final triviaGameProvider =
    NotifierProvider<TriviaGameNotifier, TriviaGameState>(
      TriviaGameNotifier.new,
    );

/// Lleva la partida: empezar, responder, pasar a la siguiente y terminar.
class TriviaGameNotifier extends Notifier<TriviaGameState> {
  Timer? _clock;

  /// false mientras la pestaña de la trivia no se ve.
  bool _visible = true;

  @override
  TriviaGameState build() {
    ref.onDispose(_stopClock);
    return const TriviaIdle();
  }

  /// Arranque: arma las preguntas y empieza la primera.
  Future<void> start() async {
    if (state is TriviaPreparing) return;
    _stopClock();
    state = const TriviaPreparing();

    final questions = await ref.read(startTriviaGameProvider)();
    if (!ref.mounted) return;
    if (questions == null) {
      final available = await ref
          .read(triviaRepositoryProvider)
          .loadPlayablePokemon();
      if (!ref.mounted) return;
      state = TriviaNotEnough(
        available: available.length,
        needed: TriviaRules.minPlayablePokemon,
      );
      return;
    }

    state = TriviaPlaying(
      questions: questions,
      index: 0,
      score: 0,
      secondsLeft: TriviaRules.secondsPerQuestion,
      answers: const [],
    );
    _startClock();
  }

  /// Respuesta del jugador. Solo cuenta la primera de cada pregunta.
  void answer(Pokemon choice) => _resolve(choice);

  /// Siguiente pregunta, o el final si era la ultima.
  Future<void> next() async {
    final playing = state;
    if (playing is! TriviaPlaying || !playing.answered) return;

    if (playing.isLast) return _finish(playing);

    state = playing.copyWith(
      index: playing.index + 1,
      secondsLeft: TriviaRules.secondsPerQuestion,
      selectedId: () => null,
      earnedPoints: 0,
    );
    _startClock();
  }

  /// Freno del reloj: la pestaña dejó de verse; el cronómetro se queda
  /// quieto.
  void pause() {
    _visible = false;
    _stopClock();
  }

  /// Reloj reanudado: si hay una pregunta sin responder, sigue desde donde
  /// quedó.
  void resume() {
    _visible = true;
    final playing = state;
    if (playing is TriviaPlaying && !playing.answered && _clock == null) {
      _startClock();
    }
  }

  /// Volver a la portada (abandona la partida sin guardarla).
  void backToHome() {
    _stopClock();
    state = const TriviaIdle();
  }

  /// Cronometro: baja un segundo cada segundo; en 0 cuenta como fallo.
  void _startClock() {
    _stopClock();
    if (!_visible) return;
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      final playing = state;
      if (playing is! TriviaPlaying || playing.answered) return _stopClock();

      final left = playing.secondsLeft - 1;
      if (left <= 0) {
        state = playing.copyWith(secondsLeft: 0);
        _resolve(null);
      } else {
        state = playing.copyWith(secondsLeft: left);
      }
    });
  }

  void _stopClock() {
    _clock?.cancel();
    _clock = null;
  }

  /// Cierre de la pregunta: con [choice] null es que se acabo el tiempo.
  void _resolve(Pokemon? choice) {
    final playing = state;
    if (playing is! TriviaPlaying || playing.answered) return;
    _stopClock();

    final correct = choice?.id == playing.pokemon.id;
    final points = TriviaRules.pointsFor(
      correct: correct,
      secondsLeft: playing.secondsLeft,
    );
    state = playing.copyWith(
      score: playing.score + points,
      answers: [
        ...playing.answers,
        TriviaAnswer(pokemonId: playing.pokemon.id, correct: correct),
      ],
      selectedId: () => choice?.id,
      earnedPoints: points,
    );
  }

  /// Final: guarda la partida, refresca los totales y muestra el marcador.
  Future<void> _finish(TriviaPlaying playing) async {
    final game = TriviaGameResult(
      score: playing.score,
      answers: playing.answers,
    );
    final outcome = await ref.read(finishTriviaGameProvider)(game);
    if (!ref.mounted) return;

    ref.invalidate(triviaSummaryProvider);
    state = TriviaFinished(
      score: game.score,
      correct: game.correctAnswers,
      total: game.totalQuestions,
      isRecord: outcome.isRecord,
      newAchievements: [
        for (final id in TriviaRules.achievementIds)
          if (outcome.newAchievements.contains(id)) id,
      ],
    );
  }
}
