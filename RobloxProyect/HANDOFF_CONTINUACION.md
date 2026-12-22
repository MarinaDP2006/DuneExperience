# Dune Experience — handoff de continuación

## Reglas que gobiernan el trabajo

- El juego se llama **Dune Experience**. Actualizar solo `RobloxProyect/Dune Experience.rbxl`; no crear otro place ni cambiar el nombre.
- Repositorio: https://github.com/MarinaDP2006/DuneExperience, rama `main`.
- No pedir a Nina que pruebe todo el juego hasta terminar las funciones acordadas y revisar el place.
- Reparto actualizado: ChatGPT trabaja mapa, bases, vehículos, Shai-Hulud, NPC, tormenta y lógica del mundo. Claude trabaja interfaz, HUD, menús, accesibilidad y funcionamiento de los controles de interfaz.
- No modificar ni sobrescribir las funciones nuevas del servidor al rehacer el LocalScript.
- No añadir compras, VIP ni monetización sin aprobación explícita. No publicar el juego.
- Guardar capturas en `assets/capturas-funcionamiento` solo cuando sean capturas reales de Roblox Studio. Nunca inventarlas.

## Archivos principales

- Place existente: `RobloxProyect/Dune Experience.rbxl`.
- Servidor: `RobloxProyect/src/ArrakisServer.lua`.
- Cliente: `RobloxProyect/src/ArrakisClient.lua`.
- Actividades/vehículos: `RobloxProyect/src/ArrakisActivities.lua`.
- Mapa visual: `RobloxProyect/src/BuildArrakisMap.lua`.
- Instrucciones de mapa: `RobloxProyect/MAPA.md`.
- Encargo de Claude: `RobloxProyect/UI-claude.md`.
- Integración de fuentes: `RobloxProyect/build_place.py` y `.github/workflows/sync-dune-place.yml`.

## Última sincronización confirmada

- GitHub Actions ejecución [#23](https://github.com/MarinaDP2006/DuneExperience/actions/runs/51184514835): terminó correctamente.
- El workflow integró las fuentes actuales en el place existente y creó el commit [`4ca7f85`](https://github.com/MarinaDP2006/DuneExperience/commit/4ca7f85c242b95abe9e60713465e15a99f98f140).
- La sincronización valida la escritura de los bloques `Source` y la conservación del archivo, pero no ejecuta Roblox Studio ni valida navegación, física, colisiones o gameplay.
- La rama `main` conserva también el encargo de Claude en `RobloxProyect/UI-claude.md`.

## Funciones ya escritas en las fuentes

### Campañas y recursos
- Facciones Fremen, Atreides y Harkonnen.
- **30 misiones, diez por facción**, con contenido/objetivos distintos.
- Progreso independiente de campaña por casa, guardado en DataStore.
- Plazo real por misión: valor inicial configurable de 72 horas. El PDF deja el valor X sin concretar; se adopta 3 días como valor de partida. Si vence, se reinicia solo el objetivo actual y se conserva la cadena anterior.
- Entrega manual del décimo objetivo en el tablón de la facción.
- Especia, venta validada por el servidor, créditos, descanso y persistencia.
- El cambio de casa activa la campaña guardada de esa casa y no debe borrar las otras.

### NPC
- Comerciantes en las tres bases.
- Dos protectores y un guía por facción.
- Patrulla Harkonnen en Pueblo Harko.
- Habitantes civiles neutrales en Arrakeen, Sietch Tabr, Pueblo Harko y Caladan.
- Los habitantes están marcados `Combatant=false` y caminan por rutas locales.
- Se corrigió el nivel de aparición de la patrulla y se añadió PathfindingService en patrulla y persecución. La navegación todavía necesita pruebas de rutas reales y rendimiento.
- Si un NPC hostil de otra facción golpea al jugador y este cae derrotado en los siguientes 12 segundos, pierde el 20% de su especia actual. Una muerte sin daño reciente de NPC no activa el robo.

### Tormenta y supervivencia
- Ciclo día/noche: día de seis minutos y noche de cuatro minutos.
- Tormenta nocturna aleatoria, 72% de probabilidad por noche, aviso 30 segundos antes y 90 segundos de duración.
- Cuatro emisores de partículas de arena y variación de Atmosphere mientras dura la tormenta.
- El servidor conserva la comprobación de refugios y el daño fuera de zona segura.

### Shai-Hulud
- Thumper interactivo que genera Shai-Hulud.
- Gusano articulado de 20 segmentos con estela de partículas.
- Prompt de montura solo para Fremen con `WormHooks=true`.
- WASD envía dirección al servidor; Espacio desmonta.
- Se construyen tres cubiertas rocosas en el Erg con volumen `RockSafe` y `StormSafeZone`.
- La lógica del encuentro protege a jugadores dentro de las cubiertas, el bunker y el interior de la nave; fuera de ellos, el paso del gusano puede causar daño.
- La comprobación de refugios de Coriolis se actualiza dinámicamente y reconoce las cubiertas recién generadas.
- El estado `WormRiding` se expone para que el HUD muestre controles específicos.
- Falta revisar en Studio el recorrido real, la ubicación del jinete, las colisiones, el final de la montura y el rendimiento visual.

### Vehículos
- Ornitóptero y rover preexistentes.
- Sandbike adicional, con modelo estrecho de dos ruedas y velocidad superior al rover.
- Cosechadora de melange pilotable, con cabina, boca recolectora y asiento de piloto. Al pasar sobre fragmentos de melange, los recoge, incrementa el atributo de especia y progresa la misión; el recurso reaparece tras 18 segundos.
- Nave grande, con cubierta transitable, puente de mando y tres asientos de pasajeros.
- La nave y la cosechadora tienen eje vertical asignado al control de vuelo. Falta probar física, estabilidad, asientos y colisiones en Studio.

## Mapa visual: sigue pendiente de ejecución

`RobloxProyect/src/BuildArrakisMap.lua` es un generador visual para todo el mapa y las bases, con `ArtPass_02`. **Todavía no se ha ejecutado ni inspeccionado en Roblox Studio**.

Procedimiento:
1. Abrir el place original.
2. Modo Edición.
3. Abrir View → Command Bar.
4. Pegar todo `BuildArrakisMap.lua`.
5. Ejecutar una vez.
6. Confirmar el mensaje de ArtPass y guardar el mismo `.rbxl`.

No dar el mapa por terminado antes de inspeccionarlo.

## Encargo de Claude

Leer y seguir `RobloxProyect/UI-claude.md` completo. Debe crear:
- Pantalla de título y navegación.
- Selección de facción.
- HUD con salud, agua, especia, créditos, contrato y temporizador real.
- Mapa ilustrado de Arrakis con ubicación del jugador y las ocho rutas.
- Inventario y ficha del personaje, sin simular equipamiento de juego que no exista.
- Selector de color del destiltraje con persistencia.
- Ajustes gráficos/sonido/dificultad.
- Accesibilidad de color y modo lectura.
- Controles táctiles responsive.

La interfaz debe reutilizar `ReplicatedStorage.ArrakisEvent` y los atributos existentes. Los nuevos hooks de preferencias y colores deben ser pequeños, validados por el servidor y separados del progreso de las misiones.

## Pendientes de proyecto

1. Ejecutar y revisar `BuildArrakisMap.lua` en Studio.
2. Integrar la interfaz de Claude respetando las APIs y atributos existentes.
3. Probar en Roblox Studio las tres campañas, el vencimiento de misiones, DataStore, prompts, NPC, comerciantes, storm, refugios, thumper, montura y vehículos.
4. Ajustar PathfindingService, posiciones, colisiones y físicas según Output.
5. Crear/integrar audio ambiental y animaciones con assets válidos. Los SoundId/AnimationId definitivos aún no se han proporcionado ni integrado.
6. Revisar rendimiento con varios jugadores en Local Server.
7. Guardar capturas reales por sistema en `assets/capturas-funcionamiento`.
8. Sincronizar y validar que las fuentes se han integrado en el mismo place original.

## Precisión del estado

GitHub contiene los scripts y generadores descritos. Eso no prueba que Roblox Studio los haya ejecutado correctamente. No afirmar que el mapa final está construido, que los NPC/vehículos/gusano funcionan en Play o que las capturas existen hasta completar la validación real.
