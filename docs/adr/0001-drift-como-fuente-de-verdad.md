# ADR-0001: Drift como fuente de verdad

- **Estado:** Aceptado
- **Fecha de registro:** 2026-11-06
- **Última revisión:** 2026-12-06 (entrega final)

## Contexto

La aplicación debe funcionar con y sin conexión. El enunciado exige que la interfaz lea de una persistencia local observable (OF-16, OF-17) y aclara que una caché de respuestas de red no satisface el proyecto (§6.5): las búsquedas, los filtros y el orden deben funcionar sin red sobre datos locales, incluso en consultas que nunca se hicieron antes.

También se necesita guardar datos del usuario, como los favoritos, las partidas de la trivia y los logros, que no existen en PokeAPI y no deben verse afectados por la sincronización (PS-11). Además, cada página se guarda junto con sus metadatos, y una interrupción no debe dejar datos a medias (RNF-RES-04).

## Decisión

Usar **SQLite con Drift** como única fuente de lectura de la interfaz, y desactivar la caché del cliente GraphQL con `FetchPolicy.noCache`.

El flujo es siempre el mismo: la respuesta remota se valida, se guarda en una transacción, y la interfaz recibe el cambio a través de un stream de Drift. Ningún widget usa una respuesta GraphQL.

## Alternativas consideradas

| Alternativa | Ventaja | Por qué no se eligió |
|---|---|---|
| **Caché del cliente GraphQL** | Casi no requiere código | Guarda respuestas, no un modelo consultable. Sin red solo responde a consultas ya hechas, y es justo lo que el enunciado descarta. Tampoco es un buen lugar para los favoritos |
| **`sqflite`** | SQLite directo y muy conocido | SQL escrito a mano y sin verificación de tipos. Para observar cambios habría que construir los streams por nuestra cuenta |
| **Base de documentos (Hive, Isar u otra)** | API sencilla, sin escribir SQL | El catálogo tiene relaciones claras (Pokémon-tipos) y restricciones que una base relacional expresa de forma directa: claves foráneas, unicidad, `CHECK` e índices |

## Consecuencias

**Positivas**

- Las pantallas se actualizan solas cuando cambia la base, sin importar quién la cambió.
- El comportamiento con y sin conexión es el mismo código: la interfaz siempre lee de la base.
- Las restricciones de la base y el `upsert` evitan duplicados.
- Las transacciones impiden que quede una página guardada a medias.
- La búsqueda, los filtros y el orden del catálogo son una consulta SQL con índices (`watchCatalog`), así que funcionan sin red sobre todo lo guardado, aunque esa combinación nunca se haya pedido antes.
- El detalle completo (estadísticas, habilidades, movimientos, cadena evolutiva) se guarda en 13 tablas relacionadas y se emite como un solo stream.
- La trivia arma sus preguntas con una consulta sobre el catálogo guardado y guarda el ranking y los logros en la misma base.

**Negativas**

- Requiere generación de código (`build_runner`) cada vez que cambian las tablas. Los `.g.dart` se guardan en el repositorio.
- Hay tres formas de un mismo Pokémon (DTO, fila de Drift y entidad), con sus mapeadores.
- Cada cambio de esquema exige escribir una migración. En el proyecto fueron tres (de la versión 1 a la 4), y cada una se probó desde las versiones anteriores.
- Las imágenes no están en la base. Se guardan aparte, en `PokemonImageCache` (`flutter_cache_manager`), con su propio límite de 3000 archivos y 90 días sin uso (PS-08).
