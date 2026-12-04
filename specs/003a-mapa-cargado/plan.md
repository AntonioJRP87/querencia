# Plan 003a — Mapa cargado y validado
Estado: aprobado (3 dic 2026). Spec: specs/003a-mapa-cargado/spec.md. Rama: feat/003a-mapa-cargado. Sin código en esta fase.

Derivado del plan maestro specs/Mapa/plan.md (aprobado el 3 dic 2026), que sigue siendo la referencia de las decisiones comunes. Los apartados copiados conservan su numeración original; los recortes indican lo que se difiere a la otra parte.

## Alcance
Reglas del mapa, entidades, proyección isométrica, regla de movimiento con colisiones, validador, lectura del archivo de Tiled, repositorio y casos de uso, mapa de prueba de 12 × 12 tiles y test de CI de mapas. Sin pantalla. Cubre RF-1, RF-4, RF-13 a RF-18, RF-21 y RNF-4. Subtareas de Jira: QUER-153 entera y, de QUER-154 y QUER-155, la proyección y la regla de colisiones.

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
Parte de `develop` con 001 y 002 integradas: el validador de datos de diseño (`DesignDataIssue`, `DesignDataFailure`, `SchemaValidator`), `FakeAssetBundle` en los tests y el test de CI de datos.

> **Recorte en esta parte:** no hay presentación, ni juego, ni navegación, ni registro en el contenedor (003b). Las claves ARB tampoco (003b).

# Plan técnico

## 1. Fuera del código Dart
| Qué | Detalle | RF |
|---|---|---|
| `assets/data/map_rules.json` y `schemas/map_rules.schema.json` | `tileWidth` 128, `tileHeight` 64, `renderScale` 2 (tile del archivo = lógico × 2) y `testObjectBaseTiles` 0,5 (ancho de la base del objeto de prueba, supuesto aprobado). Reglas de juego en JSON, no fijas en el código | RF-2, RF-14, RF-17 |
| `DesignCollection.mapRules` | Entra en la validación de datos de diseño del arranque y en el test de CI de datos (de 8 a 9 archivos) | RF-21 |
| `assets/tiles/` | `mapa_prueba.tmx`, su conjunto de tiles de suelo y los objetos (casa, árbol) como imágenes de 2× con arte provisional. `flame_tiled` busca el mapa en `assets/tiles/` y las imágenes a su lado | RF-1, RF-2 |
| Capas del mapa | `suelo` (capa de tiles), `objetos` (capa de objetos con imagen; un punto llamado `inicio`) y `colisiones` (capa de objetos con rectángulos y polígonos) | RF-1, RF-13, RF-17 |
| `pubspec.yaml` | `assets/tiles/` solo para el sabor dev (`flavors: [dev]`). Si la comprobación en la primera tarea falla, se incluye en ambos sabores y se documenta | RF-6 |
| Esquema de Drift | Sin cambios | — |

## 2. Dominio — `lib/features/map/domain` (Dart puro; RF-4, 13 a 18)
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

## 7. Lógica no trivial
**Proyección** (tile lógico `W × H` = 128 × 64, mapa de `M` tiles de alto; el origen es el mismo desplazamiento horizontal que usa `flame_tiled`):
```
aPantalla(tx, ty):  x = (tx - ty) * W/2 + M * W/2 ;  y = (tx + ty) * H/2
aMapa(x, y):        u = x - M*W/2 ;  tx = u/W + y/H ;  ty = y/H - u/W
```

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

**Validación (`MapValidator`)**: orientación isométrica; tile del archivo = tile lógico × escala (256 × 128); existen las capas `suelo` (tiles), `objetos` y `colisiones` (objetos); ninguna imagen falta; cada forma de colisión tiene al menos 3 puntos; cada objeto tiene imagen; con `requiereInicio`, existe el punto `inicio` y no cae dentro de una forma. Devuelve **todas** las incidencias, con la ruta de la capa (`capa "colisiones"`) o del objeto.

## Mapa RF → parte del plan
| RF | Dónde |
|---|---|
| RF-1 | §1 mapa de prueba y capas; test de CI de mapas |
| RF-4 | §3 `map_document_parser` y §2 `WorldMap`: todo sale del archivo |
| RF-13 | §2 `CollisionShape`; §3 lectura de la capa de colisiones |
| RF-14 a RF-16 | §2 `collision_resolver`, `MoveOnMap`; §7 movimiento. La regla, con tests; en pantalla, en 003b |
| RF-17, RF-18 | §2 `MapValidator`, `LoadMap`; §3 repositorio |
| RF-21 | §1 `DesignCollection.mapRules`; test de CI de datos y de mapas |
| RNF-4 | Tests de dominio y datos; comprobador de cobertura ya bloqueante |

## Decisiones técnicas aplicables (con alternativa descartada)
1. **Tile del archivo a 256 × 128** (ver arriba). Descartado: 128 × 64 con arte a 1×, por perder la doble resolución del GDD.
4. **Colisiones en Dart puro, en el dominio.** Descartado: un motor de física (dependencia nueva, sin necesidad) y las colisiones de Flame, que solo admiten polígonos convexos y mezclan regla de juego con dibujo.
5. **El archivo del mapa se lee dos veces:** `tiled` en la capa de datos para validar y construir el dominio, y `flame_tiled` en el juego para dibujar. El mapa es pequeño. Descartado: pasar el objeto de `tiled` al juego, que obligaría al dominio a conocer un tipo de un paquete.
6. **Se reutilizan `DesignDataIssue` y `DesignDataFailure`.** Descartado: un fallo propio del mapa, que obligaría a duplicar la pantalla de error y el registro.
7. **Tamaños en un JSON de reglas** (`map_rules.json`), validado como el resto de datos de diseño. Descartado: constantes en el código (CLAUDE.md lo prohíbe).

## Estrategia de tests (mocktail y bloc_test; éxito, error y vacío)
Soporte nuevo: un `FakeAssetBundle` ya existe; se añaden mapas de ejemplo en texto (válidos y rotos) y `FakeMapRepository`.
| Qué | Tests | RF |
|---|---|---|
| `IsometricProjection` | Ida y vuelta; esquinas del mapa 12 × 12; origen | RF-2 |
| `CollisionResolver` | Libre; se detiene; desliza; esquina sin atascarse; salto a gran velocidad; polígono cóncavo; formas solapadas; límites; sin salida; forma menor que el objeto | RF-14 a RF-16, casos límite |
| `MapValidator` | Mapa válido; cada comprobación con su incidencia; varias a la vez; capa de colisiones vacía válida; mapa sin objetos válido | RF-17, RF-18 |
| `map_document_parser` | Mapa de ejemplo: capas, objetos, polígonos y rectángulos en tiles; conversión de unidades de Tiled; mapa roto; archivo que no es XML | RF-4, RF-17, RF-18 |
| `LoadMap` | Éxito; incidencias de varios tipos juntas; fallo de lectura como incidencia; con y sin `requiereInicio` | RF-17 a RF-19 |
| `MoveOnMap` | Éxito y vacío (sin formas) | RF-14 a RF-16 |
| **Test de CI de mapas** | Lee del disco todos los `assets/tiles/*.tmx` y los valida con el mismo parser y validador; comprueba que el mapa de prueba tiene los elementos de RF-1; una copia rota falla con archivo, capa y motivo | RF-1, RF-21 |
| Datos de diseño (ampliación) | Los tests de `design_data` pasan a 9 archivos con `map_rules` | RF-21 |

## Riesgos
- **Colocación de los objetos.** Tiled coloca por defecto los objetos con imagen en el centro inferior de la imagen en mapas isométricos y mide sus posiciones con la altura del tile. Se comprueba con un test de conversión y viendo el mapa de prueba; si `flame_tiled` y los objetos no coinciden en pantalla, se ajusta el desplazamiento y no la spec.
- **Assets por sabor.** Con `flavors: [dev]`, `flutter test` sin sabor no incluye `assets/tiles/`: los tests usan paquetes de recursos falsos o leen del disco, nunca el paquete real.
- **Tamaño de la tarea.** Son unas 11 tareas; si prefieres dividir, 003a (dominio, datos y mapa de prueba) y 003b (juego, interfaz y verificación).

## Previsión de tareas
Ocho tareas: dependencias y reglas del mapa [DEV]; entidades y proyección; colisión (geometría y empuje); colisión (recorrido y `MoveOnMap`); validador; lectura del archivo; repositorio y `LoadMap`; mapa de prueba y test de CI de mapas.
