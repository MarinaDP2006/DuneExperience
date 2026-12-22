# Dune Experience — handoff de continuación

## Instrucciones que gobiernan el trabajo

- El juego se llama **Dune Experience**. Actualizar solo `RobloxProyect/Dune Experience.rbxl`; no crear otro place ni cambiar el nombre.
- La usuaria autorizó actualizar su repositorio existente: https://github.com/MarinaDP2006/DuneExperience, rama `main`.
- No pedirle que lo pruebe hasta terminar todas las funciones acordadas y revisar que el place esté listo.
- La usuaria ha reasignado el trabajo: ChatGPT escribe los scripts de mapa, bases, vehículos y gusano; Claude se encarga de la interfaz y del funcionamiento de la interfaz. No delegar ahora el mapa a otra IA. El mapa actual sigue siendo provisional hasta ejecutar y revisar `src/BuildArrakisMap.lua` en Studio. El mapa final debe cubrir toda la base y seguir las imágenes y requisitos del PDF; acabado cinematográfico, artesanal y coherente, sin aspecto de bloques básicos, Minecraft, plantilla o geometría aleatoria.
- Guardar capturas del trabajo en `assets/capturas-funcionamiento`. No inventar capturas de funcionamiento: solo guardar capturas reales de Studio.
- No añadir compras, VIP ni monetización sin aprobación explícita. No publicar el juego.

## Fuentes de diseño y proyecto

- PDF: `Planning DUNE Arrakis — Roblox.pdf`.
- Place: `RobloxProyect/Dune Experience.rbxl`.
- Fuentes: `RobloxProyect/src/ArrakisServer.lua`, `ArrakisClient.lua`, `ArrakisActivities.lua`, `ArrakisVisualPass.lua`, `BuildArrakisMap.lua`.
- Generador visual para ejecutar en Studio: `RobloxProyect/src/BuildArrakisMap.lua`.
- Constructor/sincronizador de fuentes: `RobloxProyect/build_place.py`.
- Workflow: `.github/workflows/sync-dune-place.yml`.
- Referencias y procedimiento del mapa: `RobloxProyect/MAPA.md` y `RobloxProyect/src/BuildArrakisMap.lua`.
- Repositorio GitHub: `MarinaDP2006/DuneExperience`, rama `main`.

## Estado de funcionalidad en las fuentes actuales

- Facciones Fremen, Atreides y Harkonnen, equipo y perfiles de combate por casa.
- HUD en español con salud, misión, recursos, brújula/región cercana, selección de casa, mapa de rutas, inventario informativo y panel accesible (tamaño de texto/alto contraste); controles táctiles visibles para mapa/equipo y controles de teclado.
- Especia recogible y regenerada, venta en el mercader con validación de recursos, créditos, descanso y persistencia de facción, recursos, paso y progreso parcial del contrato mediante DataStore.
- Comerciantes humanoides en las tres bases, con mostrador y prompt de venta. Cada unidad de especia se convierte en 10 créditos del juego y avanza el objetivo de venta cuando corresponde. No hay Robux, VIP ni monetización añadidos.
- Campo de especia de respaldo si el mapa no aporta uno explícito; la detección de destino reconoce campo, depósito y recolector de especia. La distribución de melange se extiende por la superficie horizontal del campo.
- Ciclo día/noche, tormenta nocturna con daño fuera de refugios, refugios, esquiva, escudo y uso de destiltraje.
- Thumper que atrae al gusano, combate con NPC hostiles y recompensa de créditos al derrotar guardias.
- Dos protectores aliados y un guía por facción. Los protectores patrullan, persiguen a facciones enemigas y pueden reabastecer a los miembros de su casa; los guías describen el objetivo actual. Los guías y comerciantes no son combatientes.
- Tablón de contratos en cada base con entrega manual y comprobación de facción/paso por el servidor. El décimo objetivo ya no se completa por mera proximidad al spawn.
- Diez pasos de contrato con comprobaciones del lado del servidor: alcanzar el campo/recolector de especia, recolectar cinco unidades, vender tres, refugiarse durante la tormenta, activar el thumper, sobrevivir la noche, visitar Arrakeen, llegar a las rocas de Muralla Escudo, regresar al puesto y entregar en el tablón.
- La visita a Muralla Escudo comprueba proximidad a las formaciones de roca; su viaje rápido intenta dejar al jugador fuera de la roca más cercana, no en el centro vacío del modelo.
- Rover y ornitóptero pilotables, destinos/portales entre Caladan y Arrakeen, viaje con espera.

## Última actualización guardada

- Se añadieron NPC aliados para las tres casas: dos protectores y un guía por facción.
- Se añadieron comerciantes humanoides en Fremen, Atreides y Harkonnen. Comparten la misma función de venta validada del mercader existente y no son objetivos de combate.
- El progreso parcial, el paso de contrato y el contador de cadenas entregadas se guardan en DataStore y se muestran en el inventario.
- El tablón de cada base requiere interacción manual para entregar el décimo objetivo; el regreso al puesto es un paso separado.
- Se corrigió la comprobación de Muralla Escudo para medir proximidad a las formaciones de roca de su modelo, incluso si no existe un marcador dedicado. El viaje rápido a esa región utiliza una roca cercana y un punto exterior de aproximación.
- Se corrigió la distribución de melange sobre el campo horizontal, la altura del campo de respaldo y la búsqueda del objetivo `Recolector de especia`.
- Las fuentes se integraron en el único `.rbxl` existente mediante GitHub Actions. La última ejecución de sincronización de place terminó correctamente y el constructor verificó los bloques Source antes de guardar. Los demás chunks se conservaron.
- **No se ha iniciado Play ni se ha verificado el comportamiento en ejecución de Roblox Studio.** El empaquetado correcto no demuestra que las interacciones, NPC, DataStore, vehículos o colisiones funcionen dentro del motor.
- El generador ArtPass_02 ya está en el repositorio, pero todavía no se ha ejecutado en Studio. Hasta que se ejecute y revise, el mapa continúa siendo provisional.

## Diferencias pendientes respecto al PDF

- La implementación actual contiene una cadena funcional compartida de 10 pasos. El PDF prevé 10 misiones por facción (30 en total), con plazos en días reales y reinicio al expirar; esa separación y el temporizador todavía no están implementados.
- El gusano emerge con el thumper, pero falta la mecánica de montar Shai-Hulud con ganchos Fremen y su control dedicado. El modelo visual del gusano sigue siendo segmentado y provisional.
- La tormenta todavía no tiene partículas ni audio ambientales.
- Las patrullas aliadas y enemigas usan órdenes de movimiento sencillas; falta pulir navegación, animaciones de trabajo y comportamiento al robar especia tras derrotar al jugador.
- El inventario sigue siendo informativo: no tiene slots arrastrables ni gestión real de objetos equipables.
- Falta el menú completo previsto en el PDF, con opciones gráficas/sonido/dificultad, filtros de daltonismo y los ajustes de lectura completos.
- La tienda Robux, Game Passes y VIP siguen deliberadamente fuera del alcance hasta recibir aprobación explícita. Los comerciantes actuales solo intercambian especia por créditos del juego.
- No se ha implementado la nave grande transitable ni la cosechadora pilotable descritas en el PDF.

## Reparto de trabajo actualizado

- ChatGPT: generador del mapa y bases, vehículos de exploración, gusano Shai-Hulud con comportamiento de aparición y movimiento, NPC aliados y sistemas de juego no relacionados con interfaz.
- Claude: diseño e implementación de la interfaz, HUD, menús, accesibilidad y funcionamiento de sus controles. Coordinar nombres de RemoteEvents y atributos antes de fusionar cambios.
- No se añaden sistemas de armas ni mecánicas de uso de armas.

## Tareas pendientes

1. Ejecutar `RobloxProyect/src/BuildArrakisMap.lua` en Studio, revisar la escala y la composición de las regiones desde varias alturas y corregir cualquier desajuste visual. El generador conserva los sistemas y spawns existentes.
2. En Roblox Studio, revisar Output y probar en entorno controlado los NPC, prompts, los diez contratos, venta, refugio/tormenta, thumper, supervivencia nocturna, respawn por facción, DataStore, comerciantes, vehículos, portales, colisiones y rendimiento.
3. Corregir cualquier error de ejecución y ajustar la UI para distintos tamaños de pantalla.
4. Cuando mapa y funciones estén listos, guardar el place original y obtener capturas reales generales y cercanas en `assets/capturas-funcionamiento`.
5. Solo después de completar y revisar todo, avisar a la usuaria para que lo pruebe. No publicar.

## No afirmar

El juego todavía no está completo, el mapa no es final y aún no hay pruebas de juego en ejecución. La experiencia no se ha publicado.
