# Dune Experience — handoff de continuación
El juego se llama **Dune Experience** y ese nombre no se cambia. Seguir actualizando solamente `RobloxProyect/Dune Experience.rbxl`. No crear ni publicar otra experience. No pedir a la usuaria que lo pruebe hasta que esté implementada toda la funcionalidad acordada. Guardar capturas del funcionamiento en `assets/capturas-funcionamiento` y consultarlas en el trabajo de arte.

## Fuentes de diseño

- `Planning DUNE Arrakis — Roblox.pdf`: plan principal; sus imágenes y descripciones mandan en la composición del mapa.
- `RobloxProyect/Dune Experience.rbxl`: place original que hay que conservar y actualizar.
- El mapa debe ocupar toda la base del place.
- No recurrir a un aspecto de bloques simples o “Minecraft”. Buscar formas, escala, iluminación y materiales próximos a las imágenes del PDF.
- No implementar compras, VIP ni monetización sin aprobación explícita.

## Progreso de esta sesión

- Se releyó el PDF y se revisaron las referencias de mapa: Cuenca de Hagga, Arrakeen, Sietch Tabr, Pueblo Harko/Carthag, Desierto Profundo, Caladan, refugios/aterrizaje y Muralla Escudo; también gusano gigante y ornithópteros.
- La usuaria decidió delegar el mapa y las ubicaciones a otra IA porque el aspecto actual es demasiado simple. `src/ArrakisVisualPass.lua` es una pasada intermedia y no se debe presentar como mapa terminado. El encargo y prompt para la IA están en `RobloxProyect/PROMPT_MAPA_IA.md`; adjuntar el PDF completo y mantener el mismo place.
- Capturas existentes en `assets/capturas-funcionamiento`: `arrakis-pasada-visual.jpg` y `arrakis-zonas-pdf-overview.jpg`.
- `src/ArrakisServer.lua` y su copia instalada incluyen ciclo día/noche, tormenta nocturna, viaje rápido con espera, progreso inicial de diez objetivos, guardado DataStore, especia, thumper/gusano, escudo que reduce daño, esquiva con enfriamiento, combate entre facciones y tres guardias Harkonnen que patrullan, persiguen y golpean a jugadores enemigos. El equipo depende de facción (Crysknife, Lasgun o Maula Pistol), con alcance/daño/enfriamiento distintos.
- `src/ArrakisClient.lua` y su copia instalada añaden HUD, selección de casa, mapa con M, equipo con I, panel de accesibilidad con T (tamaño de texto/alto contraste), destiltraje con Q, escudo con G, esquiva con Shift, ataque con clic y controles de vuelo desde el asiento (Espacio/Control).
- `src/ArrakisActivities.lua` y su copia instalada aseguran mercader/refugio, añaden modelos montables de rover y ornitóptero con control de conducción/ascenso y crean portales interactivos entre Caladan y Arrakeen.
- Las tres fuentes actuales se instalaron en el mismo place abierto en Studio y se envió Ctrl+S. El archivo local `Dune Experience.rbxl` se guardó a las 21:27 del 22/12/2026. No se ha comprobado el juego en ejecución.

## Próximo trabajo (continuar en este orden)

1. Continúa los sistemas del place existente: NPC aliados.
2. Completa la lógica real de los diez contratos: venta validada, refugio durante tormenta, thumper, sobrevivir la noche, visitas a regiones y retorno al puesto. El objetivo “regresa” y “completa” sigue compartiendo el marcador como puente temporal.
3. La usuaria encargará a otra IA el mapa. Para ayudarla, usa `RobloxProyect/PROMPT_MAPA_IA.md` y adjunta el PDF. La IA debe editar el mismo place y preservar los sistemas y el nombre; no publiques.
4. Cuando la implementación esté completa, revisa Output y el flujo funcional con cautela, DataStore/respawns y rendimiento. Guarda las capturas en `assets/capturas-funcionamiento`.
5. Solo después de que todas las funciones pedidas estén terminadas, avisa a la usuaria para que lo pruebe y lo juzgue. No publicar ni crear otra experience.

## Límites conocidos

Este proyecto sigue siendo un prototipo parcial, no un juego terminado. No se ha comprobado en Play. El viaje rápido funciona como navegación puntual pero no sustituye el desplazamiento. La tormenta carece de partículas y audio. El gusano usa segmentos esféricos. El inventario muestra recursos y equipo, pero no gestiona objetos equipables. Escudo/esquiva, portales y vehículos necesitan ajuste tras revisar colisiones. Faltan NPC aliados y pulido. El mapa queda expresamente delegado y no está terminado.
