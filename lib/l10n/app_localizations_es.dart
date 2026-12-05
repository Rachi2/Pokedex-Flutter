// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Pokédex';

  @override
  String get navCatalog => 'Catálogo';

  @override
  String get navFavorites => 'Favoritos';

  @override
  String get navTrivia => 'Trivia';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageSystem => 'Según el sistema';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'Inglés';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeSystem => 'Según el sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get retry => 'Reintentar';

  @override
  String get yes => 'Sí';

  @override
  String get undo => 'Deshacer';

  @override
  String get andSeparator => ' y ';

  @override
  String imageOf(String name) {
    return 'Imagen de $name';
  }

  @override
  String get imageUnavailable => 'Imagen no disponible';

  @override
  String get imageUnavailableShort => 'Imagen\nno disponible';

  @override
  String pokemonSummary(String name, int number) {
    return '$name, número $number';
  }

  @override
  String pokemonSummaryTyped(String name, int number, String types) {
    return '$name, número $number, tipo $types';
  }

  @override
  String get sortNumber => 'Número';

  @override
  String get sortName => 'Nombre';

  @override
  String get sortType => 'Tipo';

  @override
  String get sortBaseStatTotal => 'Total base';

  @override
  String get sortAscending => 'ascendente';

  @override
  String get sortDescending => 'descendente';

  @override
  String sortSemantics(String sort, String direction) {
    return 'Ordenar por $sort, $direction';
  }

  @override
  String get searchHint => 'Buscar por nombre';

  @override
  String get searchClear => 'Borrar búsqueda';

  @override
  String get filtersButton => 'Filtros';

  @override
  String get viewList => 'Ver en lista';

  @override
  String get viewGrid => 'Ver en cuadrícula';

  @override
  String typeFallback(int id) {
    return 'Tipo $id';
  }

  @override
  String get removeTypeFilter => 'Quitar filtro de tipo';

  @override
  String get removeGenerationFilter => 'Quitar filtro de generación';

  @override
  String savedPartial(int saved, int total) {
    return '$saved de $total guardados: la búsqueda y los filtros solo ven los guardados.';
  }

  @override
  String get noResultsTitle => 'Ningún Pokémon coincide';

  @override
  String get noResultsBody => 'Prueba con otro nombre o quita algún filtro.';

  @override
  String get clearFilters => 'Quitar filtros';

  @override
  String get filterType => 'Tipo';

  @override
  String get filterGeneration => 'Generación';

  @override
  String get filterClear => 'Limpiar';

  @override
  String get filterApply => 'Aplicar';

  @override
  String get catalogLoading => 'Cargando catálogo';

  @override
  String get catalogDownloadingFirst => 'Descargando la primera página…';

  @override
  String get emptyTitle => 'Aún no hay Pokémon guardados';

  @override
  String get emptyBody =>
      'Conéctate a Internet para descargar el catálogo. Después podrás verlo sin conexión.';

  @override
  String get emptyOffline =>
      'Sin conexión. Conéctate a Internet para descargar el catálogo.';

  @override
  String get emptyNothing => 'No hay Pokémon para mostrar.';

  @override
  String get failureNetworkTitle => 'Sin conexión';

  @override
  String get failureTimeoutTitle => 'Tiempo agotado';

  @override
  String get failureServerTitle => 'Servicio no disponible';

  @override
  String get failureUnknownTitle => 'Algo salió mal';

  @override
  String get failureNetwork => 'Sin conexión a Internet';

  @override
  String get failureTimeout => 'El servidor tardó demasiado en responder';

  @override
  String get failureServer => 'El servicio de Pokémon respondió con un error';

  @override
  String get failureRateLimit =>
      'PokeAPI recibió demasiadas peticiones. Intenta en un momento';

  @override
  String get failurePartial => 'PokeAPI devolvió una respuesta incompleta';

  @override
  String get failureUnknown => 'Ocurrió un error inesperado';

  @override
  String get backToTop => 'Volver arriba';

  @override
  String get loadingMore => 'Cargando más Pokémon';

  @override
  String get loadMore => 'Cargar más';

  @override
  String seenAll(int count) {
    return 'Has visto los $count Pokémon';
  }

  @override
  String get statusNoData => 'Aún no hay datos guardados';

  @override
  String statusLocalData(String time) {
    return 'Datos locales · última sync $time';
  }

  @override
  String get statusSyncing => 'Sincronizando…';

  @override
  String get statusSyncingDetail => 'En línea · puedes seguir navegando';

  @override
  String get statusChecking => 'Comprobando conexión';

  @override
  String get statusOnline => 'En línea';

  @override
  String get statusSyncFailed => 'No se pudo descargar el catálogo';

  @override
  String statusUpdateFailed(String time) {
    return 'No se pudo actualizar · datos de $time';
  }

  @override
  String statusUpdated(String time) {
    return 'Datos actualizados · $time';
  }

  @override
  String get statusConnected => 'Conectado a PokeAPI';

  @override
  String get statusOffline => 'Sin conexión';

  @override
  String get statusUnavailable => 'Servicio no disponible';

  @override
  String favoriteRemoved(String name) {
    return '$name ya no está en favoritos';
  }

  @override
  String favoritesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favoritos',
      one: '1 favorito',
    );
    return '$_temp0 · disponibles sin conexión';
  }

  @override
  String get favoritesEmptyTitle => 'Aún no tienes favoritos';

  @override
  String get favoritesEmptyBody =>
      'Toca el corazón de un Pokémon en el catálogo o en su detalle. Tus favoritos se guardan en el teléfono y funcionan sin conexión.';

  @override
  String get favoritesReadError => 'No se pudieron leer los favoritos.';

  @override
  String get favoriteAdd => 'Agregar a favoritos';

  @override
  String favoriteAddNamed(String name) {
    return 'Agregar a $name a favoritos';
  }

  @override
  String get favoriteRemove => 'Quitar de favoritos';

  @override
  String favoriteRemoveNamed(String name) {
    return 'Quitar a $name de favoritos';
  }

  @override
  String get shareCard => 'Compartir tarjeta';

  @override
  String get detailDownloading => 'Descargando el detalle completo…';

  @override
  String get detailOfflineNote =>
      'El detalle completo se descarga cuando hay conexión.';

  @override
  String get savedData => 'Datos guardados';

  @override
  String get nationalNumber => 'Número nacional';

  @override
  String get dataSource => 'Origen de los datos';

  @override
  String get localDatabase => 'Base local';

  @override
  String get availableOffline => 'Disponible sin conexión';

  @override
  String get artArtwork => 'Artwork';

  @override
  String get artPixel => 'Píxel';

  @override
  String artOfficialOf(String name) {
    return 'Imagen oficial de $name';
  }

  @override
  String artPixelOf(String name) {
    return 'Arte en píxeles de $name';
  }

  @override
  String artPage(int page, int count, String label) {
    return 'Imagen $page de $count: $label';
  }

  @override
  String get artSwipeHint => 'Desliza para cambiar de imagen';

  @override
  String get shinyChip => 'Shiny';

  @override
  String get shinyTooltip => 'Ver la versión shiny';

  @override
  String get statsTitle => 'Estadísticas base';

  @override
  String statsTotal(int total) {
    return 'Total $total';
  }

  @override
  String get statsEmpty => 'Sin estadísticas registradas.';

  @override
  String statSemantics(String stat, int value) {
    return '$stat: $value de 255';
  }

  @override
  String get abilitiesTitle => 'Habilidades';

  @override
  String get abilitiesEmpty => 'Sin habilidades registradas.';

  @override
  String get abilityHidden => 'Oculta';

  @override
  String get abilityNoEffect => 'Sin descripción disponible.';

  @override
  String get matchupsTitle => 'Debilidades y resistencias';

  @override
  String get matchupsMissing =>
      'La tabla de tipos todavía no se ha descargado.';

  @override
  String get matchupSuperWeak => 'Muy débil';

  @override
  String get matchupWeak => 'Débil';

  @override
  String get matchupResists => 'Resiste';

  @override
  String get matchupSuperResists => 'Resiste mucho';

  @override
  String get matchupImmune => 'Inmune';

  @override
  String get evolutionsTitle => 'Evoluciones';

  @override
  String get evolutionsNone => 'No evoluciona.';

  @override
  String get currentPokemon => 'actual';

  @override
  String formOf(String form, String species) {
    return 'Forma $form de $species';
  }

  @override
  String get formNormal => 'Normal';

  @override
  String get infoTitle => 'Datos';

  @override
  String get infoHeight => 'Altura';

  @override
  String get infoWeight => 'Peso';

  @override
  String get infoEggGroups => 'Grupos huevo';

  @override
  String get infoForms => 'Formas';

  @override
  String get movesTitle => 'Movimientos';

  @override
  String get movesEmpty => 'Sin movimientos registrados para esta forma.';

  @override
  String movesAll(int count) {
    return 'Todos ($count)';
  }

  @override
  String get movesByLevel => 'Por nivel';

  @override
  String get movesByName => 'Por nombre';

  @override
  String get moveEvolution => 'Evo.';

  @override
  String moveLevel(int level) {
    return 'Nv. $level';
  }

  @override
  String movePower(int value) {
    return 'Pot. $value';
  }

  @override
  String moveAccuracy(int value) {
    return 'Prec. $value';
  }

  @override
  String movePp(int value) {
    return 'PP $value';
  }

  @override
  String get methodLevel => 'Nivel';

  @override
  String get methodMachine => 'MT';

  @override
  String get methodTutor => 'Tutor';

  @override
  String get methodEgg => 'Huevo';

  @override
  String get methodOther => 'Otros';

  @override
  String evoLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String get evoTrade => 'Intercambio';

  @override
  String evoHolding(String item) {
    return 'con $item';
  }

  @override
  String get evoFriendship => 'Amistad';

  @override
  String get evoDay => 'de día';

  @override
  String get evoNight => 'de noche';

  @override
  String get evoLevelUp => 'Subir de nivel';

  @override
  String get cardTitle => 'Tarjeta';

  @override
  String cardTitleOf(String name) {
    return 'Tarjeta de $name';
  }

  @override
  String get cardShare => 'Compartir imagen';

  @override
  String get cardPreparing => 'Preparando…';

  @override
  String get cardShareError => 'No se pudo compartir la tarjeta';

  @override
  String get cardFooter => 'Pokédex · datos de PokeAPI';

  @override
  String cardSemantics(String name, int number, String types, int total) {
    return 'Tarjeta de $name, número $number, tipo $types, total de estadísticas $total';
  }

  @override
  String get cardTotal => 'Total';

  @override
  String get cardAbility => 'Habilidad';

  @override
  String get settingsDebug => 'Depuración';

  @override
  String get simulateOutage => 'Simular API caída';

  @override
  String get simulateOutageBody =>
      'Las consultas a PokeAPI fallan aunque haya red. Sirve para probar los reintentos y el estado «Servicio no disponible».';

  @override
  String get triviaPreview => 'Vista previa de la trivia';

  @override
  String get movesReverseHint => 'Tócalo de nuevo para invertir el orden';

  @override
  String get triviaPreviewBody =>
      'Una partida con datos de prueba, en español e inglés, mientras sus providers no están conectados.';
}
