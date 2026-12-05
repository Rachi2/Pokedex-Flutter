import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Pokédex'**
  String get appTitle;

  /// No description provided for @navCatalog.
  ///
  /// In es, this message translates to:
  /// **'Catálogo'**
  String get navCatalog;

  /// No description provided for @navFavorites.
  ///
  /// In es, this message translates to:
  /// **'Favoritos'**
  String get navFavorites;

  /// No description provided for @navTrivia.
  ///
  /// In es, this message translates to:
  /// **'Trivia'**
  String get navTrivia;

  /// No description provided for @navSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get navSettings;

  /// No description provided for @languageTitle.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In es, this message translates to:
  /// **'Según el sistema'**
  String get languageSystem;

  /// No description provided for @languageSpanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @languageEnglish.
  ///
  /// In es, this message translates to:
  /// **'Inglés'**
  String get languageEnglish;

  /// No description provided for @themeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get themeTitle;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Según el sistema'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @settingsAppearance.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get settingsAppearance;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @yes.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get yes;

  /// No description provided for @undo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get undo;

  /// No description provided for @andSeparator.
  ///
  /// In es, this message translates to:
  /// **' y '**
  String get andSeparator;

  /// No description provided for @imageOf.
  ///
  /// In es, this message translates to:
  /// **'Imagen de {name}'**
  String imageOf(String name);

  /// No description provided for @imageUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Imagen no disponible'**
  String get imageUnavailable;

  /// No description provided for @imageUnavailableShort.
  ///
  /// In es, this message translates to:
  /// **'Imagen\nno disponible'**
  String get imageUnavailableShort;

  /// No description provided for @pokemonSummary.
  ///
  /// In es, this message translates to:
  /// **'{name}, número {number}'**
  String pokemonSummary(String name, int number);

  /// No description provided for @pokemonSummaryTyped.
  ///
  /// In es, this message translates to:
  /// **'{name}, número {number}, tipo {types}'**
  String pokemonSummaryTyped(String name, int number, String types);

  /// No description provided for @sortNumber.
  ///
  /// In es, this message translates to:
  /// **'Número'**
  String get sortNumber;

  /// No description provided for @sortName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get sortName;

  /// No description provided for @sortType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get sortType;

  /// No description provided for @sortBaseStatTotal.
  ///
  /// In es, this message translates to:
  /// **'Total base'**
  String get sortBaseStatTotal;

  /// No description provided for @sortAscending.
  ///
  /// In es, this message translates to:
  /// **'ascendente'**
  String get sortAscending;

  /// No description provided for @sortDescending.
  ///
  /// In es, this message translates to:
  /// **'descendente'**
  String get sortDescending;

  /// No description provided for @sortSemantics.
  ///
  /// In es, this message translates to:
  /// **'Ordenar por {sort}, {direction}'**
  String sortSemantics(String sort, String direction);

  /// No description provided for @searchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre'**
  String get searchHint;

  /// No description provided for @searchClear.
  ///
  /// In es, this message translates to:
  /// **'Borrar búsqueda'**
  String get searchClear;

  /// No description provided for @filtersButton.
  ///
  /// In es, this message translates to:
  /// **'Filtros'**
  String get filtersButton;

  /// No description provided for @viewList.
  ///
  /// In es, this message translates to:
  /// **'Ver en lista'**
  String get viewList;

  /// No description provided for @viewGrid.
  ///
  /// In es, this message translates to:
  /// **'Ver en cuadrícula'**
  String get viewGrid;

  /// No description provided for @typeFallback.
  ///
  /// In es, this message translates to:
  /// **'Tipo {id}'**
  String typeFallback(int id);

  /// No description provided for @removeTypeFilter.
  ///
  /// In es, this message translates to:
  /// **'Quitar filtro de tipo'**
  String get removeTypeFilter;

  /// No description provided for @removeGenerationFilter.
  ///
  /// In es, this message translates to:
  /// **'Quitar filtro de generación'**
  String get removeGenerationFilter;

  /// No description provided for @savedPartial.
  ///
  /// In es, this message translates to:
  /// **'{saved} de {total} guardados: la búsqueda y los filtros solo ven los guardados.'**
  String savedPartial(int saved, int total);

  /// No description provided for @noResultsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ningún Pokémon coincide'**
  String get noResultsTitle;

  /// No description provided for @noResultsBody.
  ///
  /// In es, this message translates to:
  /// **'Prueba con otro nombre o quita algún filtro.'**
  String get noResultsBody;

  /// No description provided for @clearFilters.
  ///
  /// In es, this message translates to:
  /// **'Quitar filtros'**
  String get clearFilters;

  /// No description provided for @filterType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get filterType;

  /// No description provided for @filterGeneration.
  ///
  /// In es, this message translates to:
  /// **'Generación'**
  String get filterGeneration;

  /// No description provided for @filterClear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar'**
  String get filterClear;

  /// No description provided for @filterApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get filterApply;

  /// No description provided for @catalogLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando catálogo'**
  String get catalogLoading;

  /// No description provided for @catalogDownloadingFirst.
  ///
  /// In es, this message translates to:
  /// **'Descargando la primera página…'**
  String get catalogDownloadingFirst;

  /// No description provided for @emptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay Pokémon guardados'**
  String get emptyTitle;

  /// No description provided for @emptyBody.
  ///
  /// In es, this message translates to:
  /// **'Conéctate a Internet para descargar el catálogo. Después podrás verlo sin conexión.'**
  String get emptyBody;

  /// No description provided for @emptyOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Conéctate a Internet para descargar el catálogo.'**
  String get emptyOffline;

  /// No description provided for @emptyNothing.
  ///
  /// In es, this message translates to:
  /// **'No hay Pokémon para mostrar.'**
  String get emptyNothing;

  /// No description provided for @failureNetworkTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión'**
  String get failureNetworkTitle;

  /// No description provided for @failureTimeoutTitle.
  ///
  /// In es, this message translates to:
  /// **'Tiempo agotado'**
  String get failureTimeoutTitle;

  /// No description provided for @failureServerTitle.
  ///
  /// In es, this message translates to:
  /// **'Servicio no disponible'**
  String get failureServerTitle;

  /// No description provided for @failureUnknownTitle.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal'**
  String get failureUnknownTitle;

  /// No description provided for @failureNetwork.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión a Internet'**
  String get failureNetwork;

  /// No description provided for @failureTimeout.
  ///
  /// In es, this message translates to:
  /// **'El servidor tardó demasiado en responder'**
  String get failureTimeout;

  /// No description provided for @failureServer.
  ///
  /// In es, this message translates to:
  /// **'El servicio de Pokémon respondió con un error'**
  String get failureServer;

  /// No description provided for @failureRateLimit.
  ///
  /// In es, this message translates to:
  /// **'PokeAPI recibió demasiadas peticiones. Intenta en un momento'**
  String get failureRateLimit;

  /// No description provided for @failurePartial.
  ///
  /// In es, this message translates to:
  /// **'PokeAPI devolvió una respuesta incompleta'**
  String get failurePartial;

  /// No description provided for @failureUnknown.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error inesperado'**
  String get failureUnknown;

  /// No description provided for @backToTop.
  ///
  /// In es, this message translates to:
  /// **'Volver arriba'**
  String get backToTop;

  /// No description provided for @loadingMore.
  ///
  /// In es, this message translates to:
  /// **'Cargando más Pokémon'**
  String get loadingMore;

  /// No description provided for @loadMore.
  ///
  /// In es, this message translates to:
  /// **'Cargar más'**
  String get loadMore;

  /// No description provided for @seenAll.
  ///
  /// In es, this message translates to:
  /// **'Has visto los {count} Pokémon'**
  String seenAll(int count);

  /// No description provided for @statusNoData.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay datos guardados'**
  String get statusNoData;

  /// No description provided for @statusLocalData.
  ///
  /// In es, this message translates to:
  /// **'Datos locales · última sync {time}'**
  String statusLocalData(String time);

  /// No description provided for @statusSyncing.
  ///
  /// In es, this message translates to:
  /// **'Sincronizando…'**
  String get statusSyncing;

  /// No description provided for @statusSyncingDetail.
  ///
  /// In es, this message translates to:
  /// **'En línea · puedes seguir navegando'**
  String get statusSyncingDetail;

  /// No description provided for @statusChecking.
  ///
  /// In es, this message translates to:
  /// **'Comprobando conexión'**
  String get statusChecking;

  /// No description provided for @statusOnline.
  ///
  /// In es, this message translates to:
  /// **'En línea'**
  String get statusOnline;

  /// No description provided for @statusSyncFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo descargar el catálogo'**
  String get statusSyncFailed;

  /// No description provided for @statusUpdateFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar · datos de {time}'**
  String statusUpdateFailed(String time);

  /// No description provided for @statusUpdated.
  ///
  /// In es, this message translates to:
  /// **'Datos actualizados · {time}'**
  String statusUpdated(String time);

  /// No description provided for @statusConnected.
  ///
  /// In es, this message translates to:
  /// **'Conectado a PokeAPI'**
  String get statusConnected;

  /// No description provided for @statusOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión'**
  String get statusOffline;

  /// No description provided for @statusUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Servicio no disponible'**
  String get statusUnavailable;

  /// No description provided for @favoriteRemoved.
  ///
  /// In es, this message translates to:
  /// **'{name} ya no está en favoritos'**
  String favoriteRemoved(String name);

  /// No description provided for @favoritesCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 favorito} other{{count} favoritos}} · disponibles sin conexión'**
  String favoritesCount(int count);

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes favoritos'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Toca el corazón de un Pokémon en el catálogo o en su detalle. Tus favoritos se guardan en el teléfono y funcionan sin conexión.'**
  String get favoritesEmptyBody;

  /// No description provided for @favoritesReadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron leer los favoritos.'**
  String get favoritesReadError;

  /// No description provided for @favoriteAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar a favoritos'**
  String get favoriteAdd;

  /// No description provided for @favoriteAddNamed.
  ///
  /// In es, this message translates to:
  /// **'Agregar a {name} a favoritos'**
  String favoriteAddNamed(String name);

  /// No description provided for @favoriteRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar de favoritos'**
  String get favoriteRemove;

  /// No description provided for @favoriteRemoveNamed.
  ///
  /// In es, this message translates to:
  /// **'Quitar a {name} de favoritos'**
  String favoriteRemoveNamed(String name);

  /// No description provided for @shareCard.
  ///
  /// In es, this message translates to:
  /// **'Compartir tarjeta'**
  String get shareCard;

  /// No description provided for @detailDownloading.
  ///
  /// In es, this message translates to:
  /// **'Descargando el detalle completo…'**
  String get detailDownloading;

  /// No description provided for @detailOfflineNote.
  ///
  /// In es, this message translates to:
  /// **'El detalle completo se descarga cuando hay conexión.'**
  String get detailOfflineNote;

  /// No description provided for @savedData.
  ///
  /// In es, this message translates to:
  /// **'Datos guardados'**
  String get savedData;

  /// No description provided for @nationalNumber.
  ///
  /// In es, this message translates to:
  /// **'Número nacional'**
  String get nationalNumber;

  /// No description provided for @dataSource.
  ///
  /// In es, this message translates to:
  /// **'Origen de los datos'**
  String get dataSource;

  /// No description provided for @localDatabase.
  ///
  /// In es, this message translates to:
  /// **'Base local'**
  String get localDatabase;

  /// No description provided for @availableOffline.
  ///
  /// In es, this message translates to:
  /// **'Disponible sin conexión'**
  String get availableOffline;

  /// No description provided for @artArtwork.
  ///
  /// In es, this message translates to:
  /// **'Artwork'**
  String get artArtwork;

  /// No description provided for @artPixel.
  ///
  /// In es, this message translates to:
  /// **'Píxel'**
  String get artPixel;

  /// No description provided for @artOfficialOf.
  ///
  /// In es, this message translates to:
  /// **'Imagen oficial de {name}'**
  String artOfficialOf(String name);

  /// No description provided for @artPixelOf.
  ///
  /// In es, this message translates to:
  /// **'Arte en píxeles de {name}'**
  String artPixelOf(String name);

  /// No description provided for @artPage.
  ///
  /// In es, this message translates to:
  /// **'Imagen {page} de {count}: {label}'**
  String artPage(int page, int count, String label);

  /// No description provided for @artSwipeHint.
  ///
  /// In es, this message translates to:
  /// **'Desliza para cambiar de imagen'**
  String get artSwipeHint;

  /// No description provided for @shinyChip.
  ///
  /// In es, this message translates to:
  /// **'Shiny'**
  String get shinyChip;

  /// No description provided for @shinyTooltip.
  ///
  /// In es, this message translates to:
  /// **'Ver la versión shiny'**
  String get shinyTooltip;

  /// No description provided for @statsTitle.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas base'**
  String get statsTitle;

  /// No description provided for @statsTotal.
  ///
  /// In es, this message translates to:
  /// **'Total {total}'**
  String statsTotal(int total);

  /// No description provided for @statsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin estadísticas registradas.'**
  String get statsEmpty;

  /// No description provided for @statSemantics.
  ///
  /// In es, this message translates to:
  /// **'{stat}: {value} de 255'**
  String statSemantics(String stat, int value);

  /// No description provided for @abilitiesTitle.
  ///
  /// In es, this message translates to:
  /// **'Habilidades'**
  String get abilitiesTitle;

  /// No description provided for @abilitiesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin habilidades registradas.'**
  String get abilitiesEmpty;

  /// No description provided for @abilityHidden.
  ///
  /// In es, this message translates to:
  /// **'Oculta'**
  String get abilityHidden;

  /// No description provided for @abilityNoEffect.
  ///
  /// In es, this message translates to:
  /// **'Sin descripción disponible.'**
  String get abilityNoEffect;

  /// No description provided for @matchupsTitle.
  ///
  /// In es, this message translates to:
  /// **'Debilidades y resistencias'**
  String get matchupsTitle;

  /// No description provided for @matchupsMissing.
  ///
  /// In es, this message translates to:
  /// **'La tabla de tipos todavía no se ha descargado.'**
  String get matchupsMissing;

  /// No description provided for @matchupSuperWeak.
  ///
  /// In es, this message translates to:
  /// **'Muy débil'**
  String get matchupSuperWeak;

  /// No description provided for @matchupWeak.
  ///
  /// In es, this message translates to:
  /// **'Débil'**
  String get matchupWeak;

  /// No description provided for @matchupResists.
  ///
  /// In es, this message translates to:
  /// **'Resiste'**
  String get matchupResists;

  /// No description provided for @matchupSuperResists.
  ///
  /// In es, this message translates to:
  /// **'Resiste mucho'**
  String get matchupSuperResists;

  /// No description provided for @matchupImmune.
  ///
  /// In es, this message translates to:
  /// **'Inmune'**
  String get matchupImmune;

  /// No description provided for @evolutionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Evoluciones'**
  String get evolutionsTitle;

  /// No description provided for @evolutionsNone.
  ///
  /// In es, this message translates to:
  /// **'No evoluciona.'**
  String get evolutionsNone;

  /// No description provided for @currentPokemon.
  ///
  /// In es, this message translates to:
  /// **'actual'**
  String get currentPokemon;

  /// No description provided for @formOf.
  ///
  /// In es, this message translates to:
  /// **'Forma {form} de {species}'**
  String formOf(String form, String species);

  /// No description provided for @formNormal.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get formNormal;

  /// No description provided for @infoTitle.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get infoTitle;

  /// No description provided for @infoHeight.
  ///
  /// In es, this message translates to:
  /// **'Altura'**
  String get infoHeight;

  /// No description provided for @infoWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get infoWeight;

  /// No description provided for @infoEggGroups.
  ///
  /// In es, this message translates to:
  /// **'Grupos huevo'**
  String get infoEggGroups;

  /// No description provided for @infoForms.
  ///
  /// In es, this message translates to:
  /// **'Formas'**
  String get infoForms;

  /// No description provided for @movesTitle.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get movesTitle;

  /// No description provided for @movesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin movimientos registrados para esta forma.'**
  String get movesEmpty;

  /// No description provided for @movesAll.
  ///
  /// In es, this message translates to:
  /// **'Todos ({count})'**
  String movesAll(int count);

  /// No description provided for @movesByLevel.
  ///
  /// In es, this message translates to:
  /// **'Por nivel'**
  String get movesByLevel;

  /// No description provided for @movesByName.
  ///
  /// In es, this message translates to:
  /// **'Por nombre'**
  String get movesByName;

  /// No description provided for @moveEvolution.
  ///
  /// In es, this message translates to:
  /// **'Evo.'**
  String get moveEvolution;

  /// No description provided for @moveLevel.
  ///
  /// In es, this message translates to:
  /// **'Nv. {level}'**
  String moveLevel(int level);

  /// No description provided for @movePower.
  ///
  /// In es, this message translates to:
  /// **'Pot. {value}'**
  String movePower(int value);

  /// No description provided for @moveAccuracy.
  ///
  /// In es, this message translates to:
  /// **'Prec. {value}'**
  String moveAccuracy(int value);

  /// No description provided for @movePp.
  ///
  /// In es, this message translates to:
  /// **'PP {value}'**
  String movePp(int value);

  /// No description provided for @methodLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel'**
  String get methodLevel;

  /// No description provided for @methodMachine.
  ///
  /// In es, this message translates to:
  /// **'MT'**
  String get methodMachine;

  /// No description provided for @methodTutor.
  ///
  /// In es, this message translates to:
  /// **'Tutor'**
  String get methodTutor;

  /// No description provided for @methodEgg.
  ///
  /// In es, this message translates to:
  /// **'Huevo'**
  String get methodEgg;

  /// No description provided for @methodOther.
  ///
  /// In es, this message translates to:
  /// **'Otros'**
  String get methodOther;

  /// No description provided for @evoLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel {level}'**
  String evoLevel(int level);

  /// No description provided for @evoTrade.
  ///
  /// In es, this message translates to:
  /// **'Intercambio'**
  String get evoTrade;

  /// No description provided for @evoHolding.
  ///
  /// In es, this message translates to:
  /// **'con {item}'**
  String evoHolding(String item);

  /// No description provided for @evoFriendship.
  ///
  /// In es, this message translates to:
  /// **'Amistad'**
  String get evoFriendship;

  /// No description provided for @evoDay.
  ///
  /// In es, this message translates to:
  /// **'de día'**
  String get evoDay;

  /// No description provided for @evoNight.
  ///
  /// In es, this message translates to:
  /// **'de noche'**
  String get evoNight;

  /// No description provided for @evoLevelUp.
  ///
  /// In es, this message translates to:
  /// **'Subir de nivel'**
  String get evoLevelUp;

  /// No description provided for @cardTitle.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta'**
  String get cardTitle;

  /// No description provided for @cardTitleOf.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta de {name}'**
  String cardTitleOf(String name);

  /// No description provided for @cardShare.
  ///
  /// In es, this message translates to:
  /// **'Compartir imagen'**
  String get cardShare;

  /// No description provided for @cardPreparing.
  ///
  /// In es, this message translates to:
  /// **'Preparando…'**
  String get cardPreparing;

  /// No description provided for @cardShareError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo compartir la tarjeta'**
  String get cardShareError;

  /// No description provided for @cardFooter.
  ///
  /// In es, this message translates to:
  /// **'Pokédex · datos de PokeAPI'**
  String get cardFooter;

  /// No description provided for @cardSemantics.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta de {name}, número {number}, tipo {types}, total de estadísticas {total}'**
  String cardSemantics(String name, int number, String types, int total);

  /// No description provided for @cardTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get cardTotal;

  /// No description provided for @cardAbility.
  ///
  /// In es, this message translates to:
  /// **'Habilidad'**
  String get cardAbility;

  /// No description provided for @settingsDebug.
  ///
  /// In es, this message translates to:
  /// **'Depuración'**
  String get settingsDebug;

  /// No description provided for @simulateOutage.
  ///
  /// In es, this message translates to:
  /// **'Simular API caída'**
  String get simulateOutage;

  /// No description provided for @simulateOutageBody.
  ///
  /// In es, this message translates to:
  /// **'Las consultas a PokeAPI fallan aunque haya red. Sirve para probar los reintentos y el estado «Servicio no disponible».'**
  String get simulateOutageBody;

  /// No description provided for @triviaPreview.
  ///
  /// In es, this message translates to:
  /// **'Vista previa de la trivia'**
  String get triviaPreview;

  /// No description provided for @movesReverseHint.
  ///
  /// In es, this message translates to:
  /// **'Tócalo de nuevo para invertir el orden'**
  String get movesReverseHint;

  /// No description provided for @triviaPreviewBody.
  ///
  /// In es, this message translates to:
  /// **'Una partida con datos de prueba, en español e inglés, mientras sus providers no están conectados.'**
  String get triviaPreviewBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
