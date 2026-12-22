# Dune Experience — handoff de continuación

## Instrucciones que gobiernan el trabajo

- El juego se llama **Dune Experience**. Actualizar solo `RobloxProyect/Dune Experience.rbxl`; no crear otro place ni cambiar el nombre.
- La usuaria autorizó actualizar su repositorio existente: https://github.com/MarinaDP2006/DuneExperience, rama `main`.
- No pedirle que lo pruebe hasta terminar todas las funciones acordadas y revisar que el place esté listo.
- La usuaria delegó el mapa y las ubicaciones a otra IA. El mapa actual es provisional y no se debe describir como terminado. El mapa final debe cubrir toda la base y seguir las imágenes y requisitos del PDF; acabado cinematográfico, artesanal y coherente, sin aspecto de bloques básicos, Minecraft, plantilla o geometría aleatoria.
- Guardar capturas del trabajo en `assets/capturas-funcionamiento`. No inventar capturas de funcionamiento: solo guardar capturas reales de Studio.
- No añadir compras, VIP ni monetización sin aprobación explícita. No publicar el juego.

## Fuentes de diseño y proyecto

- PDF: `Planning DUNE Arrakis — Roblox.pdf`.
- Place: `RobloxProyect/Dune Experience.rbxl`.
- Fuentes: `RobloxProyect/src/ArrakisServer.lua`, `ArrakisClient.lua`, `ArrakisActivities.lua`, `ArrakisVisualPass.lua`, `BuildArrakisMap.lua`.
- Constructor/sincronizador: `RobloxProyect/build_place.py`.
- Workflow: `.github/workflows/sync-dune-place.yml`.
- Prompt de mapa para la otra IA: `RobloxProyect/PROMPT_MAPA_IA.md` (adjuntar también el PDF completo).
- Repositorio GitHub: `MarinaDP2006/DuneExperience`, rama `main`.

## Estado de funcionalidad en las fuentes actuales

- Facciones Fremen, Atreides y Harkonnen, equipo y perfiles de combate por casa.
- HUD en español con salud, misión, recursos, brújula/región cercana, selección de casa, mapa de rutas, inventario informativo y panel accesible (tamaño de texto/alto contraste); controles táctiles visibles para mapa/equipo y controles de teclado.
- Especia recogible y regenerada, venta en el mercader con validación de recursos, créditos, descanso y persistencia de facción, recursos, paso y progreso parcial del contrato mediante DataStore.
- Campo de especia de respaldo si el mapa no aporta uno explícito; la detección de destino reconoce campo, depósito y recolector de especia.
- Ciclo día/noche, tormenta nocturna con daño fuera de refugios, refugios, esquiva, escudo y uso de destiltraje.
- Thumper que atrae al gusano, combate con NPC hostiles y recompensa de créditos al derrotar guardias.
- Protectores aliados y guías para las tres facciones. Los protectores patrullan, persiguen a facciones enemigas y pueden reabastecer a los miembros de su casa; los guías describen el objetivo actual.
- Tablón de contratos en cada base con entrega manual y comprobación de facción/paso por el servidor. El décimo objetivo ya no se completa por mera proximidad al spawn.
- Diez pasos de contrato con comprobaciones del lado del servidor: alcanzar el campo/recolector de especia, recolectar cinco unidades, vender tres, refugiarse durante la tormenta, activar el thumper, sobrevivir la noche, visitar Arrakeen, llegar a las rocas de Muralla Escudo, regresar al puesto y entregar en el tablón.
- Rover y ornitóptero pilotables, destinos/portales entre Caladan y Arrakeen, viaje con espera.

## Última actualización guardada

- Se añadieron NPC aliados para Fremen, Atreides y Harkonnen, guías por objetivo y tablones de entrega de contratos en las tres bases.
- El progreso parcial y el contador de contratos entregados se guardan en DataStore y se muestran en el inventario.
- Se corrigió la comprobación de Muralla Escudo para medir proximidad a las formaciones de roca de su modelo, incluso si no existe un marcador dedicado.
- Se corrigió la distribución de melange sobre el campo horizontal y la altura del campo de respaldo.
- Se amplió la búsqueda del objetivo de especia para reconocer también `Recolector de especia`.
- Las fuentes se integraron en el único `.rbxl` existente mediante GitHub Actions. El constructor verifica los bloques Source y conserva los demás chunks del place. La ejecución de integración más reciente terminó correctamente.
- **No se ha iniciado Play ni se ha verificado el comportamiento en ejecución de Roblox Studio.** El empaquetado correcto no demuestra que las interacciones, NPC, DataStore, vehículos o colisiones funcionen dentro del motor.
- El mapa sigue siendo una pasada provisional. La construcción artística final continúa delegada.

## Tareas pendientes

1. Recibir el mapa de la otra IA y revisar que cubra toda la base, mantenga las regiones, marcadores, rutas, spawns e interacciones y siga las referencias del PDF.
2. En Roblox Studio, revisar Output y probar en entorno controlado los NPC, prompts, los diez contratos, venta, refugio/tormenta, thumper, supervivencia nocturna, respawn por facción, DataStore, vehículos, portales, colisiones y rendimiento.
3. Corregir cualquier error de ejecución y ajustar la UI para distintos tamaños de pantalla.
4. Cuando mapa y funciones estén listos, guardar el place original y obtener capturas reales generales y cercanas en `assets/capturas-funcionamiento`.
5. Solo después de completar y revisar todo, avisar a la usuaria para que lo pruebe. No publicar.

## No afirmar

El juego todavía no está completo, el mapa no es final y aún no hay pruebas de juego en ejecución. La experiencia no se ha publicado.
