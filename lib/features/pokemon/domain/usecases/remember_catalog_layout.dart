import 'package:pokedex/features/pokemon/domain/entities/catalog_layout.dart';

import '../repositories/pokemon_repository.dart';

/// Caso de uso vista recordada: seguir y guardar si el catalogo se ve en
/// lista o en cuadricula entre sesiones.
class RememberCatalogLayout {
  const RememberCatalogLayout(this._repository);

  final PokemonRepository _repository;

  Stream<CatalogLayout> watch() => _repository.watchLayout();

  Future<void> save(CatalogLayout layout) => _repository.saveLayout(layout);
}
