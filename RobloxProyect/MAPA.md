# Mapa de Dune Experience

## Requisito y referencia

El mapa debe cubrir toda la superficie de la base original del archivo `RobloxProyect/Dune Experience.rbxl`. Se conserva `Workspace.ArrakisFoundation`, y la capa de arena `Workspace.ArrakisMap/Playa de Arrakis` tiene sus mismas dimensiones. La distribución y siluetas de las regiones se están reconstruyendo tomando como guía el PDF `Planning DUNE Arrakis — Roblox (3 Días).pdf`; esta pasada aún es un prototipo geométrico y necesita más trabajo artístico para acercarse a las referencias.

## Regiones del PDF incluidas en la pasada visual

- Cuenca de Hagga: anillo de roca y núcleo mineral.
- Arrakeen: palacio de arenisca escalonado y explanada para ornitópteros.
- Sietch Tabr: entrada de caverna encajada en roca y depósito de agua.
- Pueblo Harko / Carthag: torres de fundición y luces rojas.
- Desierto Profundo: erg de dunas.
- Caladan: fortaleza octogonal de piedra gris y vegetación.
- Refugios del desierto: refugio de tormenta y plataforma de aterrizaje.
- Muralla Escudo: formaciones rocosas perimetrales.

Las bases Fremen, Atreides y Harkonnen se han colocado junto a Sietch Tabr, Arrakeen y Pueblo Harko. El mapa todavía tiene formas de bloque y zonas vacías; **no está aprobado visualmente ni listo para que la usuaria lo pruebe**.

## Fuentes y capturas

- `src/BuildArrakisMap.lua`: greybox y puestos iniciales.
- `src/ArrakisVisualPass.lua`: pasada visual reproducible desde la barra de comandos de Studio.
- `assets/capturas-funcionamiento/arrakis-pasada-visual.jpg`: captura previa.
- `assets/capturas-funcionamiento/arrakis-zonas-pdf-overview.jpg`: vista general más reciente en Studio.
- `Dune Experience.before-map.rbxl`: copia de seguridad previa al mapa.

Todas las modificaciones del lugar se guardan en el único archivo `RobloxProyect/Dune Experience.rbxl`. No crear ni publicar otra experience.
