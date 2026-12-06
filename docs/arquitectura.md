# Arquitectura de la Pokédex

Este documento describe cómo está construida la aplicación en la entrega final.

**La idea central es Offline-First:** la interfaz **nunca** usa una respuesta de la red. Siempre lee de la base de datos local (Drift), y la red solo sirve para mantener esa base actualizada. Por eso, todo lo que se muestra con conexión también se ve sin ella.

## Índice

1. [Contexto del sistema](#1-contexto-del-sistema)
2. [Capas y regla de dependencias](#2-capas-y-regla-de-dependencias)
3. [Organización por funcionalidades](#3-organización-por-funcionalidades)
4. [Componentes de cada capa](#4-componentes-de-cada-capa)
5. [Inyección de dependencias](#5-inyección-de-dependencias)
6. [Recorrido de un Pokémon hasta la pantalla](#6-recorrido-de-un-pokémon-hasta-la-pantalla)
7. [Sincronización del catálogo](#7-sincronización-del-catálogo)
8. [Detalle bajo demanda](#8-detalle-bajo-demanda)
9. [Conectividad e indicador](#9-conectividad-e-indicador)
10. [Estado de la pantalla del catálogo](#10-estado-de-la-pantalla-del-catálogo)
11. [Búsqueda, filtros y orden](#11-búsqueda-filtros-y-orden)
12. [Favoritos](#12-favoritos)
13. [Trivia](#13-trivia)
14. [Preferencias y arranque](#14-preferencias-y-arranque)
15. [Modelo de datos local](#15-modelo-de-datos-local)
16. [Modelo de errores y reintentos](#16-modelo-de-errores-y-reintentos)
17. [Decisiones y límites](#17-decisiones-y-límites)

---

## 1. Contexto del sistema

La aplicación tiene un solo usuario y dos sistemas externos: PokeAPI, de donde salen los datos, y el servidor de imágenes de PokeAPI en GitHub, de donde salen el artwork y los sprites. Todo lo que el usuario ve sale del almacenamiento del teléfono.

```mermaid
flowchart LR
    User(["Usuario<br/>Entrenador que consulta la Pokédex"])
    subgraph Phone["Teléfono Android"]
        App["Pokédex Flutter<br/>Catálogo, detalle, favoritos, trivia y ajustes"]
        DB[("pokedex.sqlite<br/>Drift")]
        Cache[("Caché de imágenes<br/>flutter_cache_manager")]
    end
    API["PokeAPI GraphQL<br/>graphql.pokeapi.co/v1beta2"]
    Sprites["Imágenes de PokeAPI<br/>raw.githubusercontent.com"]
    Share["Menú de compartir<br/>del sistema"]

    User -- "usa" --> App
    App -- "lee y escribe" --> DB
    App -- "lee y guarda" --> Cache
    App -- "consultas GraphQL por HTTPS" --> API
    App -- "descarga artwork y sprites" --> Sprites
    App -- "comparte la Pokémon Card" --> Share
```

Sin conexión, las flechas hacia PokeAPI y las imágenes se cortan, pero la aplicación sigue funcionando con lo que hay en la base y en la caché.

## 2. Capas y regla de dependencias

El código sigue Clean Architecture con tres capas. **Las dependencias apuntan hacia el dominio**: el dominio no conoce a nadie, y las otras dos capas dependen de él.

| Capa | Responsabilidad | Restricción |
|---|---|---|
| **Presentation** | Páginas, widgets y estado de pantalla (providers de Riverpod) | No usa GraphQL ni Drift |
| **Domain** | Entidades, contratos de repositorio, reglas y casos de uso | No depende de Flutter, GraphQL ni Drift |
| **Data** | Implementa los contratos: fuentes de datos, DTO, mapeadores, sincronización y repositorios | Es la única capa que habla con PokeAPI, con la base local y con la caché de imágenes; traduce los errores técnicos a `Failure` |

```mermaid
flowchart TB
    subgraph P["Presentation"]
        Pages["AppShell · CatalogPage · PokemonDetailPage · PokemonCardPage<br/>FavoritesPage · TriviaPage · SettingsPage"]
        State["catalogProvider · catalogFilterProvider · fullDetailProvider<br/>favoriteIdsProvider · triviaGameProvider · themePreferenceProvider<br/>localeProvider · serviceStatusProvider"]
    end
    subgraph D["Domain"]
        Entities["Pokemon · PokemonDetail · TypeChart · CatalogFilter<br/>TriviaGame · TriviaRules · ThemePreference · ServiceStatus"]
        Contracts["PokemonRepository · PokemonDetailRepository<br/>FavoritesRepository · TriviaRepository<br/>SettingsRepository · ConnectivityRepository"]
        UseCases["Casos de uso del catálogo, el detalle y la trivia"]
    end
    subgraph DA["Data"]
        Repos["Implementaciones de los repositorios"]
        Sync["CatalogSyncCoordinator · RetryPolicy"]
        Mappers["PokemonMapper · PokemonDetailMapper · DTO"]
        Local["Fuentes de datos locales<br/>(catálogo, detalle, favoritos, trivia, preferencias)"]
        Remote["PokemonRemoteDataSource"]
        Images["TriviaImageSource · PokemonImageCache"]
        Conn["ConnectivityRepositoryImpl"]
    end
    DB[("SQLite con Drift<br/>pokedex.sqlite")]
    API["PokeAPI GraphQL"]

    Pages --> State
    State --> UseCases
    State --> Contracts
    UseCases --> Contracts
    Contracts --> Entities
    Repos -. implementan .-> Contracts
    Conn -. implementa .-> Contracts
    Repos --> Local
    Repos --> Sync
    Repos --> Remote
    Repos --> Mappers
    Repos --> Images
    Sync --> Remote
    Sync --> Local
    Sync --> Conn
    Local --> DB
    Remote --> API
    Conn --> API
```

Las flechas punteadas significan "implementa el contrato". Ninguna flecha sale de Domain hacia afuera.

## 3. Organización por funcionalidades

El código se agrupa **por funcionalidad** y, dentro de cada una, por capa. Lo que comparten varias funcionalidades va en `core/`.

```text
lib/
├── main.dart                  # Precarga tema, idioma y vista, y arranca PokedexApp
├── app/                       # MaterialApp, tema, AppShell (cabecera, indicador, pestañas)
├── core/
│   ├── database/              # AppDatabase, tablas y SyncMetadataDao
│   ├── di/                    # Providers compartidos
│   ├── error/                 # Failure
│   ├── images/                # PokemonImageCache
│   ├── l10n/                  # Idioma elegido (localeProvider) y atajos de traducción
│   ├── network/               # Cliente GraphQL y simulador de API caída
│   ├── sync/                  # RetryPolicy
│   └── widgets/               # FadeOnChange
├── l10n/                      # ARB en español e inglés y código generado
└── features/
    ├── connectivity/          # ¿Se puede llegar a PokeAPI? + indicador
    ├── favorites/             # Repositorio, providers y pestaña
    ├── pokemon/               # Catálogo, filtros, detalle y Pokémon Card
    ├── settings/              # Preferencia de tema y pestaña de ajustes
    └── trivia/                # Datos, reglas, partida, pantallas y textos
```

Cada carpeta de `features/` tiene `data`, `domain` y `presentation`, y un archivo `*_providers.dart` con sus dependencias.

## 4. Componentes de cada capa

### Presentation

| Componente | Qué hace |
|---|---|
| `AppShell` | Marco de las pantallas principales: cabecera, indicador y cuatro pestañas (Catálogo, Favoritos, Trivia, Ajustes) en un `IndexedStack`, que las mantiene vivas para no perder el scroll. También pausa el cronómetro de la trivia al salir de su pestaña |
| `CatalogPage` | Barra de búsqueda, filtros y orden; lista o cuadrícula; estados de carga, vacío y error; pide la siguiente página cerca del final |
| `PokemonDetailPage` | Muestra lo guardado mientras descarga el detalle. Secciones: datos, estadísticas, debilidades, evoluciones con formas, habilidades y movimientos |
| `PokemonCardPage` | Genera la Pokémon Card como PNG y la comparte |
| `FavoritesPage` | Lista de favoritos con su estado vacío |
| `TriviaPage` | Portada, pregunta, marcador o aviso de pocos Pokémon, según el estado de `triviaGameProvider` |
| `SettingsPage` | Tema, idioma y, en depuración, el simulador de API caída |
| `ConnectivityIndicator` | Combina el estado de la red con el de la sincronización y lo muestra con ícono, texto y hora |

### Domain

| Componente | Qué hace |
|---|---|
| `Pokemon`, `PokemonType` | Entidades del catálogo |
| `PokemonDetail` y sus partes | Estadísticas, habilidades, movimientos, formas y cadena evolutiva |
| `TypeChart`, `TypeMatchups` | Calculan las debilidades y resistencias a partir de la tabla de tipos |
| `CatalogFilter`, `CatalogSort`, `CatalogLayout` | Lo que eligió el usuario en la barra del catálogo |
| `TriviaRules` | Reglas de la trivia: preguntas, tiempo, puntos, umbral y logros |
| `CatalogSyncStatus`, `ServiceStatus` | Estado de la sincronización y del servicio |
| Contratos | Seis repositorios: qué se puede pedir, sin decir cómo |
| Casos de uso | Una clase por acción, con un método `call()` |

### Data

| Componente | Qué hace |
|---|---|
| `PokemonRemoteDataSource` | Único lugar que usa GraphQL: catálogo, detalle y tabla de tipos |
| `PokemonLocalDataSource` | Lee y escribe el catálogo; arma la consulta con el filtro |
| `PokemonDetailLocalDataSource` | Guarda el detalle completo en una transacción y lo emite con un stream |
| `CatalogPreferencesLocalDataSource` | Guarda el filtro y la vista del catálogo en `preferences` |
| `FavoritesLocalDataSource` | Marca y desmarca favoritos |
| `TriviaLocalDataSource` | Candidatos para la trivia, partidas, ranking y logros |
| `TriviaImageSource` | Mira si una imagen ya está en la caché o la descarga |
| `CatalogSyncCoordinator` | Decide cuándo descargar el catálogo, evita descargas simultáneas y guarda cada página con sus metadatos |
| `RetryPolicy` | Reintenta las fallas pasajeras con espera creciente |
| `ConnectivityRepositoryImpl` | Un solo monitor que combina `connectivity_plus` con una consulta mínima a la API |

## 5. Inyección de dependencias

Las dependencias se crean y se conectan con **providers de Riverpod**. Ninguna clase crea sus propias dependencias: las recibe por el constructor. Así se pueden reemplazar en las pruebas con `overrides`.

```mermaid
flowchart LR
    subgraph core["core/di/core_providers.dart"]
        dbP["databaseProvider<br/>(una sola AppDatabase)"]
        gqlP["graphqlClientProvider"]
        connP["connectivityRepositoryProvider"]
        statusP["serviceStatusProvider"]
    end
    subgraph pk["pokemon_providers.dart"]
        remoteP["pokemonRemoteDataSourceProvider"]
        syncP["catalogSyncCoordinatorProvider"]
        repoP["pokemonRepositoryProvider"]
        detailP["pokemonDetailRepositoryProvider"]
    end
    subgraph fav["favorites_providers.dart"]
        favP["favoritesRepositoryProvider"]
    end
    subgraph trv["trivia_providers.dart"]
        trvP["triviaRepositoryProvider"]
        trvUC["startTriviaGameProvider<br/>finishTriviaGameProvider"]
    end
    subgraph set["settings_providers.dart y locale_provider.dart"]
        setP["settingsRepositoryProvider"]
        locP["localeProvider"]
    end

    gqlP --> connP --> statusP
    gqlP --> remoteP
    dbP --> syncP
    remoteP --> syncP
    connP --> syncP
    dbP --> repoP
    syncP --> repoP
    remoteP --> detailP
    dbP --> detailP
    dbP --> favP
    dbP --> trvP
    trvP --> trvUC
    dbP --> setP
    dbP --> locP
```

- `databaseProvider` crea **una sola** base y la cierra con `ref.onDispose`. Si hubiera dos conexiones al mismo archivo, una no se enteraría de los cambios de la otra.
- Los providers de repositorios devuelven el **contrato**, no la implementación. Quien los usa no sabe de dónde salen los datos.
- `catalogSyncCoordinatorProvider` cierra su suscripción a la conectividad con `ref.onDispose`.

## 6. Recorrido de un Pokémon hasta la pantalla

Es la pregunta típica de la defensa: **"¿por dónde pasa un Pokémon desde PokeAPI hasta la pantalla?"**

```mermaid
sequenceDiagram
    participant API as PokeAPI
    participant R as PokemonRemoteDataSource
    participant S as CatalogSyncCoordinator
    participant M as PokemonMapper
    participant L as PokemonLocalDataSource
    participant DB as Drift
    participant Repo as PokemonRepositoryImpl
    participant C as catalogProvider
    participant UI as CatalogPage

    S->>R: fetchPage(offset, 50)
    R->>API: catalogQuery
    API-->>R: JSON
    R-->>S: CatalogPageDto
    S->>M: toRows(dto)
    M-->>S: PokemonWithTypes
    S->>L: upsertPage(filas), dentro de una transacción
    L->>DB: insertOnConflictUpdate
    DB-->>L: el stream de watchCatalog emite
    L-->>Repo: List PokemonWithTypes
    Repo->>M: toEntity(filas)
    Repo-->>C: List Pokemon
    C-->>UI: CatalogData
```

Lo importante: **la respuesta de la red termina en la base de datos**. La pantalla se entera porque la base cambió (el stream emite), no porque llegó una respuesta. Por eso funciona igual con y sin conexión.

## 7. Sincronización del catálogo

La sincronización va en una sola dirección: de PokeAPI a la base local. El catálogo se descarga **por páginas de 50**, con paginación por offset; el siguiente offset se guarda en `sync_metadata`, así que se retoma donde quedó aunque se cierre la app.

### Cuándo se descarga

| Evento | Qué hace |
|---|---|
| Al abrir la app | Si `sync_metadata` quedó en `syncing` (la app se cerró a mitad de una descarga), lo marca como `error`. Luego empieza a escuchar la conectividad |
| La API está disponible al abrir, o vuelve a responder | **Actualización en segundo plano** (Online-Preferred): vuelve a descargar las páginas ya guardadas y después las que faltan |
| Cada 5 minutos con la API disponible | La misma actualización (`restoreInterval`) |
| El usuario llega a unas 3 filas del final | Descarga la siguiente página |
| Deslizar la lista hacia abajo | Actualización manual: vuelve a pedir la primera página, sin hacer retroceder el offset |
| Botón Reintentar | Pide la siguiente página |

### Actualización en segundo plano (Online-Preferred)

Con la API disponible, la app prioriza traer datos actualizados, sin bloquear la navegación. La pantalla sigue leyendo solo de la base.

```mermaid
flowchart TD
    A["La API está disponible<br/>(al abrir, al reconectar o cada 5 min)"] --> B{"¿Ya hay una<br/>actualización (_batch)?"}
    B -- Sí --> C["Anota que al terminar<br/>hay que hacer otra"]
    B -- No --> D["Lee cuántos hay guardados<br/>(next_offset)"]
    D --> E{"¿Sigue la API<br/>y la app abierta?"}
    E -- No --> Z["Marca success con lo guardado"]
    E -- Sí --> F{"¿Quedan páginas<br/>guardadas por revisar?"}
    F -- Sí --> G["Vuelve a descargar esa página<br/>y sobrescribe"]
    F -- No --> H{"¿Faltan páginas<br/>por descargar?"}
    H -- Sí --> I["Descarga la siguiente"]
    H -- No --> Z
    G --> P["Pausa de 500 ms"]
    I --> P
    P --> E
    G -. falla tras los reintentos .-> X["Marca error y se detiene<br/>(se reintenta al reconectar)"]
    I -. falla tras los reintentos .-> X
```

- Durante toda la tanda el estado queda en `syncing` (`markSuccess(keepSyncing: true)`) y pasa a `success` una sola vez al final: el indicador no parpadea entre páginas (IND-06).
- Si el usuario ya está bajando una página con el scroll, la tanda espera a que termine y luego hace la suya (`_exclusive`).
- Como sobrescribe lo guardado con lo de PokeAPI, un dato del catálogo alterado en la base se restaura al abrir la app, al volver la conexión y cada 5 minutos (OF-19, OF-20). La decisión está en el [ADR-0003](adr/0003-restauracion-por-sobrescritura.md).
- El catálogo completo son 21 páginas de unos 18 KB; con la pausa, la tanda dura unos 15 a 20 segundos.

### Qué pasa en cada descarga

```mermaid
flowchart TD
    A["syncNextPage o refresh"] --> B{"¿Ya hay una descarga<br/>en curso (_running)?"}
    B -- Sí --> C["Devuelve esa misma<br/>(sin duplicar)"]
    B -- No --> D["markSyncing"]
    D --> E["RetryPolicy: fetchPage(offset, 50)<br/>hasta 4 intentos"]
    E -- Error --> F["markFailed<br/>(no se borra nada)"]
    F --> G["Lanza el Failure"]
    E -- OK --> H["Mapper: DTO a filas"]
    H --> I["Transacción:<br/>upsertPage + markSuccess"]
    I --> J["Drift emite el cambio<br/>y la pantalla se actualiza"]
```

| Garantía | Cómo se logra |
|---|---|
| Sin duplicados | Los registros se identifican por el `id` de PokeAPI y se guardan con `insertOnConflictUpdate` |
| Sin descargas simultáneas | `_running` guarda la descarga en curso y las demás llamadas reciben esa misma |
| Sin datos a medias | La página y sus metadatos se guardan en la misma transacción |
| Sin perder datos al fallar | Un error solo marca `error` en `sync_metadata`; las filas guardadas no se tocan |
| El avance no retrocede | El siguiente offset es el mayor entre el guardado y el nuevo |

## 8. Detalle bajo demanda

El catálogo se descarga completo, pero el detalle no: cada Pokémon se descarga la primera vez que se abre, y se vuelve a descargar cada vez que se abre de nuevo. La razón está en el [ADR-0004](adr/0004-detalle-bajo-demanda.md).

```mermaid
sequenceDiagram
    participant UI as PokemonDetailPage
    participant DL as detailDownloadProvider
    participant Repo as PokemonDetailRepositoryImpl
    participant API as PokeAPI
    participant L as PokemonDetailLocalDataSource
    participant FD as fullDetailProvider

    UI->>FD: watch (lee lo guardado)
    FD-->>UI: detalle guardado, o vacío
    UI->>DL: abre la página (autoDispose)
    DL->>Repo: loadDetail(id)
    Repo->>API: versionGroupsQuery y pokemonDetailQuery (con RetryPolicy)
    API-->>Repo: PokemonDetailDto
    Repo->>L: saveDetail(filas), en una transacción
    L-->>FD: el stream emite el detalle nuevo
    FD-->>UI: detalle actualizado
    opt La tabla de tipos no está guardada
        Repo->>API: typeEfficacyQuery
        Repo->>L: saveTypeChart (18 tipos y 324 filas)
    end
```

- **Mientras baja, se ve lo guardado.** Si no hay conexión, se queda lo guardado y aparece un aviso con «Reintentar».
- **Una sola descarga por Pokémon.** Si se abre dos veces mientras baja, las dos aperturas esperan la misma (`_loading`).
- **Transacción completa.** `saveDetail` guarda el Pokémon, sus formas, estadísticas, habilidades, grupos huevo, movimientos y la cadena evolutiva juntos. Si algo falla, no queda nada a medias.
- **Formas de toda la cadena.** La consulta pide las formas de cada especie de la cadena y se guardan como filas de `pokemon` con `is_default = false` y el número de su especie. Así, desde Bulbasaur se ven la Mega y la Gigamax de Venusaur.
- **Restauración al abrir (OF-20).** Como `detailDownloadProvider` es `autoDispose`, cada apertura descarga de nuevo y sobrescribe; un dato alterado de ese Pokémon vuelve a su valor de PokeAPI.

## 9. Conectividad e indicador

Se manejan por separado **dos dimensiones**, como pide el enunciado: la disponibilidad del servicio (`ServiceStatus`) y la sincronización (`SyncState`). El indicador las combina.

### Disponibilidad del servicio

`ConnectivityRepositoryImpl` comprueba en dos pasos:

1. Con `connectivity_plus` mira si hay red. Si no hay, el estado es `offline`.
2. Si hay red, envía la consulta mínima `{ __typename }` con un límite de 5 segundos. Si responde, el estado es `online`; si falla o tarda, `unavailable`.

```mermaid
stateDiagram-v2
    [*] --> checking
    checking --> online: la API responde
    checking --> offline: no hay red
    checking --> unavailable: hay red, la API no responde
    online --> offline: se pierde la red
    online --> unavailable: la API deja de responder
    offline --> online: vuelve la red y la API responde
    unavailable --> online: la API vuelve a responder
```

Para no parpadear (IND-06), un cambio de red espera 1,5 segundos antes de evaluarse y no se emiten estados repetidos. Además, se vuelve a comprobar cada 30 segundos.

**Un solo monitor.** El indicador y el coordinador de sincronización escuchan el mismo monitor, así que cada comprobación se hace una vez. El monitor arranca con el primer oyente, se apaga cuando se va el último, y le entrega el último estado al que llega tarde.

### Lo que muestra el indicador

| Estado | Cuándo | Segunda línea |
|---|---|---|
| Comprobando conexión | Todavía no se sabe | La última sincronización, si la hay |
| En línea | `online` | "Datos actualizados" con la hora |
| Sincronizando… | `online` y la sincronización en `syncing` | "En línea · puedes seguir navegando", con barra de progreso |
| Sin conexión | `offline` | "Datos locales · última sync" con la hora |
| Servicio no disponible | `unavailable` | "Datos locales · última sync" con la hora |

El indicador combina ícono y texto, tiene una etiqueta `Semantics` que anuncia los cambios (IND-05) y cambia con un fundido. En el detalle y en horizontal aparece en forma compacta, en la barra superior.

## 10. Estado de la pantalla del catálogo

`buildCatalogState` es una **función pura**: recibe los datos guardados, la sincronización, la conexión y el estado de las acciones, y devuelve uno de los cuatro estados sellados de `CatalogState`. Revisa los casos **en este orden**:

```mermaid
flowchart TD
    A{"¿Ya se leyó<br/>la base local?"} -- No --> L1["CatalogLoading<br/>(o CatalogError si la lectura falló)"]
    A -- Sí --> B{"¿Hay Pokémon<br/>guardados?"}
    B -- Sí --> DATA["CatalogData<br/>(se muestran aunque no haya red)"]
    B -- No --> C{"¿Sin red?"}
    C -- Sí --> EMPTY1["CatalogEmpty<br/>Sin conexión"]
    C -- No --> D{"¿La última<br/>sincronización falló?"}
    D -- Sí --> ERR1["CatalogError<br/>con su Failure"]
    D -- No --> E{"¿Terminó bien<br/>sin traer nada?"}
    E -- Sí --> EMPTY2["CatalogEmpty<br/>No hay Pokémon"]
    E -- No --> F{"¿API caída?"}
    F -- Sí --> ERR2["CatalogError<br/>ServerFailure"]
    F -- No --> L2["CatalogLoading<br/>(comprobando o descargando)"]
```

Como `CatalogState` es una clase sellada, `CatalogPage` usa un `switch` sin caso por defecto: si mañana se agrega un estado, el código no compila hasta decidir cómo mostrarlo. Cuando hay un filtro y no sale nada, se muestra «Sin resultados» con un botón para quitar los filtros, en vez del estado vacío.

## 11. Búsqueda, filtros y orden

Todo funciona sin conexión, porque la consulta se hace en la base local.

```mermaid
flowchart LR
    Bar["CatalogToolbar<br/>y hoja de filtros"] --> F["catalogFilterProvider<br/>(lo que se ve en la barra)"]
    F -- "filtros y orden: al momento<br/>búsqueda: 400 ms después" --> A["appliedCatalogFilterProvider"]
    A --> Q["catalogPokemonProvider"]
    Q --> W["watchCatalog(filtro)<br/>consulta de Drift"]
    W --> DB[("pokemon y pokemon_types")]
    A -- "guarda" --> Pref[("preferences<br/>catalog_filter")]
    Pref -. "al abrir la app" .-> F
```

- **Dos filtros.** `catalogFilterProvider` cambia con cada letra, para que la barra responda al momento. `appliedCatalogFilterProvider` es el que llega a la consulta: espera 400 ms después de la última letra, así escribir «pikachu» hace una consulta y no siete.
- **La consulta.** `watchCatalog` arma el SQL según el filtro: `LIKE` para el nombre, `generation_id` para la generación, una subconsulta sobre `pokemon_types` para el tipo, y el `ORDER BY` elegido con desempate por número. La tabla de índices está en el README.
- **Recordado entre sesiones.** El filtro aplicado se guarda en `preferences`. Si el filtro guardado llega después de que el usuario ya cambió algo, no lo pisa.
- **Aviso de catálogo incompleto.** Si no están los 1025, la barra muestra cuántos hay guardados (`catalogSavedCountProvider`), porque la búsqueda solo ve lo guardado.

## 12. Favoritos

```mermaid
flowchart LR
    Heart["FavoriteButton<br/>(catálogo, cuadrícula o detalle)"] --> T["favoriteToggleProvider"]
    T --> R["FavoritesRepository.toggleFavorite"]
    R --> DB[("favorites")]
    DB -- "stream" --> Ids["favoriteIdsProvider"]
    DB -- "stream" --> List["favoritesListProvider"]
    Ids --> IsFav["isFavoriteProvider(id)"]
    IsFav --> Heart
    List --> Tab["FavoritesPage"]
```

- **Sin estado a mano.** Al tocar el corazón solo se escribe en la base. Drift avisa a los streams, y el corazón se actualiza solo en el catálogo, el detalle y la pestaña Favoritos (RF-FAV-04).
- **Solo se redibuja lo necesario.** `isFavoriteProvider` usa `select`: al marcar un Pokémon, solo se reconstruye su corazón, no toda la lista.
- **Sin conexión.** La pestaña cruza `favorites` con el catálogo guardado, así que muestra los favoritos con su imagen y sus tipos sin red.
- **Datos del usuario (PS-11).** `favorites` no tiene clave foránea al catálogo y la sincronización no la toca.

## 13. Trivia

### Partida

`TriviaGameNotifier` es el árbitro: lleva la pregunta actual, el cronómetro, los puntos y el final. La pantalla solo dibuja el estado y le pasa los toques.

```mermaid
stateDiagram-v2
    [*] --> TriviaIdle
    TriviaIdle --> TriviaPreparing: Jugar
    TriviaPreparing --> TriviaPlaying: hay 20 Pokémon con imagen
    TriviaPreparing --> TriviaNotEnough: faltan imágenes
    TriviaNotEnough --> TriviaIdle: volver o ir al catálogo
    TriviaPlaying --> TriviaPlaying: responder o se acaba el tiempo, siguiente pregunta
    TriviaPlaying --> TriviaFinished: después de la pregunta 10
    TriviaPlaying --> TriviaIdle: atrás (abandona sin guardar)
    TriviaFinished --> TriviaPreparing: jugar otra vez
    TriviaFinished --> TriviaIdle: volver a la portada
```

- **Reglas** en `TriviaRules`: 10 preguntas, 4 opciones, 15 segundos por pregunta, 100 puntos por acierto más 5 por segundo sobrante, umbral de 20 Pokémon y cinco logros.
- **Cronómetro.** Un `Timer.periodic` resta un segundo a `secondsLeft`; en 0, la pregunta cuenta como fallo. `AppShell` llama a `pause()` al salir de la pestaña o al pasar la app a segundo plano, y a `resume()` al volver. Como el tiempo que queda está en el estado, reanudar solo crea otro `Timer`.
- **Final.** `FinishTriviaGame` lee los totales, guarda la partida, vuelve a leer los totales y desbloquea los logros nuevos. El marcador muestra si fue récord y qué logros se ganaron.

### Imágenes sin conexión

```mermaid
flowchart TD
    A["start()"] --> B["Candidatos: Pokémon del catálogo<br/>con artwork, en orden al azar"]
    B --> C{"¿La imagen ya está<br/>en la caché?"}
    C -- Sí --> D["Al mazo (sirve sin red)"]
    C -- No --> E["Queda para después"]
    D --> F{"¿Hay 40 en el mazo?"}
    F -- No --> C
    F -- Sí --> H
    E --> G["Intentar descargar las que faltan<br/>hasta tener 20; el primer fallo corta"]
    G --> H{"¿Hay al menos 20?"}
    H -- Sí --> P["Armar las 10 preguntas"]
    H -- No --> N["TriviaNotEnough"]
```

La trivia no guarda imágenes aparte: usa la misma caché que el catálogo (`PokemonImageCache`). Recorrer el catálogo con conexión o jugar una vez con conexión deja las imágenes listas para jugar sin red. La portada escucha `triviaPlayableCountProvider` y muestra el aviso de entrada si el catálogo no llega al mínimo (PA-15).

## 14. Preferencias y arranque

Todas las preferencias son filas de la tabla `preferences`, que es clave-valor, así que agregar una no necesita migración.

| Clave | Qué guarda | Quién la escribe y la lee |
|---|---|---|
| `theme` | Sistema, claro u oscuro | `SettingsLocalDataSource` → `themePreferenceProvider` |
| `locale` | Sistema, español o inglés | `LocaleLocalDataSource` → `localeProvider` |
| `catalog_filter` | Búsqueda, tipo, generación y orden | `CatalogPreferencesLocalDataSource` → `catalogFilterProvider` |
| `catalog_layout` | Lista o cuadrícula | `CatalogPreferencesLocalDataSource` → `catalogLayoutProvider` |

**Arranque sin parpadeo.** `main.dart` crea un `ProviderContainer` y espera a que se lean el tema, el idioma y la vista, con un tope de 2 segundos, antes de dibujar la app. Sin esa espera, la app abría un instante en el tema del sistema y después cambiaba. Todo lo demás (catálogo, sincronización, conectividad) arranca después, sin `await`.

**Idiomas.** Los textos están en `lib/l10n/app_es.arb` y `app_en.arb`, y Flutter genera `AppLocalizations`. Las pantallas los leen con `context.texts`. La trivia tiene su propio `TriviaTexts`, que sigue el idioma de la app.

## 15. Modelo de datos local

SQLite con Drift, archivo `pokedex.sqlite`, esquema versión 4, con 20 tablas. Las claves foráneas se activan con `PRAGMA foreign_keys = ON` al abrir la base.

```mermaid
erDiagram
    pokemon ||--o{ pokemon_types : "tiene"
    types ||--o{ pokemon_types : "clasifica"
    types ||--o{ type_efficacies : "ataca"
    types ||--o{ type_efficacies : "defiende"
    pokemon ||--o{ pokemon_stats : "tiene"
    stats ||--o{ pokemon_stats : "mide"
    pokemon ||--o{ pokemon_abilities : "tiene"
    abilities ||--o{ pokemon_abilities : "es"
    pokemon ||--o{ pokemon_egg_groups : "pertenece"
    egg_groups ||--o{ pokemon_egg_groups : "agrupa"
    pokemon ||--o{ pokemon_moves : "aprende"
    moves ||--o{ pokemon_moves : "es"
    evolution_species ||--o{ evolution_methods : "evoluciona con"
    trivia_results ||--o{ trivia_answers : "tiene"

    pokemon {
        int id PK "id de PokeAPI"
        int dex_number "indice; las formas comparten numero"
        string name "indice"
        string sprite_url
        string artwork_url
        int height
        int weight
        int generation_id "indice"
        int base_stat_total "indice"
        bool is_default
        datetime updated_at
    }
    types {
        int id PK
        string name
    }
    pokemon_types {
        int pokemon_id PK
        int slot PK "1 o 2"
        int type_id FK "indice"
    }
    type_efficacies {
        int defending_type_id PK
        int attacking_type_id PK
        int damage_factor "0, 50, 100 o 200"
    }
    stats {
        int id PK
        string name
    }
    pokemon_stats {
        int pokemon_id PK
        int stat_id PK
        int base_stat "1 a 255"
        int effort "0 a 3"
    }
    abilities {
        int id PK
        string name
        string name_es
        string name_en
        string effect_es
        string effect_en
    }
    pokemon_abilities {
        int pokemon_id PK
        int slot PK "1 a 3"
        int ability_id FK
        bool is_hidden
    }
    egg_groups {
        int id PK
        string name
    }
    pokemon_egg_groups {
        int pokemon_id PK
        int egg_group_id PK
    }
    moves {
        int id PK
        string name
        string name_es
        string name_en
        int type_id "sin FK"
        int power
        int accuracy
        int pp
        string damage_class
    }
    pokemon_moves {
        int pokemon_id PK
        string method PK
        int level PK "0 a 100"
        int move_id PK
    }
    evolution_species {
        int species_id PK
        int chain_id "indice"
        int evolves_from_id
        string name
    }
    evolution_methods {
        int id PK
        int species_id FK
        string trigger
        int min_level
        string item
        string held_item
        int min_happiness
        string time_of_day
        string location
        string known_move
        string known_move_type
    }
    favorites {
        int pokemon_id PK "sin FK a proposito"
        datetime created_at
    }
    trivia_results {
        int id PK "autoincremental"
        int score "indice"
        int correct_answers
        int total_questions
        datetime played_at
    }
    trivia_answers {
        int result_id PK
        int question_number PK
        int pokemon_id "sin FK a proposito"
        bool correct
    }
    achievements {
        string id PK
        datetime unlocked_at
    }
    preferences {
        string key PK
        string value
    }
    sync_metadata {
        string resource_key PK "catalog"
        datetime last_success_at
        string status "idle, syncing, success, error"
        int next_offset
        int total_remote
    }
```

El diagrama muestra las columnas principales; la lista completa de restricciones e índices está en el README, sección «Persistencia local».

- **Las formas son filas de `pokemon`.** Una mega o una gigamax tiene su propio `id`, `is_default = false` y el mismo `dex_number` que su especie. El catálogo filtra `is_default = true`.
- **Claves primarias compuestas como índice.** `pokemon_moves` tiene la clave en el orden `(pokemon_id, method, level, move_id)`: filtrar por Pokémon y método devuelve las filas ya ordenadas por nivel.
- **Sin clave foránea a propósito.** `evolution_species` no apunta a `pokemon` (la cadena incluye especies que pueden no estar guardadas), `moves.type_id` tampoco, y los datos del usuario (`favorites`, `trivia_answers`, `achievements`) tampoco, para no depender del catálogo (PS-11).
- **Las imágenes no están en la base:** las guarda en disco `PokemonImageCache` la primera vez que se muestran.

### Migraciones

```mermaid
flowchart LR
    V1["v1<br/>catálogo, favoritos<br/>y sync_metadata"] -- "crea las tablas del detalle,<br/>trivia, logros y preferencias" --> V2["v2"]
    V2 -- "columnas de lugar y<br/>movimiento en evolution_methods" --> V3["v3"]
    V3 -- "base_stat_total y<br/>dos índices nuevos" --> V4["v4"]
```

`onUpgrade` aplica los pasos que falten según la versión de la base. El paso de la 2 a la 3 se aplica solo a bases que estaban en la 2: una base en la 1 crea `evolution_methods` con la definición actual, que ya trae esas columnas. Los favoritos se conservan en todos los casos.

## 16. Modelo de errores y reintentos

Los errores técnicos nunca llegan a la pantalla tal cual: la capa de datos los traduce a un tipo de la clase sellada `Failure`.

| Situación técnica | `Failure` | Mensaje para el usuario |
|---|---|---|
| Sin red o sin DNS (`NetworkException`, `SocketException`) | `NetworkFailure` | "Sin conexión a Internet" |
| La consulta superó los 10 s | `TimeoutFailure` | "El servidor tardó demasiado en responder" |
| Error GraphQL, respuesta vacía o con formato inválido, o 503 | `ServerFailure` | "El servicio de Pokémon respondió con un error" |
| PokeAPI limitó las peticiones (HTTP 429) | `RateLimitFailure` (un tipo de `ServerFailure`, con el `Retry-After`) | El mismo de `ServerFailure` |
| La respuesta llegó, pero le faltan partes | `PartialResponseFailure` (un tipo de `ServerFailure`) | El mismo de `ServerFailure` |
| Cualquier otra cosa | `UnknownFailure` | "Ocurrió un error inesperado" |

`ErrorView` elige el ícono y el título según el tipo de `Failure`, con un `switch` que el compilador obliga a completar.

**Reintentos.** `RetryPolicy` envuelve las descargas del catálogo y del detalle:

```mermaid
flowchart TD
    A["Consulta"] --> B{"¿Falló?"}
    B -- No --> OK["Listo"]
    B -- Sí --> C{"¿Qué falla?"}
    C -- "NetworkFailure" --> X["No reintenta: sin red no sirve"]
    C -- "RateLimitFailure (429)" --> W["Espera lo que pide la API<br/>(tope de 30 s)"]
    C -- "Timeout o ServerFailure" --> D{"¿Quedan intentos?<br/>(4 en total)"}
    W --> D
    D -- Sí --> E["Espera 1, 2 o 4 s<br/>y vuelve a intentar"]
    E --> A
    D -- No --> F["Lanza el último Failure"]
```

## 17. Decisiones y límites

**Decisiones registradas:**
- [ADR-0001: Drift como fuente de verdad](adr/0001-drift-como-fuente-de-verdad.md)
- [ADR-0002: Riverpod para estado e inyección de dependencias](adr/0002-riverpod-estado-e-inyeccion.md)
- [ADR-0003: Restauración por sobrescritura](adr/0003-restauracion-por-sobrescritura.md)
- [ADR-0004: Catálogo completo y detalle bajo demanda](adr/0004-detalle-bajo-demanda.md)

**Límites conocidos:**
- La búsqueda usa `LIKE '%texto%'`, que no puede usar el índice del nombre. Con 1025 filas no se nota.
- El orden por tipo usa solo el tipo principal.
- Los movimientos son los del juego más reciente que tenga datos para ese Pokémon.
- La trivia sin conexión necesita al menos 20 imágenes guardadas.
- iOS no se ha probado.
