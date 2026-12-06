# ADR-0004: Catálogo completo y detalle bajo demanda

- **Estado:** Aceptado
- **Fecha de registro:** 2026-12-06

## Contexto

PS-02 pide decidir qué datos se descargan en la primera ejecución y cuáles bajo demanda. La aplicación tiene dos tipos de datos de PokeAPI con tamaños muy distintos:

- **Catálogo:** nombre, número, tipos, imágenes, altura, peso, generación y estadísticas base de los 1025 Pokémon. Son unos 380 KB en 21 páginas.
- **Detalle:** estadísticas, habilidades con su efecto en dos idiomas, grupos huevo, formas, cadena evolutiva y movimientos. Un solo Pokémon puede traer más de 100 movimientos, así que su detalle puede pesar más que una página entera del catálogo.

La búsqueda, los filtros y el orden deben funcionar sin conexión sobre el catálogo disponible (RF-FIL-05), y la trivia necesita una lista amplia de Pokémon para armar preguntas. El detalle, en cambio, se consulta de a uno.

## Decisión

- **El catálogo se descarga completo en segundo plano** desde la primera ejecución, página por página, sin bloquear la navegación.
- **El detalle se descarga bajo demanda**, al abrir cada Pokémon, y se guarda en la base. Una vez abierto, se ve sin conexión.
- **La tabla de tipos** (18 tipos y 324 multiplicadores) se descarga una sola vez, la primera vez que se abre un detalle, porque no cambia.
- **Las imágenes** se guardan la primera vez que se muestran.

## Alternativas consideradas

| Alternativa | Ventaja | Por qué no se eligió |
|---|---|---|
| **Descargar todos los detalles al principio** | Cualquier detalle se vería sin conexión desde el primer día | Son 1025 consultas pesadas: varios minutos de descarga y muchos megas en la primera ejecución, con más riesgo de que PokeAPI limite las peticiones (429). La mayoría de los usuarios abre una fracción de los Pokémon |
| **Catálogo bajo demanda (solo las páginas que se ven)** | Primera ejecución más liviana | La búsqueda y los filtros sin conexión solo verían lo que el usuario ya recorrió, y la trivia no tendría de dónde sacar preguntas |
| **Detalle sin guardar (solo en memoria)** | Menos tablas y menos código | El detalle no se vería sin conexión, y una respuesta de red llegaría directo a la pantalla, contra el [ADR-0001](0001-drift-como-fuente-de-verdad.md) |

## Consecuencias

**Positivas**

- La app es usable a los pocos segundos de abrirla por primera vez, y el catálogo completo está en unos 15 a 20 segundos.
- La búsqueda, los filtros, el orden y la trivia trabajan sobre los 1025 Pokémon sin conexión.
- Cada apertura del detalle vuelve a descargar, y eso también cumple la restauración al abrir el detalle ([ADR-0003](0003-restauracion-por-sobrescritura.md)).

**Negativas**

- Un detalle que nunca se abrió con conexión no se puede ver sin ella. La pantalla muestra lo que hay del catálogo (imagen, número, nombre y tipos) y un aviso con «Reintentar».
- Las formas de otra especie de la cadena evolutiva solo aparecen si se descargó el detalle de alguna especie de esa cadena.
- La trivia sin conexión depende de las imágenes que ya se vieron: hacen falta al menos 20.
