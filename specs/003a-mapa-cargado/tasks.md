# Tareas 003a — Mapa cargado y validado
Estado: aprobado (3 dic 2026). Spec: specs/003a-mapa-cargado/spec.md · Plan: specs/003a-mapa-cargado/plan.md · Rama: feat/003a-mapa-cargado (desde develop).

Orden de dependencia: T1 → T2 → … → T8. Cada tarea: tests primero (en rojo), código, `flutter test` en verde, `flutter analyze` sin avisos, `dart format`, commit y parar. Las marcadas [DEV] requieren un comando que ejecutas tú (`flutter pub get`, `flutter gen-l10n`) o una comprobación manual. Los estados, eventos y entidades llevan freezed (`dart run build_runner build --delete-conflicting-outputs` lo ejecuto yo y los `.freezed.dart` se versionan). Los tests no usan el paquete de recursos real de `assets/tiles/` (con `flavors: [dev]` `flutter test` no lo incluye): usan `FakeAssetBundle` o leen del disco. El dominio no importa Flutter, y `lib/game` no importa `data` ni `presentation`. Los textos visibles solo en ARB (es, en).

## Reglas, datos y dominio

- [x] **T1. [DEV] Dependencias y reglas del mapa.** Añadir `flame_tiled` 3.1.2 y `tiled` 0.11.1 a `pubspec.yaml` (tú ejecutas `flutter pub get`). Crear `assets/data/map_rules.json` (`tileWidth` 128, `tileHeight` 64, `renderScale` 2, `testObjectBaseTiles` 0,5) y `schemas/map_rules.schema.json`, añadir `DesignCollection.mapRules` y ajustar los tests de datos de diseño de 8 a 9 archivos. RF-17, RF-21
  - Hecho cuando: `flutter pub get` añade solo `flame_tiled`, `tiled`, `xml`, `archive`, `posix` y `petitparser` y no cambia ningún otro paquete; `flutter analyze` sin avisos; el test de CI de datos valida los 9 archivos y falla si `map_rules.json` incumple su esquema (por ejemplo `renderScale` 0 o un campo que sobra); `ValidateDesignData` valida las 9 colecciones y el arranque sigue en verde.

- [x] **T2. Entidades del mapa y proyección isométrica.** Crear en `features/map/domain` `MapPoint`, `MapRules`, `MapObject`, `CollisionShape`, `MapDocument` y `WorldMap` (freezed, en tiles) y `IsometricProjection` (de tiles a pantalla y su inversa). RF-2, RF-4
  - Hecho cuando: los tests comprueban la ida y la vuelta con varios puntos, las esquinas de un mapa de 12 × 12 con tile lógico 128 × 64 ((0,0)→(768,0), (12,0)→(1536,384), (0,12)→(0,384), (12,12)→(768,768)), la igualdad por valor de las entidades, y el test de capas confirma que el dominio no importa Flutter ni `data`.

- [x] **T3. Colisión: geometría y empuje.** Crear la parte de `CollisionResolver` que decide si un círculo solapa un polígono y lo empuja fuera por el borde más cercano. RF-13, RF-14, RF-15
  - Hecho cuando: los tests cubren círculo libre (no cambia), círculo que solapa un rectángulo (sale por el lado más corto), centro dentro de un polígono (sale por el borde más cercano), polígono cóncavo, dos formas solapadas tratadas como una, forma más pequeña que el círculo (bloquea igualmente) y sin formas (vacío).

- [x] **T4. Colisión: recorrido por pasos, límites y `MoveOnMap`.** Completar el movimiento (pasos de medio radio, límites del mapa, 4 pasadas, «sin salida devuelve la posición anterior») y crear el caso de uso `MoveOnMap`. RF-14, RF-15, RF-16
  - Hecho cuando: los tests cubren movimiento libre (llega al destino), contra una pared (se detiene en el borde), en diagonal contra una pared (desliza por el lado libre), rozar una esquina sin atascarse, un salto largo sobre una forma fina de 0,1 tiles (no la atraviesa), destino fuera del mapa (se queda en el borde), sin salida (no se mueve) y `MoveOnMap` con y sin formas devolviendo `Right`.

- [x] **T5. Validador del mapa.** Crear `MapValidator`: devuelve todas las incidencias de un `MapDocument` (isométrico; tile del archivo = tile lógico × escala, 256 × 128; capas `suelo`, `objetos` y `colisiones`; imágenes que faltan; formas con al menos 3 puntos; objetos con imagen; con `requiereInicio`, que exista `inicio` y no esté bloqueado). RF-17, RF-18
  - Hecho cuando: los tests cubren mapa válido (sin incidencias), cada comprobación con su incidencia (archivo, capa o campo y motivo), varias a la vez, capa de colisiones vacía válida y mapa sin objetos válido.

## Datos

- [x] **T6. Lectura del archivo del mapa.** Crear `map_document_parser` en la capa de datos: lee con `tiled` el texto de un mapa y una comprobación «¿existe esta imagen?» y produce el `MapDocument` (posiciones y polígonos en tiles, punto `inicio`). RF-4, RF-17, RF-18
  - Hecho cuando: con mapas de ejemplo en texto, los tests comprueban capas, objetos, rectángulos y polígonos convertidos a tiles (se divide por la altura del tile del archivo), el punto `inicio`, las imágenes que faltan según la comprobación recibida, un XML roto o vacío como incidencia del archivo («is not valid TMX»), y que mover un objeto de sitio en el texto cambia su base (RF-4).

- [x] **T7. Repositorio y `LoadMap`.** Crear `MapRulesSource`, `AssetMapSource`, `MapRepositoryImpl` (todo dentro de `guard`) y el caso de uso `LoadMap` (lee reglas y documento, valida y construye el `WorldMap`). RF-17, RF-18, RF-19
  - Hecho cuando: los tests con mocktail y un `FakeAssetBundle` cubren éxito, incidencias de varios tipos juntas, archivo ausente como incidencia, reglas ilegibles o con un valor inválido como incidencia, con y sin `requiereInicio`; y un test lee el `map_rules.json` real del disco y obtiene las reglas esperadas.

- [x] **T8. Mapa de prueba y test de CI de mapas.** Crear en `assets/tiles/` `mapa_prueba.tmx` (12 × 12, tile del archivo 256 × 128, capas `suelo`, `objetos` y `colisiones`), su conjunto de tiles y las imágenes provisionales (casa y árbol), con una zona bloqueada rectangular, otra poligonal, un camino libre y el punto `inicio`; declarar `assets/tiles/` solo para el sabor dev en `pubspec.yaml`. RF-1, RF-21
  - Hecho cuando: un test de CI lee del disco todos los `.tmx` de `assets/tiles/` y los valida con el mismo lector y validador y pasa; comprueba los elementos de RF-1 (casa, árbol, un rectángulo, un polígono, `inicio` libre y puntos libres delante y detrás de la casa); una copia rota (tile de otro tamaño, capa que falta, imagen ausente) falla con archivo, capa y motivo; y un `flutter build apk --flavor dev` incluye `assets/tiles/` y el de `prod` no (si el sabor no filtra, se documenta y se incluye en ambos).

## Relación con Jira
| Subtarea | Tareas |
|---|---|
| QUER-153 Plantilla de mapa en Tiled | T1, T5, T6, T7, T8 |
| QUER-154 Carga y ordenación por profundidad | T2 (proyección) |
| QUER-155 Capa de colisiones | T3, T4 (regla de movimiento) |

## Tamaño
8 tareas. Esta parte termina sin pantalla: se comprueba con tests y con el test de CI de mapas. El mapa en pantalla es la spec 003b.
