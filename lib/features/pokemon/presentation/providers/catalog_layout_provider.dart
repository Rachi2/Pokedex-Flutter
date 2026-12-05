import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_layout.dart';
import 'package:pokedex/features/pokemon/pokemon_providers.dart';

/// Vista en vivo: lista o cuadricula, leida de preferences. Al guardar otra
/// con [rememberCatalogLayoutProvider], el stream de Drift la emite sola.
final catalogLayoutProvider = StreamProvider<CatalogLayout>((ref) {
  return ref.watch(rememberCatalogLayoutProvider).watch();
});
