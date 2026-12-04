# Plan 005 — Botón de acción contextual y contorno del objetivo
Estado: aprobado (4 dic 2026; incluye los cambios en core/ —AppLogger.debug, register_controls_test, dorado en AppColors— y en el código de 003 y 004; zona muerta del 10 % solo para la mirada). Spec: specs/005-boton-accion/spec.md (aprobada, 4 dic 2026). Ramas: feat/005a-boton-dominio y feat/005b-boton-pantalla (005b tras mergear 005a); las tareas están en specs/005a-boton-dominio/tasks.md y specs/005b-boton-pantalla/tasks.md. Sin código en esta fase.

## Alcance
Detección del objetivo delante del jugador de prueba, botón de acción en el hueco que dejó la 004, contorno dorado del objetivo, una seta nueva en el mapa grande y el cambio de código que arrastra el ajuste de la 004 (RF-5, RF-18 y RF-40: el hueco es interfaz). Todo en dev, solo en el mapa grande. Cubre RF-1 a RF-30 y RNF-1 a RNF-4. Jira: QUER-37 (161 detección, 162 botón, 163 contorno). Skills seguidas: feature-flame (lib/game y su dominio) y tests-flame; feature-flutter y tests-flutter siguen pendientes (huerto).

## Estado de partida
`develop` con la spec 004 integrada: `ControlsGame` (entrada con `TouchClassifier`, joystick, ruta, perro, cámara), `ControlsSetup`/`LoadControlsSetup`, `ControlsRulesSource`, `MapObject` (sin huella), `MapDocumentParser`, `MapObjectComponent`, `ProvisionalActorComponent`, `ControlsTestBloc`, `register_controls_test.dart` y el mapa grande (objetos `casa` y `arbol`, la maleza es solo un tile de suelo). Los specs 004, 004a y 004b y el plan 004 ya llevan el cambio de RF-5, RF-18 y RF-40 (tareas no reabiertas).

## Cambios que tocan código ya integrado o `core/` (piden aprobación del usuario antes de la tarea)
1. **`core/errors/app_logger.dart`:** nuevo `debug(String message)` (la spec pide registrar en nivel debug; hoy solo hay `info` y `error`). Hay que actualizar `FakeAppLogger` y el logger real.
2. **`core/di/register_controls_test.dart`:** registrar `ValidateActionTexts` y su catálogo de textos. Sin ruta nueva.
3. **`core/ui/app_colors.dart`:** el dorado de la guía de estilo (hoy no hay ninguno; RNF-4). El valor exacto se lee de docs/guia-estilo.pdf en la tarea del contorno.
4. **Código de 003 (mapa):** `MapObject` gana su huella y `MapDocumentParser` la enlaza (decisión 2). El mapa de 12 × 12 no cambia de comportamiento.
5. **Código de 004:** `TouchClassifier`, `TouchEvent`, `ControlsGame`, `ControlsSetup`, `ControlsRules` (sin cambios) y `ControlsRepository` (un método más), `LoadControlsSetup` y `ControlsTestBloc`. Tests de 004 afectados: los que construyen `ControlsSetup` y los del clasificador.
6. **Colección de datos:** `DesignCollection.actionRules` (de 11 a 12 colecciones); los tests de `design_data` que cuentan colecciones se ajustan.

# Plan técnico

## 1. Fuera del código Dart
- **`assets/data/action_rules.json` y `assets/data/schemas/action_rules.schema.json` (nuevos)**, con los valores de la spec y del GDD §12 (RF-10, RNF-1 de datos):
  `reachTiles` 1.5 · `animalReachTiles` 2 · `coneDegrees` 90 · `switchMarginTiles` 0.25 · `tieTiles` 0.05 · `minSwitchMilliseconds` 150 · `footprintRadiusTiles` 0.5 · `facingMinTilt` 0.1 · `holeDp` 96 · `buttonDp` 88 · `pressMilliseconds` 80 · `blinkMilliseconds` 150 · `contourDp` 2 · `idleOpacity` 0.5 · `useAction` `{id: "use", textKey: "actionUse"}` · `actions`: lista de `{objectName, id, textKey, reach: "object"|"animal"}` con `casa → enter/actionEnter/object`, `seta → pickUp/actionPickUp/object`, `perro → pet/actionPet/animal`. El árbol no aparece: no tiene acción (RF-4).
- **`assets/tiles/mapa_grande.tmx` y `assets/tiles/seta.png`:** una seta provisional (PNG con alfa 0-255, generado con un script no versionado) como tile nuevo del tileset `objetos` (sin tileset externo), y un objeto `seta` en la capa `objetos`, sin forma en `colisiones` (RF-27). Se coloca en la zona transitable, fuera de las zonas bloqueadas, cerca de la casa y alcanzable desde el inicio. La edición del `.tmx` es a mano; el usuario debe abrirlo en Tiled (como pasó con el mapa grande).
- **ARB (es/en), mismas claves:** `actionEnter` «Entrar»/«Enter», `actionPickUp` «Recoger»/«Pick up», `actionPet` «Acariciar»/«Pet», `actionUse` «Usar»/«Use». Máximo 14 caracteres (RF-21). `flutter gen-l10n` [DEV].
- **Drift:** nada. **Dependencias:** ninguna.

## 2. Dominio
### 2.1 `lib/features/map/domain` (cambio)
- `entities/map_object.dart`: `MapObject` gana `CollisionShape? footprint` (el polígono de colisión del objeto, en tiles; null si no tiene). Los `.freezed.dart` se regeneran [DEV].
### 2.2 `lib/features/controls/domain` (se amplía; la feature no se parte, evita un ciclo con `JoystickSide`)
**Entidades**
- `entities/action_rules.dart`: `ActionRules` (freezed) con los valores de §1 y la lista `List<ActionDefinition>`; `ActionDefinition(objectName, id, textKey, reach)`; `ActionReach {object, animal}`. Métodos `actionFor(String objectName)` y `reachFor(ActionReach)`.
- `entities/footprint.dart`: `sealed Footprint` = `PolygonFootprint(points)` | `CircleFootprint(centre, radius)` con `nearestPoint(MapPoint from)`.
- `entities/action_candidate.dart`: `ActionCandidate(id, definition, footprint, depth)`. `id` es el número del objeto de Tiled como texto, o `dog`; `depth` es la y en pantalla de su base (más alto = más bajo en la pantalla).
- `entities/target_state.dart`: `TargetState(currentId, sinceChange)`; `TargetState.initial(minSwitch)` arranca con `sinceChange = minSwitch` para que el primer cambio sea inmediato.
- `entities/action_target.dart`: `ActionTarget(candidate)`; `ActionTargetResult(state, target)`.
- `entities/facing.dart`: `Facing` = vector unitario en tiles.
- `entities/touch_event.dart` (cambio): nuevos `interfaceDown/interfaceMoved/interfaceUp({id, position})`.
- `entities/action_press.dart`: `ActionPressed` (evento de salida del modelo del botón).
**Servicios (puros, sin Flame ni Flutter)**
- `services/action_zone.dart`: `ActionZone(holeDp)`; `hole(side, canvas, safeArea)` devuelve el `ScreenRect` de 96 × 96 dp en la esquina del lado contrario al joystick, dentro de la zona segura; `contains(point)` con bordes incluidos (RF-11, 12, 20, 22; RF-40 de la 004).
- `services/action_target_finder.dart`: la lógica de §7.4 (RF-1 a RF-6).
- `services/facing_model.dart`: mirada, §7.3 (RF-6 a RF-9).
- `services/action_button_model.dart`: máquina de estados del botón, §7.2 (RF-16 a RF-20).
- `services/touch_classifier.dart` (cambio): `down` recibe `inHole`; ver §7.1.
**Casos de uso** (`Either<Failure, T>`, sin excepciones)
- `usecases/find_action_target.dart`: `FindActionTarget(rules)`; parámetros `player`, `facing`, `candidates`, `state` y `elapsed` (el tiempo del fotograma, inyectado). Falla con `InvalidPositionFailure` si algún punto no es finito. Devuelve `ActionTargetResult` (RF-1 a 4).
- `usecases/validate_action_texts.dart`: recibe un `ActionTextCatalog` (interfaz del dominio: `Future<String?> textOf({key, languageCode})`) y comprueba que cada `textKey` de las reglas y de `useAction` existe en es y en en y mide de 1 a 14 caracteres. Devuelve `DesignDataFailure` con una incidencia por problema (RF-21, RF-30).
- `usecases/load_controls_setup.dart` (cambio): carga también `ActionRules` y las incluye en `ControlsSetup` (nuevo campo `action`), con las incidencias juntas como hoy (RF-10, RF-30).
- `entities/controls_setup.dart` (cambio): `ControlsSetup(map, controls, camera, action)`.
- `repositories/controls_repository.dart` (cambio): `loadActionRules()`.

## 3. Datos — `lib/features/controls/data`
- `datasources/action_rules_source.dart`: lee `action_rules.json` con `RulesFileReader`, valida todo junto (RF-10, RF-30): alcances > 0, `coneDegrees` en 1–360, `switchMarginTiles` ≥ 0, `tieTiles` ≥ 0, `minSwitchMilliseconds` ≥ 0, `facingMinTilt` entre 0 y 1, `holeDp` mayor o igual que `buttonDp`, cada acción con `id`, `objectName`, `textKey` no vacíos y `reach` válido, sin `objectName` repetidos.
- `repositories/controls_repository_impl.dart` (cambio): `loadActionRules()` con el `guard` y el logger como las otras.
- `DesignCollection.actionRules('action_rules')` y su esquema, para que el validador de datos de diseño la compruebe.
- `datasources/map_document_parser.dart` (mapa, cambio) enlaza cada objeto con su polígono de `colisiones` por nombre y por origen (x, y) en el archivo; sin pareja, `footprint` queda null (seta; el perro no es un objeto del mapa).

## 4. Presentación — `lib/features/controls/presentation`
- `bloc/controls_test_bloc.dart` (cambio): tras `LoadControlsSetup`, llama a `ValidateActionTexts`; si falla, `ControlsTestFailed` con la `DesignDataFailure`, y la pantalla de error del mapa (RF-39 de la 004) la enseña (RF-30). Estados y eventos no cambian: `Loading`, `Ready(setup, side)`, `Failed(failure)`; eventos los de hoy.
- `l10n_action_text_catalog.dart` (nuevo, presentation): `L10nActionTextCatalog`, implementa `ActionTextCatalog` cargando `AppLocalizations` de es y en con su delegado, sin `BuildContext`, y una tabla clave→texto.
- `widgets/controls_game_view.dart` (cambio): al construir y en `didChangeDependencies` (cambio de idioma) pasa al juego `Map<String, String>` de textos ya traducidos (RF-21: se actualizan al momento). `TouchSurface` no cambia: sigue pasando punteros crudos.
- No hay estado de Bloc para el objetivo: es estado del juego (como la ruta). La spec no pide que la pantalla lo conozca.

## 5. Juego — `lib/game/controls` (solo llama a casos de uso; no lee datos ni hora)
- `controls_game.dart` (cambio): recibe `FindActionTarget` opcional por constructor (como `FindPath`); `pointerDown` pasa `inHole` al clasificador; reenvía los eventos de interfaz al `ActionController`; recuerda el `MapObject` de una ruta de «tocar para ir» (RF-7); calcula el desplazamiento real de cada movimiento y se lo da al `FacingModel`; recalcula el objetivo cada fotograma (§7.4) con el `dt` del fotograma; `_stopEverything`, el cambio de lado y el cambio de tamaño cancelan la pulsación.
- `action_controller.dart` (nuevo, Dart simple, no es un componente): une `ActionButtonModel`, `ActionButtonComponent`, `TargetContourComponent` y `FindActionTarget`; arma los candidatos (objetos del mapa con acción y perro de prueba); aplica botón y contorno en la misma llamada (RF-5); registra con `logger.debug('action=<id> target=<objectId|none>')` (RF-16, 18).
- `components/action_button_component.dart` (nuevo): círculo de 88 dp en el viewport (como el joystick), icono provisional con marca de provisional y texto debajo; opacidades 100 % y 50 %; se hunde 80 ms al apoyar. Se coloca con `ActionZone`.
- `components/target_contour_component.dart` (nuevo): contorno de 2 dp, dorado de la paleta, al 100 %; sigue al objetivo, parpadea `blinkMilliseconds`, nunca hay más de uno, mismo orden de profundidad que el objeto (RF-23 a 26).
- `lib/game/map/components/map_object_component.dart` y `provisional_actor_component.dart` (cambio): exponen cómo dibujar su silueta (sprite entero teñido para los objetos; la forma del cuerpo para el perro de prueba).
- Todo el tiempo sale del `dt` de `update`; nada lee el reloj (RNF de implementación que pasa de la spec al plan).

## 6. Navegación y DI (solo dev)
- Sin ruta nueva. `register_controls_test.dart` (cambio, `core/`): `ValidateActionTexts` como singleton perezoso con el catálogo de textos, y `ControlsTestBloc` la recibe. `FindActionTarget` no se registra (necesita las reglas ya cargadas): cada `ControlsGame` crea el suyo, como `FindPath` (RF-28: nada de esto está en prod; el test del grafo de prod ya cubre `lib/features/controls/` y `lib/game/controls/`).

## 7. Lógica no trivial
### 7.1 Toques y hueco (RF-19, 20; RF-5, 18, 40 de la 004)
```
down(id, pos, inZone, inHole):
  si inHole: interfaz[id] = pos; devolver interfaceDown(id, pos)   // el hueco es interfaz, no suelo
  ...resto como hoy (un solo dedo de suelo)
move(id,pos): si id en interfaz: interfaz[id] = pos; interfaceMoved(id,pos)
up(id):       si id en interfaz: pos = interfaz.remove(id); interfaceUp(id,pos)
cancel():     interfaz.clear(); joystick como hoy
```
Un dedo de suelo que entra en el hueco sigue siendo de suelo; uno del hueco que sale no pasa a ruta ni a joystick. Los dedos de interfaz no cuentan para «un solo dedo de suelo»; el joystick sigue como estaba. `ControlsGame` calcula `inHole` con `ActionZone.contains` antes de llamar al clasificador, también cuando no hay botón.
### 7.2 Botón (RF-16 a 20, 22)
```
estado: dedo = null
interfaceDown(id,pos):  si dedo == null: dedo = id; hundir; objetivoAlApoyar = objetivoActual
                        sino: ignorar                         // cuenta el primero
interfaceMoved(id,pos): si id == dedo y no hueco.contains(pos): dedo = null; subir sin acción   // se descarta
interfaceUp(id,pos):    si id == dedo: dedo = null; subir;
                        si hueco.contains(pos): ActionPressed(objetivoAlApoyar)
cancel() (fondo, giro/tamaño, cambio de lado, pointerCancel): dedo = null; subir sin acción ni registro
```
`ActionPressed` → contorno parpadea sobre `objetivoAlApoyar` (si no es null) y `logger.debug('action=<id> target=<objectId|none>')`; si no había objetivo la acción es `use` y `target=none`. No toca ruta, joystick ni mundo (RF-17).
### 7.3 Mirada (RF-6 a 9)
```
inicial: bajo en pantalla = normalizar(proyección.toMap(0,1) - proyección.toMap(0,0))   // se reinicia al abrir el mapa
tras cada movimiento resuelto por MoveOnMap (extremo real `end`, antes `base`):
  d = end - base
  si |d| < 1e-6: sin cambio                              // choca o no avanza
  si el movimiento es del joystick y su inclinación < facingMinTilt: sin cambio
  si no: mirada = d / |d|
al terminar una ruta por llegada sobre un objeto (RF-7):
  mirada = normalizar(punto más cercano de su huella - base)   // si la distancia es 0, sin cambio
ruta cancelada o sin tramo: no se toca la mirada (RF-9)
```
### 7.4 Objetivo (RF-1 a 6; GDD §12)
```
find(player, facing, candidatos, estado, dt):
  desde = estado.sinceChange + dt
  delante = []
  para c en candidatos:
    p = c.footprint.nearestPoint(player); d = |p - player|     // la misma distancia para alcance, cono y orden
    si d > alcance(c) + 1e-9: seguir                          // alcance: 1,5 objetos, 2 animales y perro (inclusivo)
    si d > 1e-9 y ángulo(facing, p - player) > cono/2 + 1e-9: seguir   // 45° inclusivo; d == 0 = delante
    delante += (c, d)
  mejor = el de menor d; empate: los de d < dmin + tieTiles → el de mayor depth (más abajo); luego id menor
  actual = estado.currentId
  deseado = si actual en delante: (d(actual) - d(mejor) > switchMarginTiles ? mejor : actual)
            sino: mejor (o ninguno)
  si deseado != actual:
     si desde >= minSwitchMilliseconds: actual = deseado; desde = 0   // vale también para ninguno ↔ objeto
     sino: actual se mantiene (aunque haya dejado de estar delante) hasta que pase el intervalo
  devolver (estado(actual, desde), candidato(actual))
```
El juego llama una vez por fotograma tras actualizar jugador y perro; con un caso de uso asíncrono ya en vuelo, el tiempo se acumula y se suma en la siguiente llamada (como `_carry` del movimiento). Botón y contorno se actualizan juntos al llegar el resultado (RF-5).
### 7.5 Huella (RF-1, 3 y casos límite)
`footprint` del objeto = polígono de `colisiones` enlazado por nombre y origen; sin él, círculo de `footprintRadiusTiles` alrededor de su base. El perro: círculo alrededor de su base actual. Punto más cercano de un polígono: el punto más cercano de sus aristas, o el propio punto si está dentro (distancia 0).
### 7.6 Contorno (RF-23 a 26)
Un único componente; al cambiar el objetivo se le asigna el componente del nuevo objetivo (`MapObjectComponent` por id, o el perro) o se vacía. Se dibuja la silueta del objetivo con un trazo de `contourDp`, detrás del sprite pero delante de lo que está más alto en pantalla (prioridad de profundidad del objetivo), también cuando lo tapan el botón o el borde. Si el mapa se recarga el juego nuevo empieza sin objetivo (RF-26).

## 8. Decisiones técnicas (con la alternativa descartada)
1. **Todo dentro de `features/controls`.** `ActionZone` depende de `JoystickSide` y `ControlsSetup` ya reúne mapa y reglas. *Descartada:* una feature `action` nueva; crearía un ciclo entre las dos.
2. **Huella en `MapObject`, enlazada en el parser por nombre y origen.** La colisión de la casa ya está en el `.tmx` en el mismo punto. *Descartada:* buscar en el juego la forma más cercana a la base (frágil con objetos juntos) o una propiedad de Tiled nueva (obliga a reeditar todos los objetos).
3. **El objetivo es un caso de uso (`FindActionTarget`) y no un servicio llamado a pelo.** La constitución pide que lib/game llame a casos de uso, y así los datos inválidos y los NaN salen como `Failure`. *Descartada:* llamar al servicio desde el juego, como se hizo con `TouchClassifier` (allí no hay `Either`).
4. **Reglas en `action_rules.json`, no en `controls_rules.json`.** El botón crecerá con las acciones reales. *Descartada:* ampliar `controls_rules.json`, que mezclaría controles y acciones.
5. **El botón y el contorno son componentes Flame en el viewport.** Comparte geometría con el hueco y con la entrada cruda; el contorno necesita el mundo de todos modos. *Descartada:* un `ElevatedButton` de Flutter sobre el juego, que tendría su propia entrada y partiría la regla de «un toque en el hueco nunca es suelo».
6. **Textos: el JSON guarda la clave y el ARB el texto; el límite de 14 se comprueba al cargar con `ValidateActionTexts`.** Cumple RF-30 con la pantalla de error de la 004. *Descartada:* guardar los textos en el JSON (rompe «textos solo en ARB») o comprobarlos solo en un test.
7. **Mirada por desplazamiento real, con una zona muerta del 10 % solo para la mirada.** *Descartada:* cambiar la velocidad del joystick por debajo del 10 % (altera la 004).
8. **La acción se fija al apoyar y se ejecuta al levantar.** Es lo que pide la spec. *Descartada:* resolver el objetivo al levantar.
9. **Contorno por silueta del propio objetivo.** *Descartada:* un óvalo en el suelo como en el boceto del HUD, que no rodea «el sprite entero».
10. **Un solo cambio de objetivo cada 150 ms también hacia «ninguno».** Es la lectura aplicada de la spec; se anota en las pruebas.

## Mapa RF → parte del plan
| RF | Parte |
| --- | --- |
| RF-1, 2, 3, 4 | §2.2 `ActionTargetFinder`, `FindActionTarget`, §7.4, §7.5 |
| RF-5 | §5 `ActionController`, §7.4 |
| RF-6, 7, 8, 9 | §2.2 `FacingModel`, §5 `ControlsGame`, §7.3 |
| RF-10, 30 | §1 `action_rules.json`, §3 `ActionRulesSource`, `LoadControlsSetup`, §4 Bloc |
| RF-11, 12, 22 | §2.2 `ActionZone`, §5 `ActionButtonComponent` y `ControlsGame` |
| RF-13, 14, 15 | §5 `ActionButtonComponent`, `ActionController` |
| RF-16, 17, 18 | §2.2 `ActionButtonModel`, §7.2, `AppLogger.debug` |
| RF-19, 20 | §2.2 `TouchClassifier`, §7.1, §7.2 |
| RF-21 | §1 ARB, §2.2 `ValidateActionTexts`, §4 vista |
| RF-23, 24, 25, 26 | §5 `TargetContourComponent`, silueta de los componentes, §7.6 |
| RF-27 | §1 `.tmx` y `seta.png` |
| RF-28 | §6 (todo solo dev) |
| RF-29 | §5 `ControlsGame` (`_stopEverything`, reanudar) |
| RNF-1 | §1 ARB |
| RNF-2 | §5 (sin trabajo por fotograma más que los candidatos con acción) y medición manual |
| RNF-3 | §5 `ActionZone` (hueco 96 × 96) |
| RNF-4 | §1 dorado de la guía y `AppColors` |

## Estrategia de tests (mocktail y bloc_test; éxito, error y vacío)
Siguen la skill tests-flame y el espejo de `lib/` en `test/`.
| Qué | Casos | RF |
| --- | --- | --- |
| `ActionTargetFinder` / `FindActionTarget` (dominio, sin Flame) | casa, seta y perro; alcance 1,5 y 2 exactos (inclusivo) y justo fuera; ángulo 45° exacto y 45,1°; distancia 0 con la mirada contraria; árbol sin acción; empate de 0,05 (gana el más bajo) y 0,06; margen 0,25 exacto y mayor; cambio a ninguno y desde ninguno; intervalo de 150 ms (149 y 150); NaN → `InvalidPositionFailure`; vacío (sin candidatos) | 1 a 4, 10 |
| `FacingModel` | inicial abajo en pantalla; desplazamiento real frente al pedido; no cambia con muro, con inclinación < 10 % ni con ruta cancelada; hacia el objeto al llegar; distancia 0 | 6 a 9 |
| `ActionZone` | hueco a cada lado; dentro de la zona segura; borde incluido; cambia con el tamaño | 11, 12, 22 |
| `ActionButtonModel` | primer dedo manda; segundo se ignora; entra deslizando no pulsa; sale = descartado; mantenido = una acción; cancelar sin registro | 16 a 20 |
| `TouchClassifier` (cambio) | dedo en el hueco no es ruta ni joystick (tap, mantener, arrastrar); segundo dedo en el hueco con joystick activo; dedo que sale; dedo de suelo que entra; cancel | 19, 20 y 004 RF-5, 18, 40 |
| `ActionRulesSource` y repositorio | JSON válido (el real del disco con `readActionRules()`), fichero ausente, mal formado, cada valor inválido, acciones repetidas, fuente que explota | 10, 30 |
| `ValidateActionTexts` (mocktail del catálogo) | éxito, clave ausente en es o en en, texto de 0 o 15 caracteres, vacío | 21, 30 |
| `ControlsTestBloc` (`bloc_test`) | éxito → Loading, Ready; reglas inválidas y textos inválidos → Failed con incidencias | 30 |
| Parser y mapa | huella enlazada a casa y árboles; seta sin huella; mapa de 12 × 12 igual que antes; test de CI del `.tmx` con la seta (en zona transitable, sin colisión, alcanzable desde el inicio por `FindPath`) | 27 |
| Componentes (botón, contorno) | textos, opacidades, hundimiento de 80 ms, parpadeo de 150 ms con `dt`, un solo contorno, prioridad | 13 a 15, 23 a 26 |
| Juego (`testWidgets` con `ControlsGameHarness`, `advance`) | acercarse a la casa → «Entrar» y contorno; seta → «Recoger»; árbol → «Usar»; perro acariciable acercándose; botón a cada lado; dedo en el joystick y otro en el botón; pulsar no cancela la ruta ni el joystick; toque en el hueco no es ruta; log `action=… target=…` en un `FakeAppLogger`; segundo plano y cambio de tamaño; recarga sin restos | 5, 11 a 20, 22 a 26, 29 |
| Vista (`ControlsGameView`) | cambio de idioma actualiza los textos | 21 |
| Arquitectura | `lib/features/controls/` sigue sin importar `data` desde `domain`; lib/game solo llama a casos de uso | constitución |
| Manual en el emulador, horizontal, dev | Criterios de finalización de la spec: casa, seta, árbol, perro, ambos lados del joystick, dos pulgares, 60 fps en profile, prod sin botón ni seta | todos |
Tiempo: reloj falso (`FakeGameClock`) donde haya hora de juego; el resto con el `dt` que fabrica el test, en pasos de 10 ms. Sin `DateTime.now()`.

## Riesgos
- **«Zona muerta» del 10 %:** la 004 no tiene una; el plan la aplica solo a la mirada. Si diseño quiere que el joystick tampoco mueva por debajo del 10 %, es un cambio de la 004.
- **`depthPriority`:** el contorno necesita quedar justo detrás del objetivo; hay que comprobar que la regla de prioridad deja ese hueco.
- **Latencia del caso de uso asíncrono:** el objetivo se resuelve con `await`; con el patrón `_working`/`_carry` queda a un fotograma como mucho (RF-1 dice «en el siguiente fotograma»).
- **Contorno por silueta:** coste de dibujo bajo (un componente), pero hay que medirlo en profile (RNF-2); en el emulador la medida no concluye, el usuario lo comprueba en un móvil real.
- **Casa grande:** la distancia es a su huella, que es pequeña frente al sprite; se prueba en el emulador que «Entrar» aparece donde se espera.
- **El `.tmx` a mano y `seta.png`:** el usuario debe abrirlo en Tiled; el test de CI cubre las reglas del validador, no la vista de Tiled.

## Previsión de tareas (10; el detalle va en tasks.md)
1. Datos y reglas: `action_rules.json`, esquema, `DesignCollection`, `ActionRules`, fuente y repositorio [DEV freezed].
2. Mapa: huella en `MapObject` y parser, seta y su test de CI [DEV freezed].
3. Dominio del objetivo: `Footprint`, `ActionTargetFinder`, `FindActionTarget`.
4. Mirada, zona del hueco y modelo del botón.
5. `TouchClassifier` y `TouchEvent` (cambio de la 004).
6. Textos: ARB, `ActionTextCatalog`, `ValidateActionTexts`, Bloc y `LoadControlsSetup`/`ControlsSetup` [DEV gen-l10n] (pide aprobación por `core/di`).
7. `AppLogger.debug` y color dorado en `AppColors` (piden aprobación por `core/`).
8. Componentes: botón y contorno, siluetas.
9. `ActionController` y `ControlsGame`: entrada, mirada, RF-7, ciclo de vida, tamaño y lado.
10. Comprobación en el emulador y cierre (MEMORY.md, Jira).
