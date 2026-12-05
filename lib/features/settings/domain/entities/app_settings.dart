/// Paleta elegida: el tema que pidio el usuario. [system] sigue al
/// telefono y es el valor por defecto. No usa ThemeMode de Flutter para que
/// el dominio no dependa del framework; la presentacion lo traduce.
///
/// El idioma no va aqui: lo guarda localeProvider (core/l10n).
enum ThemePreference { system, light, dark }
