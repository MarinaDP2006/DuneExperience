# UI-CLAUDE — Encargo completo de interfaz para Dune Experience

## 0. Objetivo y límites del encargo

Claude se encarga exclusivamente de la **interfaz y del funcionamiento de sus controles**. ChatGPT mantiene los sistemas del mapa, las bases, los vehículos, NPC, las campañas, la tormenta y Shai-Hulud.

- Mantener el nombre **Dune Experience**.
- Trabajar únicamente en el place existente: `RobloxProyect/Dune Experience.rbxl`.
- No crear ni publicar otra Experience o Place.
- No rediseñar ni sustituir el mapa 3D, las bases ni los modelos del mundo.
- No duplicar sistemas de juego que ya existen en el servidor.
- No añadir tiendas, Robux, VIP, Game Passes, compras ni monetización. No están autorizados.
- No publicar el juego.
- No afirmar que algo funciona en Roblox Studio sin haberlo ejecutado y comprobado allí.
- No sobrescribir las modificaciones de `ArrakisServer.lua` dedicadas a las campañas, NPC, vehículos, tormentas o gusano. Los nuevos hooks de interfaz deben estar aislados y claramente delimitados.

La interfaz actual está construida en `RobloxProyect/src/ArrakisClient.lua`. Se puede reorganizar o rehacer, pero hay que mantener la comunicación con los RemoteEvents y atributos ya existentes.

## 1. Identidad visual

Diseñar una interfaz cinematográfica, legible y coherente con el universo de Dune. Debe parecer parte del mundo y no una plantilla genérica.

**Paleta por facción**
- Fremen: arena, marrón oscuro, verde oliva y acentos de cobre.
- Atreides: azul grisáceo, piedra clara y dorado discreto.
- Harkonnen: negro, gris industrial, rojo oscuro y luces rojas.

**Estilo general**
- Paneles oscuros semitransparentes, bordes finos y acentos sobrios.
- Tipografía legible con jerarquía clara. Evitar textos diminutos y bloques excesivos.
- Iconos consistentes, etiquetas visibles y estados seleccionados evidentes.
- Animaciones breves y funcionales. Nada debe bloquear el movimiento o la cámara.
- No depender solamente del color para comunicar estados: combinar color, icono y texto.

## 2. Pantalla de título y navegación

Crear una pantalla inicial con el título **DUNE** y la frase:

> Sobrevive en Arrakis. O muere en la arena.

Acciones:
- **Jugar**: inicia la partida y lleva a la selección de facción si todavía no se ha elegido una.
- **Mapa**: abre el mapa de Arrakis.
- **Personaje**: abre el aspecto del destiltraje y la ficha del personaje.
- **Equipo**: abre los recursos e inventario informativo.
- **Ajustes**: abre todas las opciones de configuración.
- **Volver al juego**: cierra el menú sin reiniciar al personaje.
- **Salir**: abrir el diálogo estándar de salida de Roblox cuando esté disponible. No intentar cerrar la aplicación con APIs no permitidas.

No mostrar una tienda comprable. Tampoco mostrar botones de VIP, Robux, Game Passes o Developer Products. Los destinos externos de la colección no se pueden activar hasta que Nina proporcione los PlaceIds exactos.

## 3. Selección de facción

Pantalla de tres tarjetas grandes, con ilustración o emblema y descripción breve:

**Fremen**
- Identidad visual: arena y verde oliva.
- Base y respawn: Sietch Tabr.
- Ganchos de Shai-Hulud: disponibles para Fremen mediante el atributo `WormHooks`.

**Atreides**
- Identidad visual: azul y dorado.
- Base y respawn: Arrakeen.
- Caladan es una zona visitable y sede de la casa.

**Harkonnen**
- Identidad visual: negro y rojo.
- Base y respawn: Pueblo Harko / Carthag.

Al pulsar una tarjeta, usar el RemoteEvent existente:

```lua
ReplicatedStorage.ArrakisEvent:FireServer("Faction", "Fremen")
ReplicatedStorage.ArrakisEvent:FireServer("Faction", "Atreides")
ReplicatedStorage.ArrakisEvent:FireServer("Faction", "Harkonnen")
```

El servidor decide el respawn y la campaña correspondiente. No resolver el respawn desde el cliente.

Mostrar qué facción está activa y permitir cambiar de facción desde el menú de pausa. El progreso de las otras campañas no se debe borrar al cambiar de casa.

## 4. HUD principal

Crear un HUD completo, adaptable y ordenado.

**Bloque de estado**
- Salud actual y barra de salud.
- Agua del destiltraje. El agua se recicla de forma ilimitada en el diseño actual.
- Especia disponible.
- Créditos del juego.
- Facción activa.

**Bloque de contrato**
- Número de misión, de 1 a 10.
- Título y descripción actual.
- Progreso numérico y barra.
- Tiempo restante real para completar la misión.
- Aviso claro cuando el plazo se acerque a cero y cuando la misión haya caducado.
- Número de contratos entregados.

Las tres cadenas tienen diez misiones diferentes y el servidor conserva el avance por facción. Leer estos atributos del jugador:
- `Mission`
- `MissionDescription`
- `MissionStep`
- `MissionProgress`
- `MissionTarget`
- `MissionStartedAt`
- `MissionDeadlineAt`
- `ContractsCompleted`

Para representar el tiempo restante, calcularlo usando `MissionDeadlineAt - os.time()`. No inventar el plazo en la interfaz.

**Orientación**
- Brújula con puntos cardinales.
- Región más cercana.
- Indicador de tormenta, aviso de Coriolis y estado de refugio.
- Indicador de vuelo cuando se esté pilotando.
- Indicador de montura cuando `WormRiding == true`.

**Avisos**
Mostrar los mensajes recibidos por el RemoteEvent. El cliente ya recibe:
- `Toast`: avisos breves del juego.
- `Mission`: cambio de objetivo.

No generar avisos duplicados ni tapar permanentemente el centro de la pantalla.

## 5. Mapa ilustrado de Arrakis y viaje rápido

Crear un mapa UI de aspecto ilustrado, no una lista simple de botones. Debe señalar al jugador en tiempo real usando su posición respecto a `ArrakisFoundation`.

Zonas y claves exactas para el servidor:

| Nombre visible | Clave de viaje |
|---|---|
| Cuenca de Hagga | `CuencaHagga` |
| Arrakeen | `Arrakeen` |
| Sietch Tabr | `SietchTabr` |
| Pueblo Harko / Carthag | `PuebloHarko` |
| Desierto Profundo / Erg | `DesiertoProfundo` |
| Caladan | `Caladan` |
| Refugios del desierto | `RefugiosDesierto` |
| Muralla Escudo | `MurallaEscudo` |

Al seleccionar una zona, enviar:

```lua
ReplicatedStorage.ArrakisEvent:FireServer("Travel", "Arrakeen")
```

Usar la clave exacta de la tabla para cada ubicación.

Reglas:
- El servidor tiene el cooldown de viaje de 60 segundos. La interfaz debe mostrar el tiempo restante, pero nunca sustituir la validación del servidor.
- Bloquear visualmente el viaje durante una tormenta activa o mientras el jugador esté montado en Shai-Hulud.
- Informar de la razón del bloqueo.
- No teletransportar localmente ni modificar la posición del personaje desde el cliente.
- Actualizar el icono del jugador sin recalcular el mapa a 60 FPS. Un intervalo de 0,25–0,5 s es suficiente.

## 6. Equipo e inventario

Crear una pantalla de equipo con:
- Especia y créditos.
- Facción y equipo actual.
- Ganchos Fremen cuando `WormHooks == true).
- Objetos de supervivencia y estado del destiltraje.
- Espacios visuales para futuros accesorios.

El inventario actual del servidor es **informativo**: todavía no existe un sistema general de objetos equipables con slots reales. No fingir que arrastrar un objeto lo equipa si no hay lógica de servidor que lo respalde. Se puede implementar el arrastre visual de los elementos de la interfaz, pero marcar los elementos todavía no funcionales como informativos o bloqueados.

No crear equipamiento ni objetos relacionados con armas.

## 7. Personaje y personalización del destiltraje

Crear una ficha del personaje con:
- Facción actual.
- Nombre de equipo y recursos.
- Vista del avatar.
- Selector de color primario y secundario del destiltraje.
- Vista previa inmediata del cambio.

Para que el color sobreviva al respawn y a la siguiente sesión, añadir un hook de servidor aislado:
- Acción propuesta: `SetSuitColors`.
- Argumentos: tabla con `Primary` y `Secondary` de tipo `Color3`.
- Validar tipos y límites en servidor.
- Guardar ambos colores en un DataStore de preferencias separado del progreso de misiones.
- Volver a aplicar los colores al cargar o reaparecer el personaje.
- No permitir que el cliente cambie atributos de otros jugadores.

Si se modifica `ArrakisServer.lua`, mantener el bloque de personalización separado y no reemplazar ni editar las campañas, el gusano o los NPC.

## 8. Menú de ajustes

Crear un menú de ajustes con secciones claras.

**Gráficos**
- Perfil visual: bajo, medio y alto.
- Activar/desactivar efectos locales no esenciales.
- No intentar escribir propiedades de Roblox que sean de solo lectura o no estén disponibles para scripts.
- No desactivar elementos que sean necesarios para distinguir señales de peligro o leer el HUD.

**Sonido**
- Volumen de música.
- Volumen ambiental.
- Volumen de efectos.
- Silenciar todo.
- Usar `SoundGroup` separados para cada categoría.
- Si todavía no hay un SoundId válido, mostrar el control preparado pero no indicar que ya hay audio reproduciéndose. Los assets de audio se integrarán cuando estén disponibles.

**Dificultad**
- Fácil.
- Normal.
- Difícil.
- Extremo.

La selección debe guardarse como preferencia. No alterar daño, salud, tormenta ni equilibrio del servidor sin coordinarlo primero con ChatGPT.

**Accesibilidad de color**
- Normal.
- Protanopia.
- Deuteranopia.
- Tritanopia.
- Alto contraste.

Los filtros con `ColorCorrectionEffect` son aproximaciones visuales, no una simulación médica exacta. Acompañarlos con iconos, textos y patrones que mantengan las señales comprensibles.

**Lectura**
- Escala de texto normal.
- Escala ampliada x1,35.
- Alto contraste.
- Modo simplificado con frases breves y menos texto secundario.

**Guardar**
- Botón Guardar ajustes.
- Confirmación visual de guardado.
- Botón Restaurar valores predeterminados.
- No mostrar confirmación de guardado hasta que el servidor responda.

Para persistir las preferencias, añadir una acción de servidor aislada:
- `SaveUISettings`: tabla validada con gráficos, volumen, dificultad, modo de color y lectura.
- Usar un DataStore independiente llamado, por ejemplo, `DuneExperienceUISettings_v1`.
- No mezclar ni reemplazar el DataStore de las campañas.
- Al cargar las preferencias, el servidor puede notificar al cliente con `ArrakisEvent:FireClient(player, "UISettings", settings)`.

## 9. Controles de juego y accesibilidad móvil

Mantener controles equivalentes en PC y móvil.

Controles existentes que la interfaz debe respetar:
- `M`: mapa.
- `I`: equipo/inventario.
- `T`: accesibilidad.
- `Q`: destiltraje.
- `G`: escudo.
- `LeftShift`: esquiva.
- Espacio y Control izquierdo: subir/bajar en vehículos aéreos compatibles.
- WASD y Espacio: dirección y desmontaje de Shai-Hulud cuando `WormRiding == true`.

Acciones de servidor disponibles:
- `Water`
- `Shield` con booleano.
- `Dodge`
- `Flight` con valor numérico entre -1 y 1.
- `WormSteer` con `Vector3` de dirección.
- `WormDismount`
- `Faction` con una de las tres facciones.
- `Travel` con una de las ocho claves de región.

Para móvil:
- Botones táctiles con tamaño cómodo.
- Botón de mapa, equipo, destiltraje, escudo y esquiva.
- Controles de ascenso/descenso solo cuando se esté pilotando un vehículo aéreo.
- Controles de dirección de gusano solo cuando el atributo `WormRiding` sea verdadero.
- Evitar solapar botones con el joystick estándar de Roblox, el chat o los controles de cámara.
- Usar zonas seguras de pantalla y tamaños escalables.
- Ninguna función esencial puede depender de hover.

## 10. Contrato técnico ya existente

**RemoteEvent**
`ReplicatedStorage.ArrakisEvent`

**Eventos cliente → servidor**
- `Faction`, `Travel`, `Water`, `Shield`, `Dodge`, `Flight`, `WormSteer`, `WormDismount`.

**Eventos servidor → cliente**
- `Toast`
- `Mission`

**Atributos del jugador que puede leer la interfaz**
- `Faction`, `Equipment`, `Spice`, `Water`, `Credits`, `ContractsCompleted`.
- `Mission`, `MissionDescription`, `MissionStep`, `MissionProgress`, `MissionTarget`, `MissionStartedAt`, `MissionDeadlineAt`.
- `Storm`, `Shielding`, `Dodging`, `NightSurvived`.
- `WormHooks`, `WormRiding`.
- Para campañas separadas, el servidor expone atributos como `CampaignStep_Fremen`, `CampaignProgress_Fremen` y `CampaignStartedAt_Fremen`, y equivalentes para Atreides y Harkonnen.

**No usar desde el cliente**
- `ArrakisMissionAction`: es un BindableEvent interno del servidor.
- No llamar funciones de DataStore desde LocalScripts.
- No otorgar créditos, especia, misiones, facciones o recompensas desde el cliente.
- No mover al jugador para simular viaje rápido.

## 11. Organización recomendada

Mantener la interfaz modular. Como mínimo:
- Controlador de pantalla y navegación.
- HUD.
- Mapa de Arrakis.
- Selección de facción.
- Inventario y personaje.
- Ajustes y accesibilidad.
- Control táctil.
- Adaptador pequeño para `ArrakisEvent`.

Evitar un único LocalScript gigantesco. Desconectar señales al destruir paneles, no crear interfaces duplicadas al reaparecer y evitar bucles de actualización innecesarios.

## 12. Criterios de aceptación

La interfaz se considera terminada cuando:
- Las pantallas principales están completas y no hay paneles vacíos.
- Seleccionar una facción llama al servidor y refleja la casa activa.
- HUD y contrato se actualizan por cambios de atributos.
- El temporizador de misión usa la fecha real del atributo `MissionDeadlineAt`.
- El mapa muestra la posición del jugador y llama a las ocho rutas correctas.
- El cooldown, la tormenta y el estado de montura se muestran de forma coherente.
- Equipo e inventario no simulan funciones de objetos que todavía no existen.
- El selector de color del destiltraje se aplica y se guarda si se ha integrado el hook de servidor.
- Los ajustes se aplican y se guardan si se ha integrado el hook de servidor.
- El modo accesible funciona en PC y móvil.
- No hay botones de monetización, VIP ni compras.
- No se duplican eventos, interfaces ni conexiones al reaparecer.
- No se han alterado las campañas, las bases, los vehículos ni la lógica de Shai-Hulud.

Guardar únicamente capturas reales de Roblox Studio en `assets/capturas-funcionamiento/`. No crear capturas simuladas ni dar por comprobada una función que solo esté escrita en el código.
