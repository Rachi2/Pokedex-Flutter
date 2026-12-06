# Pokédex Flutter

Pokédex móvil construida con Flutter que consume la API GraphQL de PokeAPI y funciona con una arquitectura **Offline-First**: la interfaz siempre lee de una base de datos local, y la red solo sirve para mantener esa base actualizada.

Proyecto final de Desarrollo de Aplicaciones Móviles (PUCMM). Integrantes: Yuji Yamaki y Fanny Williams.

## Funcionalidades

| Funcionalidad | Qué hace |
|---|---|
| Catálogo | Los 1025 Pokémon con nombre, número, imagen y tipos, en lista o en cuadrícula. Se descarga en segundo plano y se lee siempre de la base |
| Búsqueda, filtros y orden | Búsqueda por nombre, filtros por tipo y generación, y orden por número, nombre, tipo o total de estadísticas base, de forma ascendente o descendente. Todo funciona sin conexión y se recuerda entre sesiones |
| Detalle completo | Estadísticas con barras y total, habilidades con su efecto, debilidades y resistencias, cadena evolutiva con sus disparadores y formas, movimientos con filtro y orden, datos de la especie y versión shiny |
| Favoritos | Corazón en el catálogo y en el detalle, y una pestaña con los favoritos guardados. Funcionan sin conexión |
| Trivia | «¿Quién es ese Pokémon?» con silueta, 4 opciones, tiempo por pregunta, puntaje, ranking local y logros. Funciona sin conexión si hay suficientes imágenes guardadas |
| Indicador de conectividad | Muestra en todo momento si hay conexión, si PokeAPI responde y cuándo fue la última sincronización |
| Ajustes | Tema (sistema, claro u oscuro) e idioma (sistema, español o inglés). En modo depuración, el simulador de API caída |
| Pokémon Card | Tarjeta del Pokémon que se genera como imagen y se comparte |
| Idiomas | Toda la aplicación en español y en inglés |

## Requisitos de ejecución

- Flutter 3.47.7 (canal estable) con Dart 3.13.5 o superior.
- Un dispositivo o emulador Android. La aplicación se ha probado en Android; iOS no se ha probado.
- Internet la primera vez que se abre la aplicación, para descargar el catálogo. Después, todo lo guardado funciona sin conexión.

## Instalación

```bash
git clone https://github.com/Rachi2/Pokedex-Flutter.git
cd Pokedex-Flutter
flutter pub get
flutter run
```

Los archivos `.g.dart` de Drift y los de traducción (`lib/l10n/app_localizations*.dart`) están en el repositorio. Solo hay que regenerarlos si se cambian las tablas o los textos:

```bash
dart run build_runner build
flutter gen-l10n
```

## Tecnologías

| Dependencia | Para qué se usa | Por qué |
|---|---|---|
| `flutter_riverpod` | Estado e inyección de dependencias | Modela flujos y estados asíncronos, y permite sustituir dependencias en pruebas. Ver [ADR-0002](docs/adr/0002-riverpod-estado-e-inyeccion.md) |
| `drift` | Base de datos local sobre SQLite | Esquema tipado, consultas observables, transacciones y migraciones. Ver [ADR-0001](docs/adr/0001-drift-como-fuente-de-verdad.md) |
| `graphql` | Cliente de la API de PokeAPI | Ejecuta las consultas GraphQL y permite desactivar su caché con `FetchPolicy.noCache` |
| `connectivity_plus` | Detectar cambios de red | Avisa cuándo cambia la red; la disponibilidad real se comprueba aparte contra la API |
| `cached_network_image` | Mostrar y guardar imágenes | Guarda las imágenes en disco para verlas sin conexión |
| `flutter_cache_manager` | Configurar la caché de imágenes | Fija el límite de archivos y el tiempo sin uso antes de borrarlos. También deja que la trivia compruebe si una imagen ya está guardada sin usar la red. Ya venía dentro de `cached_network_image` y se declara porque se usa directamente |
| `share_plus` | Compartir la Pokémon Card | Abre el menú de compartir del sistema y acepta la imagen generada en memoria, sin guardarla antes en un archivo |
| `flutter_localizations`, `intl` | Español e inglés | Textos en archivos ARB con código generado, y las traducciones de Material (botones, fechas) en los dos idiomas |
| `path_provider`, `path` | Ubicar el archivo de la base | Dan la carpeta de documentos de la aplicación y arman la ruta |
| `sqlite3_flutter_libs` | Soporte nativo de SQLite | Dependencia inicial del proyecto; su versión actual está marcada como descontinuada y queda pendiente revisar si se puede retirar |
| `cupertino_icons` | Íconos de iOS | Viene con la plantilla de Flutter |
| `drift_dev`, `build_runner` | Generar el código de Drift | Solo se usan durante el desarrollo |
| `flutter_lints` | Reglas de análisis estático | Conjunto de reglas recomendado para `flutter analyze` |

## Arquitectura

El código está organizado **por funcionalidades** (`pokemon`, `favorites`, `trivia`, `connectivity`, `settings`) y cada una se divide en capas. Las dependencias apuntan hacia el dominio.

| Capa | Responsabilidad | Restricción |
|---|---|---|
| **Presentation** | Páginas, widgets y estado de pantalla | No toca GraphQL ni Drift |
| **Domain** | Entidades, contratos de repositorio, reglas y casos de uso | No depende de Flutter, GraphQL ni Drift |
| **Data** | Implementación de repositorios, fuentes de datos, DTO, mapeadores y sincronización | Traduce los errores técnicos a `Failure` |

```mermaid
flowchart TD
    subgraph Presentation
        UI["Catálogo, detalle, favoritos, trivia, ajustes e indicador"]
        State["Providers de cada pantalla"]
    end
    subgraph Domain
        UseCases["Casos de uso y reglas (TriviaRules, MoveFilter)"]
        Contracts["Contratos: Pokemon, PokemonDetail, Favorites, Trivia, Settings y Connectivity"]
    end
    subgraph Data
        Repos["Repositorios"]
        Sync["CatalogSyncCoordinator y RetryPolicy"]
        Local["Fuentes de datos locales"]
        Remote["PokemonRemoteDataSource"]
        Conn["ConnectivityRepositoryImpl"]
        Images["PokemonImageCache"]
    end
    DB[("SQLite con Drift")]
    API["PokeAPI GraphQL"]

    UI --> State
    State --> UseCases
    State --> Contracts
    UseCases --> Contracts
    Repos -. implementan .-> Contracts
    Conn -. implementa .-> Contracts
    Repos --> Local
    Repos --> Sync
    Repos --> Remote
    Repos --> Images
    Sync --> Remote
    Sync --> Local
    Sync --> Conn
    Local --> DB
    Remote --> API
    Conn --> API
    Images --> API
```

**Recorrido de un Pokémon desde PokeAPI hasta la pantalla:**

1. `PokemonRemoteDataSource` ejecuta `catalogQuery` y convierte la respuesta en `PokemonDto`.
2. `CatalogSyncCoordinator` usa `PokemonMapper` para convertir los DTO en filas de Drift.
3. `PokemonLocalDataSource.upsertPage` guarda las filas dentro de una transacción.
4. El stream de Drift emite el cambio.
5. `PokemonRepositoryImpl` convierte las filas en entidades `Pokemon`.
6. `catalogProvider` calcula el estado de la pantalla, con el filtro que eligió el usuario.
7. `CatalogPage` lo muestra.

El detalle sigue el mismo camino: `PokemonDetailRepositoryImpl` lo descarga al abrir la pantalla, lo guarda en una transacción con `PokemonDetailLocalDataSource` y la pantalla lo lee del stream de la base. La respuesta de la red nunca llega directamente a un widget.

La inyección de dependencias se hace con providers de Riverpod: los compartidos están en `core/di/core_providers.dart` y los de cada funcionalidad, en su archivo `*_providers.dart` (`pokemon`, `favorites`, `trivia` y `settings`). Los diagramas de cada flujo están en [docs/arquitectura.md](docs/arquitectura.md).

## Estructura del proyecto

```text
lib/
├── main.dart                # Precarga tema, idioma y vista antes de dibujar
├── app/                     # Aplicación, tema y marco con la navegación (AppShell)
├── core/
│   ├── database/            # AppDatabase, tablas y SyncMetadataDao
│   ├── di/                  # Providers compartidos
│   ├── error/               # Tipos de Failure
│   ├── images/              # Caché de imágenes (PokemonImageCache)
│   ├── l10n/                # Idioma elegido y atajos de traducción
│   ├── network/             # Cliente GraphQL y simulador de API caída
│   ├── sync/                # Política de reintentos
│   └── widgets/             # Widgets compartidos (fundido entre pantallas)
├── l10n/                    # Textos en español e inglés (ARB) y código generado
└── features/
    ├── connectivity/        # Red + comprobación real de la API e indicador
    ├── favorites/           # Repositorio, providers y pestaña de favoritos
    ├── pokemon/
    │   ├── data/            # Fuentes de datos, DTO, consultas, mappers, repositorios y sync
    │   ├── domain/          # Entidades, contratos y casos de uso del catálogo y el detalle
    │   ├── presentation/    # Catálogo, detalle, Pokémon Card, providers y widgets
    │   └── pokemon_providers.dart
    ├── settings/            # Preferencia de tema y pestaña de ajustes
    └── trivia/              # Datos, reglas, partida, pantallas y textos de la trivia
```

Cada funcionalidad dentro de `features/` tiene sus carpetas `data`, `domain` y `presentation`.

## Estrategia Offline-First

- **Fuente de verdad local.** Las pantallas observan streams de Drift. Cuando llegan datos remotos se guardan en la base, y la interfaz se entera porque la base cambió.
- **Sin caché de GraphQL.** El cliente usa `FetchPolicy.noCache`; así no hay dos copias de los datos. La razón está en el [ADR-0001](docs/adr/0001-drift-como-fuente-de-verdad.md).
- **Online-Preferred.** Cuando la API está disponible, la aplicación actualiza el catálogo por su cuenta, al abrirse, cada vez que vuelve la conexión y cada 5 minutos, y guarda lo nuevo en la base. El detalle se vuelve a descargar cada vez que se abre. Lo que se ve viene siempre de la base, pero esa base se mantiene al día con PokeAPI.
- **Sin bloqueos.** La aplicación abre de inmediato y la sincronización corre en segundo plano, sin `await` en el arranque. Lo único que se espera es leer el tema, el idioma y la vista guardados, con un tope de 2 segundos, para no abrir con el tema equivocado.
- **Degradación segura.** Si una descarga falla, se marca el error y los datos guardados se conservan.
- **Sin conexión.** Como la interfaz solo lee de la base, el catálogo, la búsqueda, los filtros, los favoritos, los detalles ya abiertos y la trivia funcionan sin internet, también tras cerrar y reabrir la aplicación.
- **Estados vacíos.** Si no hay datos guardados y no hay conexión, cada pantalla explica qué pasa y qué hacer: el catálogo ofrece «Reintentar», favoritos explica cómo agregar uno y la trivia lleva al catálogo para guardar más Pokémon.
- **Imágenes (PS-08).** El artwork oficial y el sprite de cada Pokémon se guardan en disco la primera vez que se muestran, en una caché propia (`PokemonImageCache`) que comparten todas las pantallas. Admite hasta 3000 archivos: alcanza para los 1025 artworks y los 1025 sprites del catálogo, más las formas. Un artwork pesa unos 135 KB y un sprite, 1 KB, así que el catálogo completo ocupa unos 140 MB. Una imagen que no se usa en 90 días se borra, y si se pasa del límite se borran primero las que llevan más tiempo sin usarse. Si una imagen no está guardada y no hay red, aparece el recurso «Imagen no disponible».

## GraphQL y paginación

- **Servicio:** `https://graphql.pokeapi.co/v1beta2`.
- **Catálogo:** `catalogQuery` pide id, nombre, número, tipos, artwork, sprite, altura, peso, generación y las seis estadísticas base (el DTO las suma para ordenar por total), más el total de Pokémon. Filtra `is_default = true` para traer solo la forma principal de cada especie.
- **Detalle:** `pokemonDetailQuery` trae en una sola consulta las estadísticas, habilidades con su efecto en español e inglés, grupos huevo, formas, la cadena evolutiva con sus disparadores y las formas de cada especie de la cadena, y los movimientos. Los movimientos cambian según el juego, así que antes `versionGroupsQuery` ve qué juegos tienen datos y se usa el más reciente de una lista de preferencia (`movesVersionGroupPreference`).
- **Tabla de tipos:** `typeEfficacyQuery` trae los 18 tipos y los 324 multiplicadores de daño. Se descarga una sola vez, la primera vez que se abre un detalle, porque no cambia.
- **Paginación por offset** en el catálogo, con páginas de 50 (`catalogPageSize`). El servicio admite `limit` y `offset`, y al ordenar por `id` las páginas salen siempre en el mismo orden. El siguiente offset se guarda en `sync_metadata`, para continuar donde se quedó aunque se cierre la aplicación.
- **Timeout:** 10 segundos por consulta.
- **Errores:** se traducen a `NetworkFailure`, `TimeoutFailure`, `ServerFailure` (con sus casos `RateLimitFailure` y `PartialResponseFailure`) o `UnknownFailure`, según corresponda. Los registros que llegan incompletos se descartan al convertir el JSON.

## Estrategia de sincronización

La sincronización es en una sola dirección, de PokeAPI a la base local. El catálogo se descarga por páginas de 50; el detalle, uno por uno al abrirlo.

**Carga inicial (PS-02).** El catálogo completo se descarga **en segundo plano**, página por página, mientras el usuario navega: no hace falta esperar a que termine para usar la app. Cada página pesa unos 18 KB y tarda entre 0,25 y 0,45 s; con una pausa de medio segundo entre páginas (`pageDelay`), los 1025 Pokémon se completan en unos 15 a 20 segundos. El detalle y las imágenes se descargan bajo demanda: el detalle al abrirlo y las imágenes la primera vez que se muestran.

| Evento | Qué hace |
|---|---|
| Abrir la app con la API disponible, o recuperar la conexión | **Actualización en segundo plano:** vuelve a descargar las páginas ya guardadas, sobrescribiendo con lo de PokeAPI, y después descarga las que faltan |
| Cada 5 minutos con la API disponible | La misma actualización en segundo plano (`restoreInterval`) |
| El usuario llega a unas 3 filas del final | Descarga la siguiente página, si la actualización en segundo plano no la está descargando ya |
| Deslizar la lista hacia abajo | Actualización manual: vuelve a pedir la primera página |
| Tocar «Reintentar» | Pide la siguiente página |
| Abrir el detalle de un Pokémon | Descarga su detalle completo y lo guarda encima de lo que había. Mientras baja, se ve lo guardado |

**Cuándo se detiene la actualización en segundo plano:** cuando no quedan páginas, cuando se pierde la conexión con la API, cuando falla una página (queda marcado el error) o cuando se cierra la app. Al volver la conexión empieza de nuevo. Si la app se cerró a mitad de una descarga, al abrirla se marca como fallida y se retoma.

```mermaid
sequenceDiagram
    participant UI as Interfaz
    participant Sync as CatalogSyncCoordinator
    participant API as PokeAPI
    participant DB as Base local

    UI->>Sync: Pedir página
    Sync->>DB: Marcar syncing
    Sync->>API: catalogQuery con offset y limit
    alt Respuesta válida
        API-->>Sync: Página de Pokémon
        Sync->>DB: Guardar página y metadatos en una transacción
        DB-->>UI: El stream emite los datos nuevos
    else Falla o timeout
        API-->>Sync: Error
        Sync->>DB: Marcar error, sin borrar datos
        Sync-->>UI: Failure
    end
```

- **Reintentos (PS-10).** `RetryPolicy` reintenta las fallas pasajeras (timeout y error del servidor) hasta 4 intentos, esperando 1, 2 y 4 segundos. Sin red no reintenta, porque no serviría. Si PokeAPI responde 429, espera lo que indique `Retry-After`, con un tope de 30 segundos.
- **Sin duplicados.** Los registros se identifican por el `id` de PokeAPI y se guardan con `insertOnConflictUpdate`.
- **Sin descargas simultáneas.** Si ya hay una en curso, `_running` devuelve esa misma en lugar de iniciar otra. La actualización en segundo plano espera a que termine la descarga que pidió el usuario antes de hacer la suya, y nunca corren dos actualizaciones a la vez (`_batch`). Lo mismo con el detalle: si se abre dos veces mientras baja, las dos aperturas esperan la misma descarga.
- **Escrituras completas.** Los Pokémon y los metadatos se guardan en la misma transacción; el detalle completo, también. O se guarda todo o no se guarda nada.
- **El avance no retrocede.** Volver a descargar las primeras páginas no reinicia el offset guardado.
- **Sin parpadeo.** Durante toda la actualización en segundo plano el estado queda en `syncing`, y pasa a `success` una sola vez al terminar, así el indicador no cambia en cada página (IND-06).
- **Datos alterados (PS-12).** Cada actualización sobrescribe las filas guardadas con lo de PokeAPI, así que un dato del catálogo modificado en la base vuelve a su valor original al abrir la app, al volver la conexión, cada 5 minutos con la API disponible o al abrir el detalle de ese Pokémon (OF-19, OF-20). En caso de conflicto gana siempre PokeAPI. Los datos del usuario no se tocan.

## Persistencia local

La base es SQLite con Drift, en el archivo `pokedex.sqlite` (esquema versión 4, con 20 tablas). Las tablas del catálogo y del detalle usan los ids de PokeAPI. Las claves foráneas se activan con `PRAGMA foreign_keys = ON` al abrir la base, y todas las de esta lista borran en cascada.

**Catálogo**

| Tabla | Contenido | Clave primaria | Otras restricciones e índices |
|---|---|---|---|
| `pokemon` | id, número, nombre, sprite, artwork, altura, peso, generación, total de estadísticas base, `is_default` y fecha de actualización | `id` | Índices `pokemon_name_idx`, `pokemon_dex_number_idx`, `pokemon_gen_idx` y `pokemon_bst_idx`. `is_default` separa la forma normal de las megas y gigamax, que se guardan como filas aparte con el mismo número |
| `types` | id y nombre | `id` | |
| `pokemon_types` | Tipos de cada Pokémon con su slot | `(pokemon_id, slot)` | Único `(pokemon_id, type_id)`; `slot` solo admite 1 o 2; índice `pokemon_types_type_idx` para el filtro por tipo |
| `type_efficacies` | Multiplicador de daño de cada tipo atacante contra cada tipo defensor (18 × 18) | `(defending_type_id, attacking_type_id)` | `damage_factor` solo admite 0, 50, 100 o 200; dos claves foráneas a `types` |

**Detalle**

| Tabla | Contenido | Clave primaria | Otras restricciones e índices |
|---|---|---|---|
| `stats` | id y nombre de las seis estadísticas | `id` | |
| `pokemon_stats` | Valor base y puntos de esfuerzo de cada Pokémon por estadística | `(pokemon_id, stat_id)` | `base_stat` de 1 a 255; `effort` de 0 a 3 |
| `egg_groups` | id y nombre de los grupos huevo | `id` | |
| `pokemon_egg_groups` | Grupos huevo de cada Pokémon | `(pokemon_id, egg_group_id)` | |
| `abilities` | id, nombre, y nombre y efecto en español e inglés | `id` | |
| `pokemon_abilities` | Habilidades de cada Pokémon con su slot e `is_hidden` | `(pokemon_id, slot)` | Único `(pokemon_id, ability_id)`; `slot` de 1 a 3 |
| `evolution_species` | Especies de cada cadena evolutiva; `evolves_from_id` apunta a la anterior y forma las ramas | `species_id` | Índice `evolution_species_chain_idx`. Sin clave foránea a `pokemon`: la cadena incluye especies que pueden no estar guardadas |
| `evolution_methods` | Disparador de cada evolución: nivel, objeto, objeto equipado, amistad, hora, lugar, movimiento conocido o tipo de movimiento conocido | `id` | Clave foránea a `evolution_species` |
| `moves` | id, nombres, tipo, potencia, precisión, PP y clase de daño | `id` | `type_id` sin clave foránea: el tipo puede no estar guardado |
| `pokemon_moves` | Movimientos de cada Pokémon por método y nivel | `(pokemon_id, method, level, move_id)` | `level` de 0 a 100 (0 para MT, tutor, huevo y al evolucionar) |

**Datos del usuario y metadatos**

| Tabla | Contenido | Clave primaria | Otras restricciones e índices |
|---|---|---|---|
| `favorites` | id del Pokémon y fecha | `pokemon_id` | Sin clave foránea, a propósito |
| `trivia_results` | Una fila por partida: puntaje, aciertos, total de preguntas y fecha | `id` autoincremental | `score` ≥ 0; aciertos entre 0 y el total de preguntas; índice `trivia_results_score_idx` para el ranking |
| `trivia_answers` | Respuesta de cada pregunta de una partida | `(result_id, question_number)` | Clave foránea a `trivia_results`; `pokemon_id` sin clave foránea, a propósito |
| `achievements` | Logros desbloqueados y cuándo | `id` (texto) | Qué logros existen y sus umbrales se definen en el código |
| `preferences` | Ajustes del usuario en pares clave-valor: `theme`, `locale`, `catalog_filter` y `catalog_layout` | `key` | |
| `sync_metadata` | Estado, última sincronización, siguiente offset y total remoto | `resource_key` | |

**Índices y consultas (RNF-REN-03).** El catálogo se consulta con `PokemonLocalDataSource.watchCatalog`, que arma la consulta según el filtro:

| Parte del filtro | Consulta | Índice que usa |
|---|---|---|
| Solo formas principales | `is_default = true` | |
| Búsqueda por nombre | `name LIKE '%texto%'` | Ninguno: un `LIKE` que empieza con `%` recorre la tabla (ver limitaciones) |
| Filtro por generación | `generation_id = ?` | `pokemon_gen_idx` |
| Filtro por tipo | `id IN (SELECT pokemon_id FROM pokemon_types WHERE type_id = ?)` | `pokemon_types_type_idx` |
| Orden por número o nombre | `ORDER BY dex_number` / `ORDER BY name` | `pokemon_dex_number_idx` / `pokemon_name_idx` |
| Orden por total base | `ORDER BY base_stat_total` | `pokemon_bst_idx` |
| Orden por tipo | Por el tipo del slot 1, para no repetir filas de Pokémon con dos tipos | |

Los empates se desempatan por número. Además, cada clave primaria compuesta funciona como índice, y su orden está elegido para la consulta que la usa: `pokemon_moves` filtra por Pokémon y método y devuelve las filas ya ordenadas por nivel; `type_efficacies` busca por tipo defensor para calcular las debilidades.

**Migraciones (PS-10).** `onUpgrade` lleva la base a la versión actual sin tocar los datos guardados; los favoritos se conservan en todos los casos.

- **De la 1 a la 2:** crea las tablas, columnas e índices nuevos. `is_default` entra con valor `true` para que los Pokémon que ya estaban en la base sigan saliendo en el catálogo.
- **De la 2 a la 3:** agrega a `evolution_methods` las columnas `location`, `known_move` y `known_move_type`, para evoluciones como Leafeon (por lugar) o Sylveon (por tipo de movimiento). Solo se aplica a bases que estaban en la versión 2: una base en la versión 1 crea `evolution_methods` en el paso anterior con la definición actual, que ya incluye esas columnas, y agregarlas otra vez fallaría.
- **De la 3 a la 4:** agrega a `pokemon` la columna `base_stat_total`, para ordenar por total base, y los índices `pokemon_bst_idx` y `pokemon_types_type_idx`. La columna se llena en la siguiente actualización del catálogo.

**Datos del usuario (PS-11).** `favorites`, `trivia_answers` y `achievements` no tienen clave foránea hacia el catálogo, y la sincronización nunca escribe en esas tablas ni en `trivia_results` o `preferences`. Así, los datos del usuario no dependen de lo que pase con el catálogo.

## Decisiones de persistencia y sincronización

| Código | Decisión | Dónde está documentada |
|---|---|---|
| PS-01 | Modelo de datos con claves, relaciones e índices | [Persistencia local](#persistencia-local) |
| PS-02 | Catálogo completo en segundo plano al empezar; detalle e imágenes bajo demanda | [Estrategia de sincronización](#estrategia-de-sincronización) y [ADR-0004](docs/adr/0004-detalle-bajo-demanda.md) |
| PS-03 | Los datos se consideran desactualizados en cada apertura, reconexión y cada 5 minutos; el detalle, cada vez que se abre. No se compara por fecha: se vuelve a descargar | [Estrategia Offline-First](#estrategia-offline-first) |
| PS-04 | Automática al abrir, al reconectar y cada 5 minutos; manual al deslizar la lista hacia abajo o con «Reintentar» | [Estrategia de sincronización](#estrategia-de-sincronización) |
| PS-05 | Los ids de PokeAPI identifican cada registro | [Persistencia local](#persistencia-local) |
| PS-06 | `insertOnConflictUpdate` y restricciones únicas | [Estrategia de sincronización](#estrategia-de-sincronización) |
| PS-07 | Offset guardado en `sync_metadata`; una descarga cortada se marca como fallida y se retoma | [Estrategia de sincronización](#estrategia-de-sincronización) |
| PS-08 | Caché de 3000 imágenes, 90 días sin uso | [Estrategia Offline-First](#estrategia-offline-first) |
| PS-09 | `sync_metadata` guarda estado y fecha, y el indicador los muestra | [Gestión de conectividad](#gestión-de-conectividad) |
| PS-10 | Reintentos con espera creciente, error guardado y migraciones | [Estrategia de sincronización](#estrategia-de-sincronización) y [Persistencia local](#persistencia-local) |
| PS-11 | Datos del usuario sin claves foráneas y fuera de la sincronización | [Persistencia local](#persistencia-local) |
| PS-12 | Sobrescritura en cada actualización y al abrir el detalle | [Estrategia de sincronización](#estrategia-de-sincronización) y [ADR-0003](docs/adr/0003-restauracion-por-sobrescritura.md) |

## Inspección de la base de datos

Para ver y modificar la base mientras la app corre se usa la extensión de Drift para Flutter DevTools. Viene dentro del paquete `drift`, así que no hace falta ninguna dependencia nueva, y queda activada para todo el equipo en `devtools_options.yaml`. Solo funciona en modo depuración.

**Cómo abrirla:**

1. Ejecutar la app en modo depuración (`flutter run` o Run/Debug en Android Studio).
2. Abrir DevTools **en el navegador**, con el enlace que aparece en la consola: `The Flutter DevTools debugger and profiler ... is available at: http://127.0.0.1:...`. El panel de DevTools integrado en Android Studio no muestra la extensión.
3. Entrar en la pestaña **drift** y elegir `AppDatabase`. El botón **Validate again** comprueba que el esquema de la base coincide con las tablas del código.
4. Elegir una tabla para ver sus filas. En **Edit Query** se puede escribir SQL.

**Contar registros por entidad (PA-13):**

```sql
SELECT count(*) FROM pokemon
```

**Alterar un dato del catálogo y ver la restauración (PA-16):**

1. En **Edit Query**: `UPDATE pokemon SET name = 'prueba' WHERE id = 1`. La tabla de la extensión muestra el cambio, pero la pantalla de la app no: el SQL de la extensión no pasa por las notificaciones de Drift, así que los streams no se enteran.
2. Para mostrar el dato alterado en la app: desactivar la conexión y reabrir la app. El catálogo muestra «Prueba», leído de la base.
3. Volver a activar la conexión sin cerrar la app. La actualización en segundo plano sobrescribe la fila con lo de PokeAPI y la pantalla vuelve a mostrar «Bulbasaur» sola, porque esa escritura sí pasa por Drift. Los favoritos no cambian.

Sin los pasos 2 y 3 también se restaura: con la API disponible, el catálogo se vuelve a descargar cada 5 minutos, y abrir el detalle de ese Pokémon también lo restaura.

## Simulador de API caída (PA-08)

Para mostrar qué pasa cuando hay red pero PokeAPI no responde, la app trae un simulador que solo funciona en modo depuración. Mientras está encendido, cada consulta a PokeAPI se corta antes de salir con un error 503, también la comprobación de conectividad.

**Cómo usarlo:**

1. Ejecutar la app en modo depuración y abrir la pestaña **Ajustes**.
2. Encender **Simular API caída**. El indicador pasa a **Servicio no disponible** en ese momento.
3. En el catálogo, deslizar la lista hacia abajo para pedir una actualización. Los datos guardados se siguen mostrando.
4. Apagar el interruptor. El indicador vuelve a **En línea** y la actualización en segundo plano se retoma en unos segundos.

**Qué se ve en la consola:** cada consulta bloqueada y la política de reintentos, con 4 intentos y esperas de 1, 2 y 4 segundos:

```text
[Simulador] Consulta bloqueada: API caida simulada
[GraphQL] Catalog <- ServerFailure
[Retry] Catalog offset 0: intento 1 de 4 fallo (ServerFailure). Reintento en 1000 ms
[Retry] Catalog offset 0: intento 2 de 4 fallo (ServerFailure). Reintento en 2000 ms
[Retry] Catalog offset 0: intento 3 de 4 fallo (ServerFailure). Reintento en 4000 ms
```

En una versión de producción el interruptor no aparece y el simulador no hace nada.

## Gestión de conectividad

Se manejan por separado dos cosas: la **disponibilidad del servicio** (`ServiceStatus`) y la **sincronización** (`CatalogSyncStatus`). El indicador las combina.

`ConnectivityRepositoryImpl` comprueba en dos pasos:

1. Con `connectivity_plus` mira si hay red. Si no hay, el estado es `offline`.
2. Si hay red, ejecuta la consulta mínima `{ __typename }`, con un límite de 5 segundos. Si responde, el estado es `online`; si falla o tarda demasiado, `unavailable`.

Para evitar parpadeos, los cambios de red esperan 1,5 segundos antes de evaluarse y no se emiten estados repetidos. Además, se vuelve a comprobar cada 30 segundos. Hay **un solo monitor** compartido: el indicador y el coordinador de sincronización escuchan el mismo, así que cada comprobación se hace una vez. Arranca con el primer oyente y se apaga cuando se va el último.

| Estado del indicador | Cuándo aparece | Segunda línea |
|---|---|---|
| Comprobando conexión | Todavía no se sabe el estado | Última sincronización, si la hay |
| En línea | La API responde | Hora de la última actualización |
| Sincronizando… | La API responde y hay una descarga en curso | «En línea · puedes seguir navegando» |
| Sin conexión | No hay red | «Datos locales · última sync» y la hora |
| Servicio no disponible | Hay red, pero la API no responde | «Datos locales · última sync» y la hora |

El indicador combina ícono y texto, tiene una etiqueta `Semantics` y anuncia los cambios a los lectores de pantalla. Está arriba en la navegación principal y, en forma compacta, en la barra superior del detalle y de la navegación principal en horizontal.

## Detalles de las funcionalidades

**Búsqueda, filtros y orden.** La búsqueda espera 400 ms después de la última tecla antes de consultar, para no hacer una consulta por letra. El filtro y la vista (lista o cuadrícula) se guardan en `preferences` y se recuperan al abrir la app. Si el catálogo todavía no está completo, aparece el aviso «150 de 1025 guardados», porque la búsqueda solo ve lo guardado.

**Detalle.** Las secciones van en este orden: datos (altura, peso, generación y grupos huevo), estadísticas, debilidades, evoluciones, habilidades y movimientos.
- Las formas (megas, gigamax, regionales) aparecen en miniatura al lado de cada especie de la cadena evolutiva, y al tocarlas se abre su detalle.
- Los movimientos se filtran por método (nivel, MT, tutor, huevo) y se ordenan por nivel o por nombre; tocar otra vez el orden elegido lo invierte.
- El botón «Shiny» cambia la imagen por la versión variocolor.

**Trivia.** Reglas en `TriviaRules`:
- 10 preguntas por partida, 4 opciones y 15 segundos por pregunta.
- Un acierto vale 100 puntos más 5 por cada segundo que sobró; un fallo o el tiempo agotado, 0.
- El cronómetro se detiene si se cambia de pestaña o la app pasa a segundo plano, y sigue al volver.
- Hacen falta al menos 20 Pokémon con su imagen guardada. Sin conexión solo se usan los que ya la tienen; con conexión se descargan las que falten.
- Cinco logros: primera partida, 10 partidas, 50 aciertos, 1200 puntos en una partida y partida perfecta.

## Funcionalidades adicionales

- **Pokémon Card:** desde el detalle se genera una tarjeta con el color del tipo, la imagen, las seis estadísticas con el total, altura, peso y habilidad principal, y se comparte como PNG de 1080 × 1512.
- **Animación Hero:** la imagen vuela del catálogo, la cuadrícula o favoritos al detalle.
- **Microinteracciones:** fundido al cambiar de pantalla, de pestaña y entre lista y cuadrícula; el corazón se anima y el teléfono vibra al marcar un favorito. Si el sistema pide menos animaciones, los cambios son inmediatos.
- **Tema claro y oscuro:** según el sistema o el que se elija en Ajustes, con Material Design 3.
- **Español e inglés en toda la aplicación,** incluidos los nombres de tipos, estadísticas, grupos huevo, objetos y métodos de evolución. Las habilidades y los movimientos usan el nombre de PokeAPI en el idioma de la app.
- **Accesibilidad:**
  - etiquetas `Semantics` en botones, imágenes e indicador;
  - contraste de al menos 4.5:1;
  - áreas táctiles de 48 × 48 dp;
  - todo se ve con el texto del sistema al 200 %, sin desbordes.
- **Vista en lista o cuadrícula,** recordada entre sesiones.
- **Carrusel** en el detalle para pasar del artwork oficial al arte en píxeles.
- **Botón para volver al inicio** de la lista y deslizar hacia abajo para actualizar.

## Capturas

Capturas del teléfono de pruebas, en tema oscuro e inglés (ENT-11). Los archivos están en [docs/capturas](docs/capturas).

**Catálogo**

| Lista | Cuadrícula | Filtro por tipo |
|---|---|---|
| <img src="docs/capturas/catalogo-lista.jpg" width="200" alt="Catálogo en lista"> | <img src="docs/capturas/catalogo-cuadricula.jpg" width="200" alt="Catálogo en cuadrícula"> | <img src="docs/capturas/filtros.jpg" width="200" alt="Hoja de filtros con el tipo Fuego"> |

**Detalle, favoritos y Pokémon Card**

| Detalle | Debilidades, evoluciones y formas | Favoritos | Pokémon Card |
|---|---|---|---|
| <img src="docs/capturas/detalle.jpg" width="200" alt="Detalle de Charizard"> | <img src="docs/capturas/detalle-2.jpg" width="200" alt="Debilidades, evoluciones con Mega X, Mega Y y Gigamax, y habilidades de Charizard"> | <img src="docs/capturas/favoritos.jpg" width="200" alt="Pestaña de favoritos"> | <img src="docs/capturas/pokemon-card.jpg" width="200" alt="Pokémon Card de Exeggutor"> |

**Trivia y ajustes**

| Portada | Pregunta respondida | Marcador con logro | Ajustes |
|---|---|---|---|
| <img src="docs/capturas/trivia-portada.jpg" width="200" alt="Portada de la trivia"> | <img src="docs/capturas/trivia-pregunta.jpg" width="200" alt="Pregunta de la trivia respondida"> | <img src="docs/capturas/trivia-marcador.jpg" width="200" alt="Marcador final con un logro desbloqueado"> | <img src="docs/capturas/ajustes.jpg" width="200" alt="Pestaña de ajustes"> |

**Indicador de conectividad en sus cuatro estados**

| Estado | Captura |
|---|---|
| En línea | <img src="docs/capturas/indicador-en-linea.jpg" width="400" alt="Indicador en línea"> |
| Sincronizando | <img src="docs/capturas/indicador-sincronizando.jpg" width="400" alt="Indicador sincronizando"> |
| Sin conexión | <img src="docs/capturas/indicador-sin-conexion.jpg" width="400" alt="Indicador sin conexión"> |
| Servicio no disponible | <img src="docs/capturas/indicador-no-disponible.jpg" width="400" alt="Indicador servicio no disponible"> |

## Limitaciones conocidas

- **Búsqueda sin índice.** `LIKE '%texto%'` no puede usar `pokemon_name_idx`, porque el texto puede estar en cualquier parte del nombre. Con 1025 filas no se nota.
- **Orden por tipo.** Usa solo el tipo principal (slot 1); el segundo tipo no cuenta para el orden.
- **Filtros por región o habilidad** (recomendados) no están implementados; sí los de tipo y generación.
- **Movimientos de un solo juego.** Se muestran los del juego más reciente que tenga datos para ese Pokémon. Las formas gigamax no tienen movimientos en PokeAPI, y la pantalla lo indica.
- **Formas de la cadena.** Un detalle descargado con una versión anterior de la app solo trae las formas de su propia especie; las demás aparecen al volver a abrirlo con conexión.
- **Trivia sin conexión.** Necesita al menos 20 imágenes guardadas: hay que jugar una vez con conexión o recorrer el catálogo antes.
- **iOS** no se ha probado.
- **`sqlite3_flutter_libs`** está marcada como descontinuada; queda pendiente revisar si se puede retirar.

## Decisiones de arquitectura

- [ADR-0001: Drift como fuente de verdad](docs/adr/0001-drift-como-fuente-de-verdad.md)
- [ADR-0002: Riverpod para estado e inyección de dependencias](docs/adr/0002-riverpod-estado-e-inyeccion.md)
- [ADR-0003: Restauración por sobrescritura](docs/adr/0003-restauracion-por-sobrescritura.md)
- [ADR-0004: Catálogo completo y detalle bajo demanda](docs/adr/0004-detalle-bajo-demanda.md)

## Uso de inteligencia artificial

Durante el desarrollo se usó Claude (Anthropic) como apoyo para diseñar y escribir el frontend, explicar código, revisar cambios, y generar este README, los ADR y las descripciones de los pull requests. Ambos integrantes revisamos lo generado y somos responsables de todo el código entregado.
