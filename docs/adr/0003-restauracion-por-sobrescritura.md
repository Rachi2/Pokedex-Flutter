# ADR-0003: Restauración por sobrescritura

- **Estado:** Aceptado
- **Fecha de registro:** 2026-12-06

## Contexto

El enunciado exige que, si un dato del catálogo se modifica en la base local, la aplicación detecte la diferencia y lo restaure con la versión de PokeAPI, y que en caso de conflicto prevalezca siempre el dato remoto (OF-19). La comprobación debe hacerse al iniciar la aplicación, al recuperar la conectividad, al abrir el detalle de un Pokémon y de forma periódica mientras el servicio esté disponible (OF-20). La restauración solo se aplica al catálogo: favoritos, puntuaciones y logros no se sobrescriben (OF-21).

PS-12 pide documentar el mecanismo de detección (por ejemplo, comparación por campos, hash o sobrescritura) y su frecuencia.

## Decisión

**No comparar: sobrescribir.** Cada vez que toca comprobar, se vuelve a descargar lo que ya está guardado y se escribe encima con `insertOnConflictUpdate`, en una transacción.

| Momento (OF-20) | Qué se vuelve a descargar |
|---|---|
| Al abrir la app con la API disponible | Todas las páginas del catálogo ya guardadas, y después las que faltan |
| Al recuperar la conexión | Lo mismo |
| Cada 5 minutos con la API disponible | Lo mismo (`restoreInterval` del `CatalogSyncCoordinator`) |
| Al abrir el detalle de un Pokémon | Su detalle completo (`detailDownloadProvider` es `autoDispose`, así que cada apertura descarga de nuevo) |

Las tablas de datos del usuario (`favorites`, `trivia_results`, `trivia_answers`, `achievements` y `preferences`) no están en ninguna de esas escrituras.

## Alternativas consideradas

| Alternativa | Ventaja | Por qué no se eligió |
|---|---|---|
| **Comparación campo por campo** | Solo escribe lo que cambió | Hay que descargar lo mismo para poder comparar, así que no ahorra red. Agrega código de comparación por cada tabla y cada columna, y hay que mantenerlo al agregar columnas |
| **Hash por registro** | Comparar es barato una vez que se tiene el hash | PokeAPI no da un hash ni una fecha de modificación por registro, así que habría que descargar el registro igual para calcularlo. Además, el hash guardado también se puede alterar |
| **Fecha de vigencia (`updated_at`)** | Evita descargas si los datos son recientes | Un dato alterado a mano en la base sigue teniendo una fecha reciente, así que no se detectaría. OF-19 pide detectar la alteración, no la antigüedad |

## Consecuencias

**Positivas**

- Una sola regla cubre los cuatro momentos de OF-20 y cualquier columna, también las que se agreguen después.
- En un conflicto gana siempre PokeAPI, sin código extra: lo último que se escribe es lo remoto.
- Reutiliza el mismo camino de la sincronización normal (descarga, mapper, transacción), que ya estaba probado.
- Como la escritura pasa por Drift, la pantalla se actualiza sola al restaurar.

**Negativas**

- Se descargan datos que casi nunca cambian. El catálogo completo son unos 380 KB por actualización (21 páginas de unos 18 KB), lo que se considera aceptable para un teléfono con conexión.
- No queda registro de qué dato estaba alterado: se restaura, pero no se informa.
- Un dato alterado de un detalle que nunca se vuelve a abrir no se restaura hasta que se abra.
