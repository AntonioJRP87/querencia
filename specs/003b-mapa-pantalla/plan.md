# Plan 003b — Mapa en pantalla
Estado: aprobado (3 dic 2026). Spec: specs/003b-mapa-pantalla/spec.md. Rama: feat/003b-mapa-pantalla. Sin código en esta fase.

Derivado del plan maestro specs/Mapa/plan.md (aprobado el 3 dic 2026), que sigue siendo la referencia de las decisiones comunes. Los apartados copiados conservan su numeración original; los recortes indican lo que se difiere a la otra parte.

## Alcance
Dibujar el mapa de prueba, ordenarlo por profundidad, mover el objeto de prueba con el dedo respetando las colisiones, la pantalla de error del mapa, el acceso desde la pantalla de prueba y todo el cableado solo para el sabor dev. Cubre RF-2, RF-3, RF-5 a RF-12, RF-14 a RF-16 (en pantalla), RF-19, RF-20 y RNF-1 a RNF-4. Subtareas de Jira: QUER-154 y QUER-155 en pantalla.

## Estado de partida
Parte de `develop` con 003a integrada: reglas, entidades, proyección, `MapValidator`, `LoadMap`, `MoveOnMap`, el mapa de prueba y las dependencias `flame_tiled` y `tiled` ya instaladas. Existe la pantalla de prueba con su hueco de controles de dev (`FlavorExtensions.homeTestControls`) y `register_debug_tools.dart`.

> **Recorte en esta parte:** el dominio, la capa de datos, las reglas y el mapa de prueba son de 003a y aquí solo se usan. Las claves ARB y el botón son de esta parte.

# Plan técnico

## 1. Fuera del código Dart
| Qué | Detalle | RF |
|---|---|---|
| Claves ARB (es, en; mismas claves) | `mapTestOpen`, `mapTestLoading`, `errorMapTitle`, `errorMapBody`. La pantalla de error reutiliza `errorDesignDataItem` («archivo · capa · motivo»), `errorDesignDataWholeFile` y, para prod, `errorGenericTitle` y `errorGenericBody` | RF-5, RF-19, RF-20, RNF-3 |
| Esquema de Drift | Sin cambios | — |

## 4. Presentación — `lib/features/map/presentation`
| Archivo | Responsabilidad | RF |
|---|---|---|
| `bloc/map_test_event.dart` | `MapTestOpened(fileName)` | RF-5 |
| `bloc/map_test_state.dart` | `MapTestLoading`, `MapTestReady(WorldMap)`, `MapTestFailed(Failure)` (freezed) | RF-2, RF-19, RF-20 |
| `bloc/map_test_bloc.dart` | Llama a `LoadMap`; si falla con incidencias las **registra todas** con el logger y emite el fallo (RF-18) | RF-18 |
| `pages/map_test_page.dart` | Pinta el estado (tabla de abajo) | RF-2, RF-19, RF-20 |
| `pages/map_test_route.dart` | Crea el Bloc, lo arranca con el mapa de prueba y construye el juego a partir del `WorldMap` | RF-5 |
| `widgets/map_error_view.dart` | `ErrorPage` con la lista «archivo · capa · motivo» si `showTechnicalDetails`, genérica si no | RF-19, RF-20 |

| Estado | Qué muestra |
|---|---|
| `MapTestLoading` | Indicador de carga y «Cargando el mapa…» |
| `MapTestReady` | El juego a pantalla completa con el mapa de prueba; flecha para volver |
| `MapTestFailed` con incidencias | En dev, `errorMapTitle`, `errorMapBody` y una línea por incidencia. En prod, la pantalla genérica sin detalles |
| `MapTestFailed` de otro tipo | Pantalla genérica en ambos sabores |

## 5. Juego — `lib/game/map` (solo llama a casos de uso; RF-2, 3, 7 a 12)
| Archivo | Responsabilidad |
|---|---|
| `map_game.dart` | `FlameGame` del mapa: carga el suelo con `flame_tiled` (tile de destino 128 × 64), crea los objetos del mapa, añade el objeto de prueba, ajusta la cámara y recibe el arrastre. Recibe el `WorldMap` y `MoveOnMap` por constructor; no lee datos ni hora |
| `camera_fit.dart` | Función pura: zoom y centro para que el mapa entero quepa en el lienzo (RF-3) |
| `depth_priority.dart` | Función pura: prioridad de dibujado a partir de la base y del orden (RF-7, RF-10) |
| `components/map_object_component.dart` | Imagen de un objeto del mapa, anclada abajo al centro en su base, con la prioridad de su base |
| `components/test_object_component.dart` | Objeto de prueba provisional (cápsula de 1,5 tiles de alto con base de 0,5): su posición es la base, su prioridad se recalcula al moverse (RF-9, RF-11) |

## 6. Navegación y DI (solo dev; RF-5, RF-6)
- `core/router/route_names.dart`: `RouteNames.mapTest` y `RoutePaths.mapTest` (`/map-test`), **fuera** de `RouteNames.all`, como `/debug`.
- `core/di/register_map_test.dart` (nuevo): repositorio, fuentes y casos de uso como singletons perezosos; `MapTestBloc` como factoría. Lo llama `register_debug_tools.dart`, que además añade la ruta (con `showTechnicalDetails` a verdadero) y el botón «Abrir mapa de prueba» en los controles de la pantalla de prueba. `main_prod` no importa nada de esto.
- `test/architecture/main_prod_graph_test.dart`: se añaden como solo-dev `lib/features/map/`, `lib/game/map/` y `register_map_test.dart`.

## 7. Lógica no trivial
**Prioridad de dibujado.** Un objeto está más cerca de la cámara cuanto mayor es `tx + ty` de su base (más abajo en pantalla).
```
prioridad(base, orden) = round((base.tx + base.ty) * 1000) * 65536 + orden
orden = posición del objeto en la capa de objetos (0, 1, 2…); el objeto de prueba = nº de objetos
```
El suelo lleva prioridad −1. Las prioridades son únicas, así que un empate de altura se resuelve siempre igual y el objeto de prueba queda delante (RF-10). Al mover el objeto de prueba se recalcula su prioridad y Flame reordena (RF-9).

**Cámara.** `zoom = min(ancho_lienzo / ancho_mapa, alto_lienzo / alto_mapa) * 0,95`, con `ancho_mapa = (M_x + M_y) * W/2` y `alto_mapa = (M_x + M_y) * H/2`, y centro en el punto medio de esa caja. Se recalcula al cambiar el tamaño del lienzo (RF-3). Para 12 × 12 la caja mide 1536 × 768 y cabe en 16:9 y en 20:9.

**Arrastre del objeto de prueba.**
```
al arrastrar(posición en pantalla):
  objetivo = aMapa(pantallaAMundo(posición))
  si hay un movimiento en curso: guardar objetivo como «el último» y salir
  en curso = verdadero
  repetir: pos = esperar MoveOnMap(mapa, objeto.pos, objetivo);  objeto.pos = pos
           objetivo = el último guardado (si hay uno nuevo) o terminar
  en curso = falso
```
El movimiento es asíncrono (casos de uso), así que solo cuenta el último destino y nunca se solapan dos movimientos.

## Mapa RF → parte del plan
| RF | Dónde |
|---|---|
| RF-2, RF-3 | §5 `map_game`, `camera_fit`; §7 cámara y proyección (003a) |
| RF-5, RF-6 | §6 ruta, botón y registro solo dev; test del grafo de `main_prod` |
| RF-7 a RF-10 | §5 `depth_priority`; §7 prioridad |
| RF-11, RF-12 | §5 `test_object_component` y arrastre |
| RF-14 a RF-16 | En pantalla: arrastre con `MoveOnMap` (003a) y el objeto de prueba |
| RF-19, RF-20 | §4 `MapTestBloc`, `MapErrorView` |
| RNF-1, RNF-2 | Comprobación manual en el emulador (modo profile) y tiempos de la carga |
| RNF-3 | §1 claves ARB; tests de widget al 150 % |
| RNF-4 | Tests de widget, Bloc y juego; comprobador de cobertura ya bloqueante |

## Decisiones técnicas aplicables (con alternativa descartada)
2. **El suelo lo dibuja `flame_tiled`; los objetos son componentes propios.** `flame_tiled` no dibuja las capas de objetos (su capa de objetos «no hace nada» al renderizar), y para ordenar por profundidad cada objeto debe ser un componente. Descartado: dibujar casas y árboles en capas de tiles, porque no se pueden intercalar con el objeto de prueba.
3. **Orden de dibujado con la prioridad de Flame** y una clave única. Descartado: ordenar a mano cada imagen, que duplica lo que el motor ya hace.
8. **Todo solo dev**, por el mismo mecanismo que las herramientas de depuración (`FlavorExtensions`) y vigilado por el test del grafo. Por eso RF-20 (error genérico en prod) se comprueba con un test de widget con el indicador apagado: en prod aún no hay ningún mapa que abrir (RF-6). Cuando existan zonas reales, esas piezas pasan al código común.
9. **`lib/game/map` importa del dominio la proyección y los tipos del mapa**; solo el movimiento pasa por un caso de uso. Descartado: envolver cada función pura en un caso de uso, que añadiría esperas a cada fotograma sin ganar nada. Si el revisor prefiere la lectura estricta del principio 3, se envuelven sin cambiar nada más.
10. **El movimiento es un caso de uso asíncrono por evento de arrastre,** con «último destino gana». Descartado: calcularlo de forma síncrona en el juego, que sacaría una regla de juego de los casos de uso.

## Estrategia de tests (mocktail y bloc_test; éxito, error y vacío)
Soporte nuevo: un `FakeAssetBundle` ya existe; se añaden mapas de ejemplo en texto (válidos y rotos) y `FakeMapRepository`.
| Qué | Tests | RF |
|---|---|---|
| `depthPriority` | Más abajo, más prioridad; empate con orden fijo; el objeto de prueba delante en empate | RF-7, RF-10 |
| `MapTestBloc` (bloc_test) | Cargando → listo; cargando → fallo con las incidencias registradas; fallo de otro tipo | RF-18 a RF-20 |
| Widget | `MapErrorView`: dev con detalle y prod genérica, es y en, sin desbordes al 150 %; página en cada estado con el juego sustituido por un marcador | RF-19, RF-20, RNF-3 |
| Juego | Con el juego creado a mano en un `testWidgets`: orden de los componentes por prioridad y recálculo al mover; el arrastre mueve el objeto de prueba; `camera_fit` para 16:9 a 20:9 | RF-3, RF-9, RF-11, RF-12 |
| Test de capas y de `main_prod` (ampliación) | El grafo de `main_prod` no alcanza `features/map`, `game/map` ni `register_map_test` | RF-6 |
| Contenedor (ampliación) | Dev registra el mapa y su ruta; prod no | RF-5, RF-6 |
| Manual en emulador, horizontal, sabor dev | Mapa entero y sin deformar; objeto arrastrado por delante y por detrás de la casa y del árbol; se detiene, desliza y no sale; 60 fps en profile; mapa roto con detalle; prod sin acceso | RF-2 a RF-12, RNF-1, RNF-2 |

## Riesgos
- **Colocación de los objetos.** Tiled coloca por defecto los objetos con imagen en el centro inferior de la imagen en mapas isométricos y mide sus posiciones con la altura del tile. Se comprueba con un test de conversión y viendo el mapa de prueba; si `flame_tiled` y los objetos no coinciden en pantalla, se ajusta el desplazamiento y no la spec.
- **Imágenes de suelo.** `flame_tiled` avisa de líneas finas entre tiles en algunos dispositivos (un fallo conocido de Flutter con el lote de sprites). Se mira en el emulador; si aparece, se resuelve en el arte provisional.

## Previsión de tareas
Seis tareas: orden de dibujado y cámara (funciones puras); suelo y objetos del mapa; objeto de prueba, arrastre y colisiones; Bloc, página y pantalla de error con ARB [DEV]; ruta, botón y registro solo dev; verificación manual y cierre [DEV].
