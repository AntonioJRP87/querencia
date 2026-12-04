# Plan 001c — Datos de diseño, herramientas de equipo y CI
Estado: aprobado. Spec: specs/001c-datos-herramientas/spec.md. Rama: feat/001c-datos-herramientas. Sin código en esta fase.

Derivado del plan maestro specs/001-base/plan.md (aprobado el 2026-12-02), que sigue siendo la referencia de las decisiones comunes. Los apartados copiados conservan su numeración original; los recortes indican lo que se difiere a otra parte.

## Alcance
Datos de diseño en JSON con validador propio y su test de CI, reloj acelerado de dev, menú de depuración y controles de tiempo en la pantalla de prueba, selector de idioma y ausencia simulada, y ampliación del CI (umbral de cobertura que bloquea y builds de Android e iOS). Cubre RF-19 a 25, 37, 38, 42, 46 a 49 y RNF-1.

## Dependencias nuevas que se instalan en esta parte (aprobadas en el plan maestro, §0)
- Ninguna nueva (todas llegaron en 001a y 001b).

## Estado de partida
Parte de lo que dejan 001a, 001d, 001b y 001e: arranque con `StartupBloc`, reloj, base de datos con la tabla `dev_time_state`, pantalla de prueba con hueco opcional para los controles de dev, `LocaleBloc` y sabores. `ci.yml` con un solo job `check` y `tool/coverage_summary.sh` que solo informa.

# Plan técnico

### 3.1 Configuración y sabores (RF-18, 19, 20)
| Archivo | Responsabilidad | RF |
|---|---|---|
| `core/config/flavor.dart` | `enum Flavor { dev, prod }` | RF-18 |
| `core/config/app_config.dart` | `AppConfig(flavor)` con `isDev`; se pasa al bootstrap y se registra en DI | RF-19, 20 |
| `main_dev.dart` | Crea `AppConfig(dev)` y llama a `bootstrap` con los registros extra de depuración y la ruta del menú de depuración | RF-19 |
| `main_prod.dart` | Crea `AppConfig(prod)` y llama a `bootstrap` sin nada de depuración | RF-20 |
| `core/app/bootstrap.dart` | Orden: bloquear orientación → registrar dependencias → `runApp`. Captura errores no controlados y los pasa al logger | RF-9, 36 |

> **Recorte en esta parte:** se completa `main_dev.dart` con el registro `extra` de depuración, la ruta `/debug` y el constructor del widget de controles; `main_prod.dart` no cambia.

### 3.3 Reloj (RF-26 a RF-30, RF-21)
| Archivo | Responsabilidad |
|---|---|
| `core/time/game_clock.dart` | `GameClock` con `DateTime now()`. Única fuente de la hora de juego |
| `core/time/system_game_clock.dart` | Implementación con la hora local del dispositivo. **Único sitio del proyecto con `DateTime.now()`** (CLAUDE.md) |
| `core/time/adjustable_game_clock.dart` | `AdjustableGameClock` (extiende `GameClock`): `setSpeed(x)`, `skipDays(n)`, estado actual. Implementación para dev con ancla (ver §5.2) |
| `core/time/ticker.dart` | `Ticker.every(Duration)` → `Stream<void>`; implementación con `Stream.periodic`. Permite que un Bloc refresque la hora y que los tests lo controlen sin esperas reales |
| `core/time/catch_up.dart` | Entidad `CatchUp` y función pura `calculateCatchUp(now, lastPlayedAt)` (§5.1) |
Constantes de tiempo (15 min, 60 días, 30 s): son reglas de juego → `assets/data/time_rules.json` (§6), no fijas en el código (CLAUDE.md).

> **Recorte en esta parte:** solo `adjustable_game_clock.dart`.

### 3.5 Dependencias (RF-6, 7)
- `core/di/injection_container.dart`: instancia única de get_it; `configureDependencies(AppConfig, {List<void Function(GetIt)> extra})` y `resetDependencies()` (RF-7; para tests, vacía el contenedor).
- Un archivo por funcionalidad en `core/di/`: `register_core.dart`, `register_session.dart`, `register_settings.dart`, `register_design_data.dart`, y `register_debug_tools.dart` (solo lo importa `main_dev.dart`).
- Servicios y repositorios: `registerLazySingleton`. Blocs: `registerFactory`. Los Bloc de ámbito global (idioma, arranque, autoguardado) los crea un `BlocProvider` en la raíz.

> **Recorte en esta parte:** se añaden `register_design_data.dart` y `register_debug_tools.dart` (este solo lo importa `main_dev.dart`).

### 4.1 `session` (RF-27, 28, 29, 32, 40, 47, 48 y RF-12)
**Domain**
- Entidad `SessionSnapshot`: `lastPlayedAt` (nulo si nunca se jugó) y `hasSavedGame`.
- Entidad `CatchUp`: `previousLastPlayedAt?`, `elapsed`, `steps`, `wasCapped`, `clockWentBack`.
- `SessionRepository`: `getSnapshot()`, `saveLastPlayedAt(DateTime)`, `forceLastPlayedAt(DateTime)` (solo dev), `getDevTimeState()`, `saveDevTimeState(...)`.
- Casos de uso (todos devuelven `Either<Failure, T>`; el tiempo entra por `GameClock` inyectado):
  | Caso de uso | Qué hace | RF |
  |---|---|---|
  | `OpenSession` | Lee la última vez jugada, calcula `CatchUp` con `clock.now()`, guarda la nueva última vez jugada y devuelve el `CatchUp` | RF-28, 29 |
  | `SaveLastPlayed` | Guarda `clock.now()` si es mayor que la guardada (nunca retrocede) | RF-27, 29, 32 |
  | `HasSavedGame` | Existe partida guardada | RF-12 |
  | `GetSessionSnapshot` | Para la pantalla de prueba | RF-40 |
  | `SimulateAbsence(days)` *(dev)* | Fuerza la última vez jugada a `now - N días` | RF-47 |
  | `LoadDevTimeState`, `SaveDevTimeState` *(dev)* | Conserva velocidad y salto entre aperturas | RF-48 |
**Data**: `SessionRepositoryImpl` sobre las tablas `session_state` y `dev_time_state` (§7); todo dentro de `guard`.
**Presentation**: `AutosaveBloc` (§5.3) y `StartupBloc` (§5.4).

> **Recorte en esta parte:** solo los casos de uso de dev: `SimulateAbsence`, `LoadDevTimeState`, `SaveDevTimeState`.

### 4.3 `design_data` (RF-22 a RF-25, 49)
**Domain**
- `DesignCollection { animals, crops, recipes, prices, neighbors, schedules, quests }`.
- `DesignDataIssue(file, path, reason)` y `DesignDataFailure(issues)`.
- `DesignDataRepository`: `loadRaw(collection)` → `Either<Failure, List<Map<String, Object?>>>` y `loadSchema(collection)`.
- `SchemaValidator` (Dart puro, §6.2): valida un documento contra un esquema y devuelve la lista de `DesignDataIssue`.
- Caso de uso `ValidateDesignData`: valida las 7 colecciones y devuelve `Right(unit)` o `Left(DesignDataFailure)` con **todos** los problemas.
- Los registros se quedan sin tipar (mapas): la tipificación de animales, cultivos, etc. llega con las specs de cada funcionalidad (fuera de alcance).
**Data**: `AssetDesignDataSource` (lee `assets/data/*.json` y `schemas/*.json` con `rootBundle`) y `DesignDataRepositoryImpl`.
**Presentation**: nada propio; `StartupBloc` llama a `ValidateDesignData`. En dev se muestra el detalle; en prod solo la pantalla genérica (§5.4).

### 4.5 `debug_tools` (solo dev; RF-19, 21, 42, 46, 47, 48)
Solo presentation. `DebugMenuPage` (ruta `/debug`, registrada solo desde `main_dev`) con: velocidad ×1/×60/×1440, salto de días, «Simular ausencia de N días» y selector de idioma. `DebugMenuBloc` (§5.7). Los controles de velocidad y salto de días son un único widget, `DebugTimeControls`, que se usa en el menú (RF-19) y en la pantalla de prueba (RF-42); ambos leen el estado del reloj ajustable, por lo que no se desincronizan. Vive en `debug_tools/presentation`; `home_test` solo lo recibe de `main_dev` como un constructor de widget opcional (nulo en prod), para que prod no lo importe (RF-20).

### 5.2 Reloj acelerado de dev (RF-21, 48)
```
estado persistido: speed (1, 60, 1440), offset = tiempoJuego - tiempoReal
now() = base.now() + offset + (base.now() - ancla) * (speed - 1)     # tras re-anclar
setSpeed(x): offset = now() - base.now(); ancla = base.now(); speed = x; guardar estado
skipDays(n): offset += n días; guardar estado          # solo hacia delante, n > 0
al arrancar en dev: cargar estado persistido; si falta, speed = 1 y offset = 0
```
En prod no existe esta clase ni su registro (RF-20). Si el reloj real retrocede, `OpenSession` ya lo trata (RF-29).

### 5.3 Autoguardado (RF-27, 32 y RF-47)
```
AutosaveBloc, estado: status, lastSavedAt, suspended
AutosaveStarted:        si no hay temporizador → ticker.every(30 s) (de time_rules.json)
AutosaveTicked:         si no suspended → SaveLastPlayed()
AppLifecycleChanged(paused|inactive|detached): si no suspended → SaveLastPlayed()
AppLifecycleChanged(resumed): reanudar el ticker
AutosaveSuspended:      suspended = verdadero      # tras «Simular ausencia», para que el siguiente
                                                   # guardado no borre la ausencia; se reinicia al reabrir
Resultado Left → status = failure y el logger registra el error
```

> **Recorte en esta parte:** se añade el evento `AutosaveSuspended`.

### 5.4 Arranque (RF-23 a RF-25, 34)
```
StartupRequested:
  emitir InProgress
  db = databaseOpener.open()                    # Left → Failed(storage)   (RF-34)
  design = ValidateDesignData()                 # Left → Failed(designData(issues)) (RF-24, 25)
  catchUp = OpenSession()                       # Left → Failed(storage)
  emitir Ready(catchUp)
Presentación:
  InProgress → indicador de carga con texto ARB
  Failed(storage) → ErrorPage con mensaje de «no se pudo abrir la partida; no se ha modificado nada»
  Failed(designData) en dev → ErrorPage con lista «archivo · campo · motivo» (RF-24)
  Failed(designData) en prod → el logger registra todo y ErrorPage genérica (RF-25)
  Ready → la app (router)
```
La validación se ejecuta en **ambos** sabores: RF-23 la pide en dev y RF-25 exige reaccionar en prod ante datos inválidos, y es barata (7 archivos pequeños). Solo cambia lo que se muestra.

> **Recorte en esta parte:** se añade el paso de validación de datos de diseño al `StartupBloc` y las pantallas de error de datos (detalle en dev, genérica en prod).

### 5.7 Menú de depuración (RF-19, 21, 46, 47, 48)
```
DebugSpeedSelected(x):   clock.setSpeed(x)
DebugDaysSkipped(n):     clock.skipDays(n)
DebugAbsenceSimulated(n): SimulateAbsence(n); AutosaveSuspended; mensaje «cierra y reabre la app»
DebugLanguageSelected(l): LocaleChanged(l) del LocaleBloc
```

### 6.1 Datos de diseño (RF-22 a RF-25, 49)
- `assets/data/`: `animals.json`, `crops.json`, `recipes.json`, `prices.json`, `neighbors.json`, `schedules.json`, `quests.json` y `time_rules.json` (`stepMinutes: 15`, `maxCatchUpDays: 60`, `autosaveSeconds: 30`). Cada colección lleva `schemaVersion` y una lista `items` con **un registro de ejemplo mínimo** (el contenido real queda fuera de alcance).
- `assets/data/schemas/<nombre>.schema.json` para cada archivo.
- Declarados en `pubspec.yaml` (`assets:`).

> **Recorte en esta parte:** `time_rules.json` ya existe desde 001b; aquí se le añade su esquema y se crean las otras siete colecciones.

### 6.2 Validador propio
Subconjunto de JSON Schema: `type`, `required`, `properties`, `items`, `enum`, `minimum`, `maximum`, `additionalProperties`. Cada incumplimiento produce un `DesignDataIssue` con archivo, ruta del campo (por ejemplo `items[0].price`) y motivo. Se documenta en el README de datos. Alternativa descartada: el paquete json_schema (dependencia nueva sin necesidad).

### 6.3 Claves ARB (es y en, mismas claves; todo con `@` de metadatos)
`appTitle` · `startupLoading` · `errorGenericTitle` · `errorGenericBody` · `errorStorageTitle` · `errorStorageBody` · `errorDesignDataTitle` · `errorDesignDataItem(file, field, reason)` · `placeholderComingSoon` · `homeTestTitle` · `homeTestGameTime(time)` · `homeTestLastPlayed(date)` · `homeTestNeverPlayed` · `homeTestCatchUpSteps(n)` (**plural**) · `homeTestCatchUpCapped` · `homeTestClockWentBack` · `homeTestOpenDebug` · `coinsAmount(amount)` · `languageSpanish` · `languageEnglish` · `debugMenuTitle` · `debugSpeedLabel` · `debugSpeedValue(x)` · `debugSkipDays(n)` (**plural**) · `debugSimulateAbsence(n)` · `debugAbsenceDone` · `debugLanguageLabel`.

> **Recorte en esta parte:** claves de esta parte: `errorDesignDataTitle`, `errorDesignDataItem`, `homeTestOpenDebug`, `debugMenuTitle`, `debugSpeedLabel`, `debugSpeedValue`, `debugSkipDays` (plural), `debugSimulateAbsence`, `debugAbsenceDone`, `debugLanguageLabel`.

### 6.5 CI (RF-37, 38) — amplía `.github/workflows/ci.yml`
- Se mantiene el job `check` (nombre intacto: es el check obligatorio). `flutter test --coverage` ya ejecuta los tests de capas, de ARB y de datos de diseño (RF-3, 14, 49), así que bloquean la integración sin pasos nuevos.
- `tool/coverage_summary.sh`: excluye de la cobertura el código generado (`*.g.dart`, `l10n/generated`) y **falla** si domain < 80 % o global < 60 % (tras aprobar el punto 4). Con domain sin líneas sigue mostrando «sin datos» y falla solo en cuanto exista domain bajo el umbral.
- Jobs nuevos `build-android` (ubuntu) y `build-ios` (macos), con `if: github.event_name == 'push'`, matriz de sabores `dev` y `prod`: `flutter build apk --flavor <f> -t lib/main_<f>.dart` y `flutter build ios --flavor <f> -t lib/main_<f>.dart --no-codesign`. Mismas acciones fijadas por SHA que el job actual.
- No añaden permisos ni secretos.


## Mapa RF → parte del plan
| RF | Dónde |
|---|---|
| RF-19, 46 | §4.5 (menú), §5.7 |
| RF-20 | §3.1, §3.5 y test del grafo de imports de `main_prod` |
| RF-21, 48 | §3.3, §5.2 |
| RF-22 a 25, 49 | §4.3, §5.4, §6.1, §6.2 |
| RF-37, 38 | §6.5 |
| RF-42 | §4.4 y §4.5 (`DebugTimeControls` en la pantalla de prueba) |
| RF-47 | §4.1, §5.3, §5.7 |
| RNF-1 | §6.5 (umbral) |

## Decisiones técnicas aplicables (con alternativa descartada)
2. **Validador de esquema propio.** Descartado: json_schema, dependencia nueva para 7 archivos pequeños.
6. **La ausencia simulada suspende el autoguardado** hasta el siguiente arranque. Descartado: guardar un indicador persistente (más estado en el esquema por una herramienta solo de dev).
7. **Validar los datos en dev y prod.** Descartado: validar solo en dev y en prod esperar al primer fallo de lectura (no cumple RF-25 de forma fiable).
8. **Registros de diseño sin tipar** (mapas). Descartado: entidades de animales, cultivos, etc. (son de otras specs y obligarían a inventar campos del GDD).
9. **Controles de tiempo incrustados en la pantalla de prueba y también en el menú de depuración, con un widget compartido** (RF-19 y RF-42; decisión del usuario). Descartado: controles solo en el menú (incumple RF-42) y dos implementaciones distintas.

## Estrategia de tests (mocktail, bloc_test; éxito, error y vacío)
Soporte: `FakeGameClock`, `FakeTicker`, mocks de repositorio, JSON reales del disco en el test de CI.
| Qué | Tests | RF |
|---|---|---|
| `AdjustableGameClock` | ×1/×60/×1440, salto de días, persistencia y restauración, salto no negativo | RF-21, 48 |
| `SchemaValidator` | éxito, cada tipo de incumplimiento (con archivo, campo y motivo), vacío | RF-23, 24 |
| `ValidateDesignData` | éxito, `Left` con varias incidencias, colección vacía | RF-24, 25 |
| **Test de CI de datos** | Lee todos los `assets/data/*.json` del disco y los valida con sus esquemas; falla si falta un esquema o sobra un archivo | RF-49 |
| **Test de capas** (ampliación) | Grafo de imports alcanzable desde `main_prod.dart` sin `features/debug_tools` | RF-20 |
| `injection_container` (ampliación) | dev registra depuración y reloj acelerado; prod no | RF-19, 20 |
| Casos de uso de dev | `SimulateAbsence` (éxito, error, vacío), estado del tiempo guardado y restaurado | RF-47, 48 |
| Blocs con bloc_test | `DebugMenuBloc` (velocidad, salto, ausencia, idioma), `AutosaveBloc` con suspensión, `StartupBloc` con datos de diseño inválidos en dev y en prod | RF-23 a 25, 46 a 48 |
| Widget | `DebugTimeControls` y su presencia solo en dev en la pantalla de prueba | RF-42 |
| Verificación del CI | PR de prueba con JSON roto (falla), con cobertura baja (falla) y válida (pasa); push a develop genera los 4 builds | RF-37, 38, 49 |
| Manual en emulador, horizontal, sabor dev | Controles ×1/×60/×1440 y salto de días; «Simular ausencia de 3 días» y reabrir muestra 288 pasos; cambio de idioma desde el menú; romper un JSON muestra archivo, campo y motivo; sabor prod sin menú ni controles | RF-19, 21, 24, 42, 46 a 48 |

## Previsión de tareas
Unas 12-14 tareas de 20-30 min: validador y esquemas; JSON de ejemplo; repositorio y caso de uso de validación; test de CI de datos; paso de validación en el arranque y pantallas de error; reloj acelerado; casos de uso de dev; `DebugMenuBloc` y página; `DebugTimeControls` en la pantalla de prueba; registro y ruta solo en dev; ampliación del test de capas; umbral de cobertura; builds de CI; pruebas manuales.
