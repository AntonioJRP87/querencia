# Tareas 008b — Juego, medición y jugador de prueba
Hija de specs/008-integracion-prueba-vertical. Plan: secciones D, E y F. Rama: feat/008b-integracion-juego-medicion (tras mergear 008a). Textos ARB: es y en.

- [x] **T1. `AtlasLoader`.** RF-22, 23, 27
  - Hecho cuando: decodifica los atlas, cuenta bytes (w×h×4) y `dispose()` los libera; tests con atlas pequeños generados en memoria.
- [x] **T2. `AnimalSpriteComponent` y `GroundShadowComponent`.** RF-2, 3, 5, 7
  - Hecho cuando: tests de componente de rect del atlas, 1 px = 0,5 px lógicos, posición redondeada, pivote al pie y sombra elíptica 70 % × 35 % con 35 % de opacidad bajo el actor.
- [x] **T3. `AnimalActor`, recorte y perro real en `ControlsGame`.** RF-6, 8, 9, 16
  - Hecho cuando: `ControlsGame` acepta el arte opcional y pone el perro real con «Acariciar» intacto; no pinta fuera de vista con margen de 1 tile pero la lógica sigue; pausa en segundo plano; tests 004/005 sin cambios en verde.
- [x] **T4. Gallinas en el mapa grande.** RF-17, 18, 19
  - Hecho cuando: `HenComponent` ejecuta `HenBrain` con el `dt` del motor; N gallinas sin solapar; test de harness con 30 animales.
- [x] **T5. Bloc, carga, contador y textos.** RF-17, 20, 22, 24 [DEV]
  - Hecho cuando: `ControlsTestBloc` con Loading/Ready/Failed (carga > 2 s informada), contador solo dev con claves ARB con parámetros (`flutter gen-l10n` lo ejecuta el usuario), error de modelo con su nombre; `bloc_test` en verde.
- [x] **T6. Sonda de rendimiento y escenas de medición.** RF-24, 25, 26, 27
  - Hecho cuando: `FrameProbe` (calentamiento 5 s, captura 20 s, 3 repeticiones, media y p95 separando lógica y dibujo, Stopwatch de `core/time`) y `MeasurementBloc` con tests; escenas de 1/10/20/30 animales seleccionables en dev.
- [x] **T7. Jugador humanoide: modelo y manifiesto.** RF-30
  - Hecho cuando: `models/test-player.json` (lienzo 1024, 2 tiles, idle/walk/run, bucle) y malla en `models/test_player/` con comprobaciones de medidas pasando en el CI.
- [x] **T8. Jugador humanoide: armazón, animaciones y job.** RF-30, 32
  - Hecho cuando: armazón y animaciones exportan, el job `test-player` (60 min) sale verde en `sprites-export-vertical.yml`, la lámina conjunta lleva la barra de 2 tiles y se mide el coste del lienzo 1024.
- [x] **T9. Revisión de arte del jugador y `PlayerArtComponent`.** RF-31, 32
  - Hecho cuando: el usuario aprueba el arte (máx. 3 rondas); el jugador real sustituye al provisional en dev; arte sincronizado con el script.
- [x] **T10. Informe de medición y cierre.** RF-25 a 29, 23, 31, 33
  - Hecho cuando: `docs/medicion-prueba-vertical.md` con las 4 escenas, fps p95 y memoria en el emulador Pixel (móvil de gama media pendiente), ciclos abrir/cerrar, carga, peso, opciones y estimación del peor caso; comentario de aprobación del usuario en QUER-33; QUER-152 y QUER-33 a Listo tras mergear.
  - Estado (10 dic 2026): informe escrito; aprobación del arte comentada en QUER-33 (RF-33). Pendiente fuera de esta spec: medición en móvil de gama media; coste de GPU del jugador de 1024 px (el de CPU y el del contador están medidos en el informe).
