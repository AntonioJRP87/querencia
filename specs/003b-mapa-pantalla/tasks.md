# Tareas 003b — Mapa en pantalla
Estado: aprobado (3 dic 2026). Spec: specs/003b-mapa-pantalla/spec.md · Plan: specs/003b-mapa-pantalla/plan.md · Rama: feat/003b-mapa-pantalla (desde develop con 003a ya integrada).

Orden de dependencia: T1 → T2 → … → T6. Usa los casos de uso `LoadMap` y `MoveOnMap`, las entidades, la proyección y el mapa de prueba de 003a. Cada tarea: tests primero (en rojo), código, `flutter test` en verde, `flutter analyze` sin avisos, `dart format`, commit y parar. Las marcadas [DEV] requieren un comando que ejecutas tú (`flutter pub get`, `flutter gen-l10n`) o una comprobación manual. Los estados, eventos y entidades llevan freezed (`dart run build_runner build --delete-conflicting-outputs` lo ejecuto yo y los `.freezed.dart` se versionan). Los tests no usan el paquete de recursos real de `assets/tiles/` (con `flavors: [dev]` `flutter test` no lo incluye): usan `FakeAssetBundle` o leen del disco. El dominio no importa Flutter, y `lib/game` no importa `data` ni `presentation`. Los textos visibles solo en ARB (es, en).

## Juego

- [x] **T1. Orden de dibujado y cámara (funciones puras).** Crear en `lib/game/map` `depth_priority.dart` (prioridad a partir de la base y del orden) y `camera_fit.dart` (zoom y centro para que quepa el mapa entero). RF-3, RF-7, RF-10
  - Hecho cuando: los tests comprueban que más abajo en pantalla tiene más prioridad, que un empate se resuelve siempre igual y deja al objeto de prueba delante, y que el mapa de 12 × 12 cabe entero y sin deformarse en 16:9, 18:9 y 20:9; y el test de capas confirma que `lib/game` no importa `data` ni `presentation`.

- [x] **T2. Juego: suelo y objetos del mapa.** Crear `MapGame` y `MapObjectComponent`: dibuja el suelo con `flame_tiled` (tile de destino 128 × 64, prioridad −1), crea un componente por objeto del mapa anclado abajo al centro en su base y con la prioridad de su base, y ajusta la cámara. RF-2, RF-3, RF-4, RF-7, RF-8
  - Hecho cuando: con un `FakeAssetBundle` que sirve un mapa mínimo y una imagen, un test de juego comprueba un componente por objeto en la posición proyectada de su base, el suelo por detrás de todos, los objetos ordenados por prioridad, la cámara ajustada y que se reajusta al cambiar el tamaño del lienzo.

- [x] **T3. Objeto de prueba, arrastre y colisiones en el juego.** Crear `TestObjectComponent` (cápsula provisional de 1,5 tiles de alto, base de 0,5) y el arrastre: convierte el dedo a mapa, llama a `MoveOnMap` con «el último destino gana» y recalcula la prioridad al moverse. RF-9, RF-11, RF-12, RF-14, RF-15, RF-16
  - Hecho cuando: los tests de juego comprueban que el objeto empieza en `inicio`, que arrastrar lo mueve, que no atraviesa una zona bloqueada, que desliza por el lado libre, que no sale del mapa, que dos arrastres seguidos no se solapan (gana el último), y que al pasar por delante o por detrás de un objeto del mapa su prioridad cambia de lado.

## Interfaz, navegación y cierre

- [x] **T4. [DEV] Bloc, página y pantalla de error.** Crear `MapTestBloc` (`MapTestOpened`; `MapTestLoading`, `MapTestReady`, `MapTestFailed`), `MapTestPage`, `MapTestRoute` y `MapErrorView`, y las claves ARB `mapTestOpen`, `mapTestLoading`, `errorMapTitle` y `errorMapBody` en es y en; tú ejecutas `flutter gen-l10n`. RF-5, RF-18, RF-19, RF-20, RNF-3
  - Hecho cuando: los tests con bloc_test cubren cargando → listo, cargando → fallo con las incidencias registradas con el logger y fallo de otro tipo; los de widget comprueban la página en cada estado (el juego sustituido por un marcador), el error en dev con la lista «archivo · capa · motivo» y en prod genérico sin detalles, en es y en y sin desbordes al 150 %; y pasa el test de paridad de claves.

- [x] **T5. Ruta, botón y registro solo en dev.** Añadir `RouteNames.mapTest` y `RoutePaths.mapTest` (`/map-test`, fuera de `RouteNames.all`), `register_map_test.dart` (repositorio, fuentes y casos de uso perezosos y el Bloc como factoría), y en `register_debug_tools.dart` la ruta (con los detalles técnicos activados) y el botón «Abrir mapa de prueba» en los controles de la pantalla de prueba; ampliar el test del grafo de `main_prod`. RF-5, RF-6
  - Hecho cuando: el test del contenedor comprueba que dev registra el mapa, su ruta y su botón y que prod no; el test del grafo confirma que `main_prod` no alcanza `lib/features/map/`, `lib/game/map/` ni `register_map_test.dart` y que `main_dev` sí; y un test de widget comprueba que pulsar el botón en dev abre la página del mapa.

- [x] **T6. [DEV] Verificación manual y cierre.** Pruebas en el emulador en horizontal con `flutter run --flavor dev -t lib/main_dev.dart` y cierre de la spec. Yo actualizo MEMORY.md. RF-1 a RF-16, RF-19, RF-20, RNF-1, RNF-2
  - Hecho cuando: el mapa de prueba se ve entero y sin deformar; el objeto de prueba, arrastrado, pasa por delante y por detrás de la casa y del árbol con el orden correcto; se detiene ante las zonas bloqueadas, desliza por el lado libre y no sale del mapa; con el medidor de rendimiento en `--profile` va a unos 60 fps y el mapa se abre en menos de 2 s; un mapa roto (copia temporal) muestra archivo, capa y motivo en dev; el sabor prod no ofrece el mapa; el archivo se abre y se puede editar en Tiled; y `flutter analyze`, `dart format --set-exit-if-changed .` y `flutter test` pasan con la cobertura mínima.

## Relación con Jira
| Subtarea | Tareas |
|---|---|
| QUER-154 Carga y ordenación por profundidad | T1, T2 |
| QUER-155 Capa de colisiones | T3 (en pantalla) |
| Transversales (interfaz, registro y cierre) | T4, T5, T6 |

## Tamaño
6 tareas. La verificación manual en el emulador y el cierre de QUER-34 están aquí.
