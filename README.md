# Dune Experience

Proyecto Roblox Studio. El juego conserva el nombre **Dune Experience** y se actualiza exclusivamente en el place existente: `RobloxProyect/Dune Experience.rbxl`.

## Archivos principales

- `RobloxProyect/Dune Experience.rbxl`: place original, actualizado en el mismo archivo.
- `RobloxProyect/src/`: fuentes Luau del servidor, HUD y actividades.
- `RobloxProyect/build_place.py`: integra las fuentes en el place binario existente y valida los bloques Source antes de escribir.
- `.github/workflows/sync-dune-place.yml`: sincroniza automáticamente las fuentes con el único place. El workflow solo confirma el archivo `.rbxl`; no crea places ni publica la experiencia.
- `RobloxProyect/PROMPT_MAPA_IA.md`: encargo para completar el mapa según el PDF. Adjunta el PDF completo.
- `RobloxProyect/HANDOFF_CONTINUACION.md`: estado detallado, límites y tareas pendientes.
- `assets/capturas-funcionamiento/`: capturas disponibles del proyecto.
- `Planning DUNE Arrakis — Roblox.pdf`: documento principal de diseño.

## Generador del mapa

`RobloxProyect/src/BuildArrakisMap.lua` contiene el generador visual `ArtPass_02`. Ejecútalo en la Command Bar de Roblox Studio, en modo Edición, con el place original abierto. Reemplaza la pasada visual provisional y conserva los spawns, marcadores y sistemas de juego. Instrucciones y regiones: `RobloxProyect/MAPA.md`.

## Funcionalidad en las fuentes actuales

Incluye facciones Fremen, Atreides y Harkonnen; HUD adaptable; recolección y venta validada de especia; comerciantes humanoides en las tres bases; créditos y DataStore; ciclo día/noche y tormenta; refugios; esquiva, escudo y destiltraje; thumper y Shai-Hulud; vehículos, portales y viaje rápido; guardias hostiles; protectores y guías aliados para las tres casas; y una cadena de diez objetivos con tablón de entrega, validación en servidor y guardado del progreso parcial.

## Estado

Los scripts y las últimas mejoras se han sincronizado en el place original mediante GitHub Actions. El empaquetado valida la integridad de los bloques Source y conserva los demás chunks del archivo. **Todavía no se ha probado el comportamiento en Play de Roblox Studio**, por lo que no se considera terminado ni listo para publicar.

El mapa sigue siendo provisional y está delegado a otra IA. No crear otra experience/place, no cambiar el nombre, no publicar el juego y no añadir compras, VIP ni monetización sin aprobación explícita.

## Abrir en Studio

Abre `RobloxProyect/Dune Experience.rbxl`. Las fuentes de `RobloxProyect/src/` se conservan como referencia y se sincronizan con el mismo place a través del workflow del repositorio.
