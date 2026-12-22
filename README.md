# Dune Experience

Proyecto Roblox Studio. Se conserva el nombre **Dune Experience** y se trabaja exclusivamente sobre el place existente: `RobloxProyect/Dune Experience.rbxl`.

## Archivos principales

- `RobloxProyect/Dune Experience.rbxl`: único place autorizado.
- `RobloxProyect/src/ArrakisServer.lua`: campañas, facciones, NPC, tormenta, supervivencia y gusano.
- `RobloxProyect/src/ArrakisActivities.lua`: comerciantes, refugios, vehículos y portales físicos.
- `RobloxProyect/src/ArrakisClient.lua`: controles y HUD provisional; la interfaz completa está asignada a Claude.
- `RobloxProyect/src/BuildArrakisMap.lua`: generador visual `ArtPass_02` del mapa completo.
- `RobloxProyect/MAPA.md`: regiones, vehículos y procedimiento del mapa.
- `RobloxProyect/UI-claude.md`: encargo completo para Claude sobre pantallas, HUD, mapa UI, inventario, personalización y ajustes.
- `RobloxProyect/HANDOFF_CONTINUACION.md`: estado de trabajo y pendientes.
- `RobloxProyect/build_place.py` y `.github/workflows/sync-dune-place.yml`: sincronización de las fuentes con el mismo archivo `.rbxl`.
- `assets/capturas-funcionamiento/`: capturas auténticas disponibles. No añadir capturas simuladas.

## Funcionalidad escrita en las fuentes

- Tres facciones: Fremen, Atreides y Harkonnen, con selección y respawn por base.
- **30 misiones**, diez por facción, con objetivos propios, guardado de progreso independiente y plazo real configurable de 72 horas por misión. Si vence una misión, se reinicia ese objetivo, no los objetivos anteriores.
- Contratos con entrega manual en el tablón de la casa y recompensa de créditos del juego.
- Comerciantes en las tres bases, venta de especia validada en servidor y persistencia de recursos.
- NPC aliados (protectores y guías), patrulla industrial Harkonnen y habitantes civiles neutrales que recorren Arrakeen, Sietch Tabr, Pueblo Harko y Caladan. Las patrullas hostiles pueden robar el 20% de la especia al derrotar al jugador, solo si un NPC enemigo le ha infligido daño recientemente.
- Ciclo día/noche y tormenta nocturna aleatoria, con aviso previo, partículas de arena y cambios de atmósfera. Bunker y cubiertas rocosas se validan como zonas seguras.
- Thumper y Shai-Hulud articulado de 20 segmentos, con estela de arena. Los Fremen con ganchos pueden montar y dirigir el gusano; WASD guía el recorrido y Espacio desmonta. Atreides y Harkonnen pueden protegerse en refugios rocosos, bunker o interior de la nave.
- Vehículos: ornitóptero, rover, sandbike de dos ruedas, cosechadora pilotable que recoge melange al pasar sobre el campo y nave grande con cubierta transitable, puente de mando y tres asientos de pasajeros.
- Portales físicos entre Caladan y Arrakeen y viaje rápido por las ocho regiones del mapa.
- Los scripts realizan validaciones del lado del servidor para recursos, facción, progreso de misiones y acciones de montura.

## Estado real

**El código anterior está en GitHub. No equivale a una prueba dentro del motor.** Las modificaciones de scripts deben sincronizarse con el place original mediante GitHub Actions y después comprobarse dentro de Roblox Studio.

El generador `BuildArrakisMap.lua` todavía debe ejecutarse en modo Edición sobre `RobloxProyect/Dune Experience.rbxl`. Hasta que se ejecute y se inspeccione el resultado, el mapa visual final no se puede dar por construido.
La última sincronización al place original terminó correctamente en GitHub Actions, ejecución [#23](https://github.com/MarinaDP2006/DuneExperience/actions/runs/51184514835). El commit de place resultante es [`4ca7f85`](https://github.com/MarinaDP2006/DuneExperience/commit/4ca7f85c242b95abe9e60713465e15a99f98f140). Esto confirma el empaquetado de las fuentes dentro del mismo `.rbxl`; no ejecuta Roblox Studio ni sustituye las pruebas de juego.

El gusano, los nuevos vehículos, los NPC y los eventos de tormenta están escritos en las fuentes, pero todavía requieren prueba de física, colisiones, navegación y rendimiento dentro de Roblox Studio. No se han creado capturas nuevas de funcionamiento sin esa prueba.

## Encargo de interfaz

Claude debe seguir `RobloxProyect/UI-claude.md`. El encargo cubre pantalla de título, selección de facción, HUD, mapa ilustrado con posición en tiempo real, inventario, personalización del destiltraje, ajustes, accesibilidad y controles PC/móvil. Debe reutilizar el contrato de RemoteEvents y atributos descrito allí.

## Pendientes antes de dar el juego por terminado

1. Ejecutar `src/BuildArrakisMap.lua` en la Command Bar de Studio, con el place original abierto en modo Edición, y guardar ese mismo archivo.
2. Completar e integrar la interfaz de Claude sin reemplazar la lógica base del servidor.
3. Probar en Roblox Studio campañas, persistencia, NPC, colisiones, montura de Shai-Hulud, vehículos, tormenta, refugios y viaje rápido.
4. Ajustar rendimiento, rutas de NPC, escalas y física según los errores que salgan en Output.
5. Integrar audio y animaciones con assets válidos. Los IDs definitivos de audio y animación todavía están pendientes.
6. Guardar capturas reales generales y de cada sistema en `assets/capturas-funcionamiento/` después de verificarlos.

No crear otra Experience/Place, no cambiar el nombre, no publicar el juego y no añadir compras, VIP ni monetización sin aprobación explícita.
