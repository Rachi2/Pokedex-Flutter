import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/core/di/core_providers.dart';

import 'data/datasources/trivia_image_source.dart';
import 'data/datasources/trivia_local_datasource.dart';
import 'data/repositories/trivia_repository_impl.dart';
import 'domain/repositories/trivia_repository.dart';
import 'domain/usecases/finish_trivia_game.dart';
import 'domain/usecases/start_trivia_game.dart';

// Ensamblaje de la feature trivia: datasources -> repositorio -> casos de
// uso. Todo es local: funciona sin conexion.

/// Cuaderno de partidas en Drift.
final triviaLocalDataSourceProvider = Provider<TriviaLocalDataSource>((ref) {
  return TriviaLocalDataSource(ref.watch(databaseProvider));
});

/// Revisor de siluetas en la cache de imagenes.
final triviaImageSourceProvider = Provider<TriviaImageSource>((ref) {
  return TriviaImageSource();
});

/// Repositorio de la trivia, armado con sus dos piezas.
final triviaRepositoryProvider = Provider<TriviaRepository>((ref) {
  return TriviaRepositoryImpl(
    local: ref.watch(triviaLocalDataSourceProvider),
    images: ref.watch(triviaImageSourceProvider),
  );
});

final startTriviaGameProvider = Provider<StartTriviaGame>((ref) {
  return StartTriviaGame(ref.watch(triviaRepositoryProvider));
});

final finishTriviaGameProvider = Provider<FinishTriviaGame>((ref) {
  return FinishTriviaGame(ref.watch(triviaRepositoryProvider));
});
