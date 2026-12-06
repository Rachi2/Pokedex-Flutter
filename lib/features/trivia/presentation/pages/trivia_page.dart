import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/core/widgets/fade_on_change.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_stats.dart';
import 'package:pokedex/features/trivia/domain/trivia_rules.dart';

import '../providers/trivia_game_provider.dart';
import '../providers/trivia_game_state.dart';
import '../trivia_texts.dart';
import '../widgets/trivia_home_view.dart';
import '../widgets/trivia_question_view.dart';
import '../widgets/trivia_result_views.dart';

/// Arena de la trivia: la pestaña que muestra la portada, la pregunta, el
/// marcador o el aviso de pocos Pokémon, según el estado de la partida.
///
/// La partida la lleva [triviaGameProvider]; esta pantalla solo dibuja y le
/// pasa los toques. Los textos salen en el idioma de la app.
class TriviaPage extends ConsumerWidget {
  const TriviaPage({super.key, required this.onOpenCatalog});

  /// Lleva a la pestaña del catálogo (desde el aviso de pocos Pokémon, para
  /// ir guardando más).
  final VoidCallback onOpenCatalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(triviaGameProvider);
    final game = ref.read(triviaGameProvider.notifier);
    final texts = TriviaTexts.forLanguage(
      Localizations.localeOf(context).languageCode,
    );

    final body = switch (state) {
      TriviaIdle() || TriviaPreparing() => _Home(
        texts: texts,
        isPreparing: state is TriviaPreparing,
        onPlay: game.start,
        onOpenCatalog: onOpenCatalog,
      ),
      TriviaNotEnough(:final available, :final needed) => TriviaNotEnoughView(
        texts: texts,
        available: available,
        needed: needed,
        onOpenCatalog: () {
          game.backToHome();
          onOpenCatalog();
        },
      ),
      TriviaPlaying() => TriviaQuestionView(
        // Una clave por pregunta: cada una arranca limpia (animaciones de
        // la silueta y de las opciones).
        key: ValueKey(state.index),
        texts: texts,
        pokemon: state.pokemon,
        options: state.question.options,
        number: state.number,
        total: state.total,
        score: state.score,
        secondsLeft: state.secondsLeft,
        secondsTotal: TriviaRules.secondsPerQuestion,
        answered: state.answered,
        selectedId: state.selectedId,
        earnedPoints: state.earnedPoints,
        onAnswer: game.answer,
        onNext: game.next,
      ),
      TriviaFinished() => TriviaResultView(
        texts: texts,
        score: state.score,
        correct: state.correct,
        total: state.total,
        isRecord: state.isRecord,
        newAchievementIds: state.newAchievements,
        onPlayAgain: game.start,
        onHome: game.backToHome,
      ),
    };

    return PopScope(
      // Atrás, en medio de una partida o en el marcador, vuelve a la
      // portada en vez de cerrar la app.
      canPop: state is TriviaIdle || state is TriviaPreparing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) game.backToHome();
      },
      child: FadeOnChange(value: state.runtimeType, child: body),
    );
  }
}

/// Portada conectada: los totales del jugador y los botones de ranking y
/// logros, que abren su propia pantalla.
///
/// Portada con aviso: si todavía no hay suficientes Pokémon guardados para
/// jugar (instalación nueva sin internet, por ejemplo), en vez de la portada
/// se ve de entrada el aviso con el botón al catálogo. Se escucha en vivo,
/// así que la portada aparece sola al llegar al mínimo.
class _Home extends ConsumerWidget {
  const _Home({
    required this.texts,
    required this.isPreparing,
    required this.onPlay,
    required this.onOpenCatalog,
  });

  final TriviaTexts texts;
  final bool isPreparing;
  final VoidCallback onPlay;
  final VoidCallback onOpenCatalog;

  void _open(BuildContext context, String title, Widget body) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: SafeArea(child: body),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Mientras se leen por primera vez, ceros en vez de un cargando.
    final summary =
        ref.watch(triviaSummaryProvider).value ?? TriviaSummary.empty;
    // Mientras se cuenta, la portada normal: el aviso solo sale con el
    // conteo ya leído.
    final playable = ref.watch(triviaPlayableCountProvider).value;
    final canPlay = playable == null || TriviaRules.canPlay(playable);

    return FadeOnChange(
      value: canPlay,
      child: canPlay
          ? _homeView(context, summary)
          : TriviaNotEnoughView(
              texts: texts,
              available: playable,
              needed: TriviaRules.minPlayablePokemon,
              onOpenCatalog: onOpenCatalog,
            ),
    );
  }

  Widget _homeView(BuildContext context, TriviaSummary summary) {
    return TriviaHomeView(
      texts: texts,
      questions: TriviaRules.questionsPerGame,
      options: TriviaRules.optionsPerQuestion,
      seconds: TriviaRules.secondsPerQuestion,
      bestScore: summary.bestScore,
      games: summary.games,
      correct: summary.correctAnswers,
      isPreparing: isPreparing,
      onPlay: onPlay,
      onRanking: () =>
          _open(context, texts.ranking, _RankingBody(texts: texts)),
      onAchievements: () =>
          _open(context, texts.achievements, _AchievementsBody(texts: texts)),
    );
  }
}

/// Podio conectado: las mejores partidas guardadas, en vivo.
class _RankingBody extends ConsumerWidget {
  const _RankingBody({required this.texts});

  final TriviaTexts texts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(triviaRankingProvider).value ?? const [];

    return TriviaRankingView(
      texts: texts,
      items: [
        for (final record in records)
          TriviaRankingItem(
            score: record.score,
            correct: record.correctAnswers,
            total: record.totalQuestions,
            playedAt: record.playedAt,
          ),
      ],
    );
  }
}

/// Vitrina de trofeos conectada: todos los logros, con la fecha de los que
/// ya se ganaron.
class _AchievementsBody extends ConsumerWidget {
  const _AchievementsBody({required this.texts});

  final TriviaTexts texts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unlocked = ref.watch(triviaAchievementsProvider).value ?? const {};

    return TriviaAchievementsView(
      texts: texts,
      ids: TriviaRules.achievementIds,
      unlocked: unlocked,
    );
  }
}
