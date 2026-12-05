import 'package:flutter/widgets.dart';
import 'package:pokedex/l10n/app_localizations.dart';

/// Atajo de textos: `context.texts.retry` en vez de
/// `AppLocalizations.of(context).retry`, y [isEnglish] para las tablas que
/// traen los dos idiomas juntos (tipos, estadisticas, objetos...).
extension L10nContext on BuildContext {
  AppLocalizations get texts => AppLocalizations.of(this);

  /// true si la app se muestra en ingles (el idioma elegido o, si sigue al
  /// telefono, el que resolvio el MaterialApp).
  bool get isEnglish => Localizations.localeOf(this).languageCode == 'en';

  /// Numero con un decimal en el formato del idioma: "1,7" en espanol y
  /// "1.7" en ingles.
  String decimal(double value) {
    final text = value.toStringAsFixed(1);
    return isEnglish ? text : text.replaceAll('.', ',');
  }
}
