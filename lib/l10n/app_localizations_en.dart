// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pokédex';

  @override
  String get navCatalog => 'Catalog';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navTrivia => 'Trivia';

  @override
  String get navSettings => 'Settings';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get languageSpanish => 'Spanish';

  @override
  String get languageEnglish => 'English';

  @override
  String get themeTitle => 'Theme';

  @override
  String get themeSystem => 'System default';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get retry => 'Retry';

  @override
  String get yes => 'Yes';

  @override
  String get undo => 'Undo';

  @override
  String get andSeparator => ' and ';

  @override
  String imageOf(String name) {
    return 'Image of $name';
  }

  @override
  String get imageUnavailable => 'Image unavailable';

  @override
  String get imageUnavailableShort => 'Image\nunavailable';

  @override
  String pokemonSummary(String name, int number) {
    return '$name, number $number';
  }

  @override
  String pokemonSummaryTyped(String name, int number, String types) {
    return '$name, number $number, type $types';
  }

  @override
  String get sortNumber => 'Number';

  @override
  String get sortName => 'Name';

  @override
  String get sortType => 'Type';

  @override
  String get sortBaseStatTotal => 'Base total';

  @override
  String get sortAscending => 'ascending';

  @override
  String get sortDescending => 'descending';

  @override
  String sortSemantics(String sort, String direction) {
    return 'Sort by $sort, $direction';
  }

  @override
  String get searchHint => 'Search by name';

  @override
  String get searchClear => 'Clear search';

  @override
  String get filtersButton => 'Filters';

  @override
  String get viewList => 'Show as list';

  @override
  String get viewGrid => 'Show as grid';

  @override
  String typeFallback(int id) {
    return 'Type $id';
  }

  @override
  String get removeTypeFilter => 'Remove type filter';

  @override
  String get removeGenerationFilter => 'Remove generation filter';

  @override
  String savedPartial(int saved, int total) {
    return '$saved of $total saved: search and filters only see the saved ones.';
  }

  @override
  String get noResultsTitle => 'No Pokémon match';

  @override
  String get noResultsBody => 'Try another name or remove a filter.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get filterType => 'Type';

  @override
  String get filterGeneration => 'Generation';

  @override
  String get filterClear => 'Clear';

  @override
  String get filterApply => 'Apply';

  @override
  String get catalogLoading => 'Loading catalog';

  @override
  String get catalogDownloadingFirst => 'Downloading the first page…';

  @override
  String get emptyTitle => 'No Pokémon saved yet';

  @override
  String get emptyBody =>
      'Connect to the internet to download the catalog. Then you can browse it offline.';

  @override
  String get emptyOffline =>
      'Offline. Connect to the internet to download the catalog.';

  @override
  String get emptyNothing => 'There are no Pokémon to show.';

  @override
  String get failureNetworkTitle => 'No connection';

  @override
  String get failureTimeoutTitle => 'Timed out';

  @override
  String get failureServerTitle => 'Service unavailable';

  @override
  String get failureUnknownTitle => 'Something went wrong';

  @override
  String get failureNetwork => 'No internet connection';

  @override
  String get failureTimeout => 'The server took too long to respond';

  @override
  String get failureServer => 'The Pokémon service responded with an error';

  @override
  String get failureRateLimit =>
      'PokeAPI received too many requests. Try again in a moment';

  @override
  String get failurePartial => 'PokeAPI returned an incomplete response';

  @override
  String get failureUnknown => 'An unexpected error occurred';

  @override
  String get backToTop => 'Back to top';

  @override
  String get loadingMore => 'Loading more Pokémon';

  @override
  String get loadMore => 'Load more';

  @override
  String seenAll(int count) {
    return 'You\'ve seen all $count Pokémon';
  }

  @override
  String get statusNoData => 'No data saved yet';

  @override
  String statusLocalData(String time) {
    return 'Local data · last sync $time';
  }

  @override
  String get statusSyncing => 'Syncing…';

  @override
  String get statusSyncingDetail => 'Online · you can keep browsing';

  @override
  String get statusChecking => 'Checking connection';

  @override
  String get statusOnline => 'Online';

  @override
  String get statusSyncFailed => 'Couldn\'t download the catalog';

  @override
  String statusUpdateFailed(String time) {
    return 'Couldn\'t update · data from $time';
  }

  @override
  String statusUpdated(String time) {
    return 'Data updated · $time';
  }

  @override
  String get statusConnected => 'Connected to PokeAPI';

  @override
  String get statusOffline => 'Offline';

  @override
  String get statusUnavailable => 'Service unavailable';

  @override
  String favoriteRemoved(String name) {
    return '$name removed from favorites';
  }

  @override
  String favoritesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favorites',
      one: '1 favorite',
    );
    return '$_temp0 · available offline';
  }

  @override
  String get favoritesEmptyTitle => 'No favorites yet';

  @override
  String get favoritesEmptyBody =>
      'Tap the heart on a Pokémon in the catalog or in its detail. Your favorites are saved on the phone and work offline.';

  @override
  String get favoritesReadError => 'Couldn\'t read your favorites.';

  @override
  String get favoriteAdd => 'Add to favorites';

  @override
  String favoriteAddNamed(String name) {
    return 'Add $name to favorites';
  }

  @override
  String get favoriteRemove => 'Remove from favorites';

  @override
  String favoriteRemoveNamed(String name) {
    return 'Remove $name from favorites';
  }

  @override
  String get shareCard => 'Share card';

  @override
  String get detailDownloading => 'Downloading the full detail…';

  @override
  String get detailOfflineNote =>
      'The full detail downloads when you are online.';

  @override
  String get savedData => 'Saved data';

  @override
  String get nationalNumber => 'National number';

  @override
  String get dataSource => 'Data source';

  @override
  String get localDatabase => 'Local database';

  @override
  String get availableOffline => 'Available offline';

  @override
  String get artArtwork => 'Artwork';

  @override
  String get artPixel => 'Pixel';

  @override
  String artOfficialOf(String name) {
    return 'Official artwork of $name';
  }

  @override
  String artPixelOf(String name) {
    return 'Pixel art of $name';
  }

  @override
  String artPage(int page, int count, String label) {
    return 'Image $page of $count: $label';
  }

  @override
  String get artSwipeHint => 'Swipe to change the image';

  @override
  String get shinyChip => 'Shiny';

  @override
  String get shinyTooltip => 'Show the shiny version';

  @override
  String get statsTitle => 'Base stats';

  @override
  String statsTotal(int total) {
    return 'Total $total';
  }

  @override
  String get statsEmpty => 'No stats recorded.';

  @override
  String statSemantics(String stat, int value) {
    return '$stat: $value of 255';
  }

  @override
  String get abilitiesTitle => 'Abilities';

  @override
  String get abilitiesEmpty => 'No abilities recorded.';

  @override
  String get abilityHidden => 'Hidden';

  @override
  String get abilityNoEffect => 'No description available.';

  @override
  String get matchupsTitle => 'Weaknesses and resistances';

  @override
  String get matchupsMissing => 'The type chart hasn\'t been downloaded yet.';

  @override
  String get matchupSuperWeak => 'Very weak';

  @override
  String get matchupWeak => 'Weak';

  @override
  String get matchupResists => 'Resists';

  @override
  String get matchupSuperResists => 'Strongly resists';

  @override
  String get matchupImmune => 'Immune';

  @override
  String get evolutionsTitle => 'Evolutions';

  @override
  String get evolutionsNone => 'Does not evolve.';

  @override
  String get currentPokemon => 'current';

  @override
  String formOf(String form, String species) {
    return '$form form of $species';
  }

  @override
  String get formNormal => 'Normal';

  @override
  String get infoTitle => 'Info';

  @override
  String get infoHeight => 'Height';

  @override
  String get infoWeight => 'Weight';

  @override
  String get infoEggGroups => 'Egg groups';

  @override
  String get infoForms => 'Forms';

  @override
  String get movesTitle => 'Moves';

  @override
  String get movesEmpty => 'No moves recorded for this form.';

  @override
  String movesAll(int count) {
    return 'All ($count)';
  }

  @override
  String get movesByLevel => 'By level';

  @override
  String get movesByName => 'By name';

  @override
  String get moveEvolution => 'Evo.';

  @override
  String moveLevel(int level) {
    return 'Lv. $level';
  }

  @override
  String movePower(int value) {
    return 'Pow. $value';
  }

  @override
  String moveAccuracy(int value) {
    return 'Acc. $value';
  }

  @override
  String movePp(int value) {
    return 'PP $value';
  }

  @override
  String get methodLevel => 'Level';

  @override
  String get methodMachine => 'TM';

  @override
  String get methodTutor => 'Tutor';

  @override
  String get methodEgg => 'Egg';

  @override
  String get methodOther => 'Other';

  @override
  String evoLevel(int level) {
    return 'Level $level';
  }

  @override
  String get evoTrade => 'Trade';

  @override
  String evoHolding(String item) {
    return 'holding $item';
  }

  @override
  String get evoFriendship => 'Friendship';

  @override
  String get evoDay => 'during the day';

  @override
  String get evoNight => 'at night';

  @override
  String get evoLevelUp => 'Level up';

  @override
  String get cardTitle => 'Card';

  @override
  String cardTitleOf(String name) {
    return '$name\'s card';
  }

  @override
  String get cardShare => 'Share image';

  @override
  String get cardPreparing => 'Preparing…';

  @override
  String get cardShareError => 'Couldn\'t share the card';

  @override
  String get cardFooter => 'Pokédex · data from PokeAPI';

  @override
  String cardSemantics(String name, int number, String types, int total) {
    return 'Card for $name, number $number, type $types, stat total $total';
  }

  @override
  String get cardTotal => 'Total';

  @override
  String get cardAbility => 'Ability';

  @override
  String get settingsDebug => 'Debug';

  @override
  String get simulateOutage => 'Simulate API outage';

  @override
  String get simulateOutageBody =>
      'PokeAPI requests fail even with a connection. Useful to test the retries and the \"Service unavailable\" state.';

  @override
  String get triviaPreview => 'Trivia preview';

  @override
  String get movesReverseHint => 'Tap it again to reverse the order';

  @override
  String get triviaPreviewBody =>
      'A game with sample data, in Spanish and English, while its providers are not connected yet.';
}
