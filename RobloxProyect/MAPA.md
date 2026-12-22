# Mapa de Dune Experience

## Dirección de arte

El mapa se genera desde `src/BuildArrakisMap.lua` ejecutándolo en Roblox Studio, en modo Edición, mediante la Command Bar. El generador es idempotente: sustituye únicamente la carpeta visual `ArtPass_02` y los placeholders visuales conocidos. Conserva los marcadores, los spawns de las facciones y los sistemas de juego.

**Importante:** el script está escrito en GitHub, pero no se ha ejecutado ni inspeccionado aún dentro de Roblox Studio. No marcar el mapa como terminado hasta hacerlo.

## Composición según el PDF

- **Cuenca de Hagga:** gran cuenca de impacto, anillos erosionados y lecho mineral.
- **Arrakeen:** ciudad monumental de piedra, palacio brutalista escalonado, patios, barrios de arenisca, puerto y hangares de ornitópteros. Incluye una presencia Atreides y espacios para las facciones.
- **Sietch Tabr:** asentamiento Fremen excavado en acantilado, boca de cueva, sala común, cámaras y cisternas.
- **Carthag / Pueblo Harko:** capital industrial oscura, palacio de fundición, cúpulas estriadas, chimeneas, tuberías y señalización roja.
- **Erg / Desierto Profundo:** dunas largas y conectadas, campo de especia, cosechadora y rutas de exploración.
- **Refugios del desierto:** plataforma de aterrizaje y bunker anti-tormenta con volumen seguro.
- **Caladan:** isla costera, agua, fortaleza octogonal de piedra oscura, patio y vegetación.
- **Muralla Escudo:** herradura de cañones, estratos rocosos y pasos naturales.

## Vehículos escritos en las fuentes

`ArrakisActivities.lua` crea en ejecución:
- Ornitóptero pilotable.
- Rover del desierto.
- Sandbike rápido.
- Cosechadora de melange pilotable, con cabina y boca recolectora.
- Nave grande con cubierta transitable, puente de mando y tres asientos de pasajeros.

La nave y la cosechadora tienen control de elevación previsto en el servidor. La boca recolectora de la cosechadora puede recoger fragmentos de melange al pasar sobre ellos y el servidor incrementa el recurso y el progreso de misión. La Sandbike tiene una silueta independiente de dos ruedas. La física, los asientos, las colisiones y la estabilidad todavía requieren prueba en Studio.

## NPC y población

El servidor genera NPC aliados y comerciantes en las bases, patrullas en Pueblo Harko y habitantes civiles neutrales en cuatro núcleos: Arrakeen, Sietch Tabr, Pueblo Harko y Caladan. Los civiles están marcados como no combatientes y recorren puntos cercanos mediante PathfindingService.

## Shai-Hulud

El thumper atrae un gusano articulado de 20 segmentos con una estela de arena. El prompt de montura solo permite montar a una persona Fremen con el atributo `WormHooks`. WASD cambia la dirección del recorrido y Espacio desmonta. Se generan tres cubiertas rocosas en el Erg; el servidor reconoce su volumen interior, el bunker y el interior de la nave como refugios para sobrevivir al paso del gusano. Hay que comprobar en Studio su escala, trayectoria, posición del jinete, colisiones y coste de partículas.

## Tormenta de Coriolis

El servidor programa tormentas solo durante la noche, con probabilidad por noche, aviso previo de 30 segundos, una duración de 90 segundos y partículas de arena distribuidas en el mapa. La atmósfera cambia mientras dura el evento. El daño y la protección del refugio continúan validados por el servidor.

## Ejecución del mapa visual

1. Abrir `RobloxProyect/Dune Experience.rbxl` en Roblox Studio.
2. Entrar en modo Edición, no en Play.
3. Abrir `RobloxProyect/src/BuildArrakisMap.lua`.
4. Copiar todo el script y pegarlo en la Command Bar.
5. Ejecutarlo una vez. Debe aparecer el mensaje `ArtPass_02 generado`.
6. Guardar con Ctrl+S en el mismo `.rbxl`.

Se puede volver a ejecutar: sustituye solo su capa visual y los placeholders conocidos.

## Validación pendiente

Revisar el mapa desde varias alturas, los accesos e interiores, la escala de las bases y la continuidad de las dunas. Después probar los vehículos, NPC, tormenta, gusano y teletransportes en Play. Guardar capturas auténticas solo después de comprobar cada sistema en `assets/capturas-funcionamiento/`.
