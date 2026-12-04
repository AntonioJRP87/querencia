# Plan 003 — Mapa isométrico
Estado: aprobado (3 dic 2026). Spec: specs/Mapa/spec.md (aprobada). Rama: feat/003-mapa-isometrico. Sin código en esta fase.

> **Dividida el 3 dic 2026 en dos specs** (14 tareas eran demasiadas para una rama): **003a — Mapa cargado y validado** (`specs/003a-mapa-cargado/`: RF-1, 4, 13 a 18 y 21) y **003b — Mapa en pantalla** (`specs/003b-mapa-pantalla/`: RF-2, 3, 5 a 12, 14 a 16, 19 y 20). Esta spec y su plan siguen siendo la referencia común; las tareas viven en cada parte.

## Alcance
Cargar un mapa isométrico hecho en Tiled y dibujarlo con orden de profundidad correcto y colisiones definidas en el propio mapa, con un mapa de prueba de 12 × 12 tiles y un objeto de prueba arrastrable solo en dev. Cubre RF-1 a RF-21 y RNF-1 a RNF-4. Subtareas de Jira: QUER-153 (plantilla de mapa), QUER-154 (carga y orden por profundidad) y QUER-155 (colisiones).

## Cambio en la spec (decisión 1) — aprobado y ya aplicado en la spec
RF-17 y la definición de «tile» dicen que el tile del mapa mide 128 × 64 px. Al planificar encuentro que **en el archivo de Tiled el tile tiene que medir 256 × 128 px**: el arte se prepara al doble, y `flame_tiled` dibuja cada imagen a su tamaño multiplicado por (tile de destino ÷ tile del archivo). Con el archivo a 256 × 128 y el tile lógico a 128 × 64 las imágenes salen a la mitad, que es lo que dice el GDD (sección 13: tile lógico 128 × 64, sprites al doble). Si el archivo midiera 128 × 64 con imágenes de 256 × 128, saldrían el doble de grandes.
- **Elegido (el que asume este plan):** RF-17 pasa a «el tile del archivo mide 256 × 128 px, que son 128 × 64 lógicos»; el resto de la spec no cambia.
- **Alternativa:** archivo a 128 × 64 con arte del suelo a 128 × 64, sin doble resolución. Se pierde nitidez en el suelo.
Aprobado el 3 dic 2026. La spec ya dice 256 × 128 en el archivo (definición de tile, RF-17 y casos límite).

## Dependencias nuevas (aprobadas el 3 dic 2026; constitución, principio 1)
`flutter pub add --dry-run` resuelve sin tocar nada existente: añade 6 paquetes, todos nuevos, y no cambia ningún otro.
| Paquete | Versión | Para qué | Directa |
|---|---|---|---|
| `flame_tiled` | 3.1.2 | Dibuja el suelo isométrico de un mapa de Tiled. Soporta capas isométricas; **no** dibuja las capas de objetos | Sí |
| `tiled` | 0.11.1 | Lee el archivo del mapa (capas, objetos, polígonos) para validarlo y construir el dominio. Código Dart puro | Sí (se importa en la capa de datos; la 0.12 pide Dart 3.11+ y `flame_tiled` fija ^0.11) |
| `xml`, `archive`, `posix`, `petitparser` | 6.6.1, 4.7.1, 6.5.4, 7.0.2 | Dependencias de las anteriores | No |
Se instalan en la primera tarea ([DEV]: `flutter pub get`); hasta entonces no están en `pubspec.yaml`. No hay otras dependencias: la geometría de colisiones se escribe a mano (decisión 4).

## Estado de partida
Parte de `develop` con 001 y 002 integradas. Existe `lib/game/` con un `QuerenciaGame` mínimo, la pantalla de prueba con su hueco para controles de dev (`FlavorExtensions.homeTestControls`), `register_debug_tools.dart` como único registro del sabor dev, el validador de datos de diseño (`DesignDataIssue`, `DesignDataFailure`, `SchemaValidator`) y el test del grafo de imports de `main_prod`.

# Plan técnico

## 1. Fuera del código Dart
| Qué | Detalle | RF |
|---|---|---|
| `assets/data/map_rules.json` y `schemas/map_rules.schema.json` | `tileWidth` 128, `tileHeight` 64, `renderScale` 2 (tile del archivo = lógico × 2) y `testObjectBaseTiles` 0,5 (ancho de la base del objeto de prueba, supuesto aprobado). Reglas de juego en JSON, no fijas en el código | RF-2, RF-14, RF-17 |
| `DesignCollection.mapRules` | Entra en la validación de datos de diseño del arranque y en el test de CI de datos (de 8 a 9 archivos) | RF-21 |
| `assets/tiles/` | `mapa_prueba.tmx`, su conjunto de tiles de suelo y los objetos (casa, árbol) como imágenes de 2× con arte provisional. `flame_tiled` busca el mapa en `assets/tiles/` y las imágenes a su lado | RF-1, RF-2 |
| Capas del mapa | `suelo` (capa de tiles), `objetos` (capa de objetos con imagen; un punto llamado `inicio`) y `colisiones` (capa de objetos con rectángulos y polígonos) | RF-1, RF-13, RF-17 |
| `pubspec.yaml` | `assets/tiles/` solo para el sabor dev (`flavors: [dev]`). Si la comprobación en la primera tarea falla, se incluye en ambos sabores y se documenta | RF-6 |
| Claves ARB (es, en; mismas claves) | `mapTestOpen`, `mapTestLoading`, `errorMapTitle`, `errorMapBody`. La pantalla de error reutiliza `errorDesignDataItem` («archivo · capa · motivo»), `errorDesignDataWholeFile` y, para prod, `errorGenericTitle` y `errorGenericBody` | RF-5, RF-19, RF-20, RNF-3 |
| Esquema de Drift | Sin cambios | — |

## 2. Dominio — `lib/features/map/domain` (Dart puro; RF-4, 7, 10, 13 a 18)
**Unidades.** El plano del mapa se mide en **tiles** (decimales), no en píxeles: así la lógica no depende del tamaño del arte. Tiled mide las posiciones de un mapa isométrico en píxeles del archivo divididos por la altura del tile (`tileHeight` del archivo); la capa de datos hace esa conversión.

| Archivo | Responsabilidad |
|---|---|
| `entities/map_point.dart` | Punto `(x, y)` en tiles. Con freezed |
| `entities/map_rules.dart` | Reglas leídas de `map_rules.json` (tile lógico, escala, ancho de la base del objeto de prueba) |
| `entities/map_object.dart` | Objeto del mapa: `id`, `name`, `graphicId` (qué imagen) y `base` (donde apoya, en tiles) y su orden en el documento |
| `entities/collision_shape.dart` | Polígono de colisión: lista de `MapPoint` (los rectángulos se guardan como polígonos de 4 puntos) |
| `entities/map_document.dart` | Hechos leídos del archivo, sin validar: orientación, tamaño de tile, tamaño del mapa, capas (nombre y tipo), imágenes que faltan, objetos, formas, punto `inicio` |
| `entities/world_map.dart` | Mapa ya validado y listo para el juego: nombre del archivo, tamaño en tiles, reglas, objetos, formas y punto de inicio |
| `repositories/map_repository.dart` | `loadRules()` y `loadDocument(fileName)`; cualquier fallo de lectura o de formato vuelve como `DesignDataFailure` con una incidencia del archivo |
| `services/isometric_projection.dart` | Proyección de tiles a pantalla y su inversa (sección 7) |
| `services/map_validator.dart` | Devuelve **todas** las incidencias de un `MapDocument` (RF-17) |
| `services/collision_resolver.dart` | Movimiento con colisión, deslizamiento y límites (sección 7) |
| `usecases/load_map.dart` | `LoadMap(petición)`: lee reglas y documento, valida y construye el `WorldMap`; `Left(DesignDataFailure)` con todas las incidencias (RF-17, RF-18) |
| `usecases/move_on_map.dart` | `MoveOnMap(mapa, desde, hasta)` devuelve la posición final permitida (RF-14 a RF-16) |

Se reutilizan `DesignDataIssue` y `DesignDataFailure` de `design_data/domain` (el dominio de una funcionalidad puede importar el de otra): la pantalla de error y el registro funcionan igual que con los datos de diseño. El archivo del mapa es el «archivo», la capa o el campo es la «ruta» y el motivo es el «motivo». No hay tiempo en este dominio, así que no hace falta inyectar el reloj.

## 3. Datos — `lib/features/map/data`
| Archivo | Responsabilidad | RF |
|---|---|---|
| `datasources/map_document_parser.dart` | Función que, dado el texto del mapa y una comprobación de «¿existe esta imagen?», lee con `tiled` y produce el `MapDocument`. No toca el disco: así el test de CI la usa con archivos reales | RF-4, RF-17, RF-21 |
| `datasources/map_rules_source.dart` | Lee `map_rules.json` del paquete de recursos | RF-17 |
| `datasources/asset_map_source.dart` | Lee el mapa y comprueba imágenes con el paquete de recursos | RF-2 |
| `repositories/map_repository_impl.dart` | Une las fuentes. Archivo ausente, XML roto, valor no numérico: una incidencia del archivo («is not valid TMX: …»), igual que el JSON mal formado; todo dentro de `guard` | RF-18 |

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
**Proyección** (tile lógico `W × H` = 128 × 64, mapa de `M` tiles de alto; el origen es el mismo desplazamiento horizontal que usa `flame_tiled`):
```
aPantalla(tx, ty):  x = (tx - ty) * W/2 + M * W/2 ;  y = (tx + ty) * H/2
aMapa(x, y):        u = x - M*W/2 ;  tx = u/W + y/H ;  ty = y/H - u/W
```
**Prioridad de dibujado.** Un objeto está más cerca de la cámara cuanto mayor es `tx + ty` de su base (más abajo en pantalla).
```
prioridad(base, orden) = round((base.tx + base.ty) * 1000) * 65536 + orden
orden = posición del objeto en la capa de objetos (0, 1, 2…); el objeto de prueba = nº de objetos
```
El suelo lleva prioridad −1. Las prioridades son únicas, así que un empate de altura se resuelve siempre igual y el objeto de prueba queda delante (RF-10). Al mover el objeto de prueba se recalcula su prioridad y Flame reordena (RF-9).

**Movimiento con colisión** (círculo de radio `r` = mitad de la base, contra polígonos en tiles):
```
mover(desde, hasta, formas, ancho, alto, r):
  paso = r / 2                         // evita saltar una forma fina arrastrando deprisa (RF-14)
  n = max(1, ceil(distancia(desde, hasta) / paso));  pos = desde
  repetir i en 1..n:
    candidato = desde + (hasta - desde) * i/n                      // punto intermedio del recorrido
    candidato = limitar a [r, ancho - r] x [r, alto - r]          // límites del mapa (RF-16)
    repetir hasta 4 veces:                                         // varias formas solapadas (caso límite)
      para cada forma que solapa (candidato, r):
        q = punto del borde más cercano al centro                  // si el centro está dentro, el borde más cercano
        candidato = q + normal hacia fuera * (r + epsilon)         // empuja fuera por el lado libre: desliza (RF-15)
    si sigue solapando: devolver pos                               // sin salida: no se mueve
    pos = candidato
  devolver pos
```
Rozar una esquina empuja por el lado libre, así que no se atasca. Las formas cóncavas funcionan porque se usa el borde más cercano y no un eje de separación.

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

**Validación (`MapValidator`)**: orientación isométrica; tile del archivo = tile lógico × escala (256 × 128); existen las capas `suelo` (tiles), `objetos` y `colisiones` (objetos); ninguna imagen falta; cada forma de colisión tiene al menos 3 puntos; cada objeto tiene imagen; con `requiereInicio`, existe el punto `inicio` y no cae dentro de una forma. Devuelve **todas** las incidencias, con la ruta de la capa (`capa "colisiones"`) o del objeto.

## Mapa RF → parte del plan
| RF | Dónde |
|---|---|
| RF-1 | §1 mapa de prueba; test de CI de mapas |
| RF-2, RF-3 | §5 `map_game`, `camera_fit`; §7 proyección y cámara |
| RF-4 | §3 `map_document_parser` y §2 `WorldMap`: todo sale del archivo |
| RF-5, RF-6 | §6 ruta, botón y registro solo dev; test del grafo de `main_prod` |
| RF-7 a RF-10 | §5 `depth_priority`; §7 prioridad |
| RF-11, RF-12 | §5 `test_object_component` y arrastre |
| RF-13 a RF-16 | §2 `collision_resolver`, `MoveOnMap`; §7 movimiento |
| RF-17 a RF-21 | §2 `MapValidator`, `LoadMap`; §3 repositorio; §4 Bloc y error; test de CI |
| RNF-1, RNF-2 | Comprobación manual en el emulador (modo profile) y tiempos de la carga |
| RNF-3 | §1 claves ARB; tests de widget al 150 % |
| RNF-4 | Tests de dominio y datos; comprobador de cobertura ya bloqueante |

## Decisiones técnicas (con alternativa descartada)
1. **Tile del archivo a 256 × 128** (ver arriba). Descartado: 128 × 64 con arte a 1×, por perder la doble resolución del GDD.
2. **El suelo lo dibuja `flame_tiled`; los objetos son componentes propios.** `flame_tiled` no dibuja las capas de objetos (su capa de objetos «no hace nada» al renderizar), y para ordenar por profundidad cada objeto debe ser un componente. Descartado: dibujar casas y árboles en capas de tiles, porque no se pueden intercalar con el objeto de prueba.
3. **Orden de dibujado con la prioridad de Flame** y una clave única. Descartado: ordenar a mano cada imagen, que duplica lo que el motor ya hace.
4. **Colisiones en Dart puro, en el dominio.** Descartado: un motor de física (dependencia nueva, sin necesidad) y las colisiones de Flame, que solo admiten polígonos convexos y mezclan regla de juego con dibujo.
5. **El archivo del mapa se lee dos veces:** `tiled` en la capa de datos para validar y construir el dominio, y `flame_tiled` en el juego para dibujar. El mapa es pequeño. Descartado: pasar el objeto de `tiled` al juego, que obligaría al dominio a conocer un tipo de un paquete.
6. **Se reutilizan `DesignDataIssue` y `DesignDataFailure`.** Descartado: un fallo propio del mapa, que obligaría a duplicar la pantalla de error y el registro.
7. **Tamaños en un JSON de reglas** (`map_rules.json`), validado como el resto de datos de diseño. Descartado: constantes en el código (CLAUDE.md lo prohíbe).
8. **Todo solo dev**, por el mismo mecanismo que las herramientas de depuración (`FlavorExtensions`) y vigilado por el test del grafo. Por eso RF-20 (error genérico en prod) se comprueba con un test de widget con el indicador apagado: en prod aún no hay ningún mapa que abrir (RF-6). Cuando existan zonas reales, esas piezas pasan al código común.
9. **`lib/game/map` importa del dominio la proyección y los tipos del mapa**; solo el movimiento pasa por un caso de uso. Descartado: envolver cada función pura en un caso de uso, que añadiría esperas a cada fotograma sin ganar nada. Si el revisor prefiere la lectura estricta del principio 3, se envuelven sin cambiar nada más.
10. **El movimiento es un caso de uso asíncrono por evento de arrastre,** con «último destino gana». Descartado: calcularlo de forma síncrona en el juego, que sacaría una regla de juego de los casos de uso.

## Estrategia de tests (mocktail y bloc_test; éxito, error y vacío)
Soporte nuevo: un `FakeAssetBundle` ya existe; se añaden mapas de ejemplo en texto (válidos y rotos) y `FakeMapRepository`.
| Qué | Tests | RF |
|---|---|---|
| `IsometricProjection` | Ida y vuelta; esquinas del mapa 12 × 12; origen | RF-2 |
| `depthPriority` | Más abajo, más prioridad; empate con orden fijo; el objeto de prueba delante en empate | RF-7, RF-10 |
| `CollisionResolver` | Libre; se detiene; desliza; esquina sin atascarse; salto a gran velocidad; polígono cóncavo; formas solapadas; límites; sin salida; forma menor que el objeto | RF-14 a RF-16, casos límite |
| `MapValidator` | Mapa válido; cada comprobación con su incidencia; varias a la vez; capa de colisiones vacía válida; mapa sin objetos válido | RF-17, RF-18 |
| `map_document_parser` | Mapa de ejemplo: capas, objetos, polígonos y rectángulos en tiles; conversión de unidades de Tiled; mapa roto; archivo que no es XML | RF-4, RF-17, RF-18 |
| `LoadMap` | Éxito; incidencias de varios tipos juntas; fallo de lectura como incidencia; con y sin `requiereInicio` | RF-17 a RF-19 |
| `MoveOnMap` | Éxito y vacío (sin formas) | RF-14 a RF-16 |
| `MapTestBloc` (bloc_test) | Cargando → listo; cargando → fallo con las incidencias registradas; fallo de otro tipo | RF-18 a RF-20 |
| Widget | `MapErrorView`: dev con detalle y prod genérica, es y en, sin desbordes al 150 %; página en cada estado con el juego sustituido por un marcador | RF-19, RF-20, RNF-3 |
| Juego | Con el juego creado a mano en un `testWidgets`: orden de los componentes por prioridad y recálculo al mover; el arrastre mueve el objeto de prueba; `camera_fit` para 16:9 a 20:9 | RF-3, RF-9, RF-11, RF-12 |
| **Test de CI de mapas** | Lee del disco todos los `assets/tiles/*.tmx` y los valida con el mismo parser y validador; comprueba que el mapa de prueba tiene los elementos de RF-1; una copia rota falla con archivo, capa y motivo | RF-1, RF-21 |
| Datos de diseño (ampliación) | Los tests de `design_data` pasan a 9 archivos con `map_rules` | RF-21 |
| Test de capas y de `main_prod` (ampliación) | El grafo de `main_prod` no alcanza `features/map`, `game/map` ni `register_map_test` | RF-6 |
| Contenedor (ampliación) | Dev registra el mapa y su ruta; prod no | RF-5, RF-6 |
| Manual en emulador, horizontal, sabor dev | Mapa entero y sin deformar; objeto arrastrado por delante y por detrás de la casa y del árbol; se detiene, desliza y no sale; 60 fps en profile; mapa roto con detalle; prod sin acceso | RF-2 a RF-12, RNF-1, RNF-2 |

## Riesgos
- **Colocación de los objetos.** Tiled coloca por defecto los objetos con imagen en el centro inferior de la imagen en mapas isométricos y mide sus posiciones con la altura del tile. Se comprueba con un test de conversión y viendo el mapa de prueba; si `flame_tiled` y los objetos no coinciden en pantalla, se ajusta el desplazamiento y no la spec.
- **Imágenes de suelo.** `flame_tiled` avisa de líneas finas entre tiles en algunos dispositivos (un fallo conocido de Flutter con el lote de sprites). Se mira en el emulador; si aparece, se resuelve en el arte provisional.
- **Assets por sabor.** Con `flavors: [dev]`, `flutter test` sin sabor no incluye `assets/tiles/`: los tests usan paquetes de recursos falsos o leen del disco, nunca el paquete real.
- **Tamaño de la tarea.** Son unas 11 tareas; si prefieres dividir, 003a (dominio, datos y mapa de prueba) y 003b (juego, interfaz y verificación).

## Previsión de tareas
Dependencias, JSON de reglas y ajustes de datos de diseño [DEV]; entidades, proyección y prioridad; resolución de colisiones; validador y reglas; lectura del mapa, repositorio y casos de uso; mapa de prueba (arte provisional) y test de CI de mapas; juego con suelo, objetos, cámara y orden; objeto de prueba, arrastre y colisiones; Bloc, página y pantalla de error con ARB [DEV]; ruta, botón, registro solo dev y test del grafo; verificación manual y cierre [DEV].
