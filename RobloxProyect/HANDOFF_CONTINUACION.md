# Dune Experience — handoff de continuación

## Instrucciones que gobiernan el trabajo

- El juego se llama **Dune Experience**. Actualizar solo `RobloxProyect/Dune Experience.rbxl`; no crear otro place ni cambiar el nombre.
- La usuaria autorizó actualizar su repositorio existente: https://github.com/MarinaDP2006/DuneExperience.
- No pedirle que lo pruebe hasta terminar todas las funciones acordadas y revisar que el place esté listo.
- La usuaria delegó el mapa y las ubicaciones a otra IA. El mapa actual es provisional y no se debe describir como terminado. El mapa final debe cubrir toda la base y seguir las imágenes y requisitos del PDF; acabado cinematográfico, artesanal y coherente, sin aspecto de bloques básicos, Minecraft, plantilla o geometría aleatoria.
- Guardar capturas del trabajo en `assets/capturas-funcionamiento`.
- No añadir compras, VIP ni monetización sin aprobación explícita. No publicar el juego.

## Fuentes de diseño y proyecto

- PDF: `Planning DUNE Arrakis — Roblox.pdf`.
- Place: `RobloxProyect/Dune Experience.rbxl`.
- Fuentes: `RobloxProyect/src/ArrakisServer.lua`, `ArrakisClient.lua`, `ArrakisActivities.lua`, `ArrakisVisualPass.lua`, `BuildArrakisMap.lua`.
- Prompt de mapa para la otra IA: `RobloxProyect/PROMPT_MAPA_IA.md` (adjuntar también el PDF completo).
- Repositorio GitHub: `MarinaDP2006/DuneExperience`, rama `main`.

## Estado de funcionalidad ya implementada en las fuentes

- Facciones Fremen, Atreides y Harkonnen, equipo y perfiles de combate por casa.
- HUD en español con salud, misión, recursos, brújula/región cercana, selección de casa, mapa de rutas, inventario informativo y panel accesible (tamaño de texto/alto contraste); controles táctiles visibles para mapa/equipo y controles de teclado.
- Especia recogible y regenerada, venta en el mercader, créditos, descanso y persistencia de facción/recursos/paso de contrato mediante DataStore.
- Ciclo día/noche, tormenta con daño fuera de refugio, refugios, esquiva, escudo y uso de destiltraje.
- Thumper que atrae al gusano, combate con NPC hostiles y protectores aliados, y recompensa de créditos al derrotar guardias.
- Rover y ornitóptero pilotables, destinos/portales entre Caladan y Arrakeen, viaje con espera.
- Diez pasos de contrato con comprobaciones del lado del servidor (recolección/venta, visitar lugares, activar thumper, refugio en tormenta, sobrevivir la noche y volver al puesto).

## Último trabajo guardado

- En la sesión del 22/12/2026 se actualizaron `ArrakisServer.lua` y `ArrakisClient.lua` en el mismo place abierto en Studio y se guardó con Ctrl+S.
- La copia local del place quedó guardada aproximadamente a las 22:00. El archivo sigue mostrando el nombre correcto.
- Se mejoró la comprobación de objetivos de llegada para aceptar partes o modelos del mapa, incluida la detección del destino del campo de especia. El mercader valida la especia antes de venderla; el destiltraje tiene 8 segundos de regeneración.
- **No se ha iniciado Play ni se ha verificado el comportamiento en ejecución.** No afirmes que esté terminado ni solicites pruebas todavía.
- La escena visible en Studio continúa siendo una pasada provisional de baja calidad. La construcción final sigue delegada.

## Tareas pendientes

1. Actualizar el mapa visualmente en el mismo place según el PDF cuando llegue el resultado de la otra IA. Asegurar cobertura total de la base, integración con los nombres y marcadores que usan los scripts, y conservar las interacciones.
2. Revisar coherencia y errores de fuentes, salida de Studio, UI en tamaños distintos, NPC/vehículos/portales, persistencia y rendimiento.
3. Solo cuando todas las funciones y el mapa estén listos, hacer una revisión funcional completa, guardar el place, capturas generales y cercanas en `assets/capturas-funcionamiento`, e invitar a la usuaria a probarlo.
4. Actualizar README, este handoff y el repositorio público con la última versión del place y las fuentes. Antes de escribir en GitHub, revisar la rama `main` y su cabecera actuales.

## No afirmar

El juego todavía no está completo, el mapa no es final y aún no hay pruebas de juego en ejecución. La experiencia no se ha publicado.


