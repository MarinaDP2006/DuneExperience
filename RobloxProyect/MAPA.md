# Mapa de Dune Experience

## Dirección de arte

El mapa se genera desde `src/BuildArrakisMap.lua` ejecutándolo en Roblox Studio, en modo Edición, mediante la Command Bar. Es un generador idempotente: sustituye únicamente `Workspace.ArrakisMap/ArtPass_02` y los placeholders visuales conocidos. Conserva `ArrakisFoundation`, `Zonas del plan`, los marcadores de misión, los SpawnLocations de las tres facciones, `ArrakisActivities`, NPC, prompts, remotos y scripts.

## Composición según el PDF

- **Cuenca de Hagga:** gran cuenca de impacto, anillos erosionados y lecho mineral.
- **Arrakeen:** ciudad monumental de piedra, palacio brutalista escalonado, patios, barrios de arenisca, puerto y hangares de ornitópteros. Incluye una presencia Atreides.
- **Sietch Tabr:** asentamiento Fremen excavado en un acantilado, boca de cueva, sala común, cámaras y cisternas.
- **Carthag / Pueblo Harko:** capital industrial oscura, palacio de fundición, cúpulas estriadas, chimeneas, tuberías y señalización roja.
- **Erg / Desierto Profundo:** dunas largas y conectadas, campo de especia, cosechadora reconocible y rutas de exploración.
- **Refugios:** plataforma de aterrizaje y bunker anti-tormenta con volumen seguro compatible con el servidor.
- **Caladan:** isla costera, agua, fortaleza octogonal de piedra oscura, patio y vegetación.
- **Muralla Escudo:** herradura de cañones, estratos rocosos y pasos naturales.

## Ejecución

1. Abrir `RobloxProyect/Dune Experience.rbxl` en Roblox Studio.
2. Entrar en modo Edición, no en Play.
3. Abrir el archivo `RobloxProyect/src/BuildArrakisMap.lua` desde GitHub o desde la carpeta local del repositorio.
4. Copiar todo el script y pegarlo en la Command Bar de Studio.
5. Ejecutarlo una sola vez. Esperar al mensaje `ArtPass_02 generado`.
6. Guardar con Ctrl+S en el mismo `.rbxl`.

Se puede volver a ejecutar: elimina solamente su propia capa de arte y los placeholders de la pasada antigua antes de construirla de nuevo.

## Validación pendiente

El script está preparado para el place y conserva los nombres de zonas, marcadores y spawns requeridos por los sistemas actuales. Aún debe ejecutarse dentro de Roblox Studio para validar geometría, escala real, terreno y rendimiento. No se debe marcar el mapa como terminado ni generar capturas de funcionamiento hasta completar esa revisión.
