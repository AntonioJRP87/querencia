# Plan 001 — Base técnica del proyecto
Estado: aprobado y dividido en 001a-cimientos, 001d-plataforma, 001b-tiempo-guardado y 001c-datos-herramientas (cada parte tiene su plan derivado). Spec: specs/001-base/spec.md (aprobada, sin dudas abiertas). Sin código en esta fase.

## 0. Decisiones del usuario sobre los puntos abiertos (resueltas)
1. **Dependencias nuevas: aprobadas todas** (constitución, principio 1). very_good_analysis, build_runner, drift_dev, sqlite3_flutter_libs, path_provider, path, intl, flutter_localizations y equatable. Sin dependencias para: validador de esquema JSON (propio, §6.2), logger (propio sobre `dart:developer`), preferencias (van a Drift) ni arquitectura de capas (test propio, sin import_lint ni custom_lint).
2. **Esquema de Drift v1: aprobado** tal como está en §7.
3. **Carpeta nueva `core/database`: aprobada.**
4. **Umbral de cobertura que bloquea: aprobado.** El CI de la spec 002 pasa de informar a fallar con domain < 80 % o global < 60 % (§6.5).
5. **RF-37 corregido en la spec:** el CI ya existía (spec 002); esta spec lo amplía.
6. **iOS: los sabores los crea Claude** editando el proyecto de Xcode y los `.xcconfig`, sin pasos [DEV] manuales. El usuario da permiso para lo que haga falta en Xcode.
7. **Builds en CI aprobados:** Android (dev y prod) en ubuntu e iOS (dev y prod, `--no-codesign`) en macos, solo en `push` a develop y main.
8. **Controles de tiempo acelerado en la pantalla de prueba** (RF-42): se incrustan en `HomeTestPage` en dev (§4.4, §4.5).
**Pendiente:** aprobar el plan y decidir si se divide en 001a, 001b y 001c (§12). Con unas 35-40 tareas, la skill pide proponer la división.

## 1. Estado de partida (comprobado)
- Proyecto Flutter recién creado: `lib/main.dart` y `test/widget_test.dart` de plantilla; sin `core`, `features` ni `game`.
- `pubspec.yaml` solo con `flutter_lints`; `analysis_options.yaml` con `flutter_lints`.
- Android: `applicationId com.antoniojrp.querencia`, `minSdk = flutter.minSdkVersion`, sin sabores, sin orientación bloqueada. iOS: `IPHONEOS_DEPLOYMENT_TARGET = 13.0`, retrato permitido (iPhone e iPad), sin Podfile.
- `ci.yml` con un job `check` (format, analyze, test --coverage, resumen, artefacto); `tool/coverage_summary.sh` solo informa.
- README de 17 líneas.

## 2. Estructura general (RF-1, RF-2)
```
lib/
  main_dev.dart, main_prod.dart      Puntos de entrada por sabor
  core/
    app/        App raíz, arranque (bootstrap), observador de ciclo de vida
    config/     Flavor y AppConfig
    database/   Base de datos Drift (esquema, migraciones)
    di/         Contenedor y un registro por funcionalidad
    errors/     Failure, UseCase, logger, helper guard
    l10n/       ARB, formateadores, generado
    router/     Rutas, nombres, redirección
    time/       Reloj, ticker, cálculo de recuperación
    ui/         Tema, zona segura, pantalla de error genérica
  features/
    session/        Última vez jugada, recuperación al abrir, existencia de partida
    settings/       Idioma elegido
    design_data/    Carga y validación de los JSON de diseño
    home_test/      Pantalla de inicio de prueba (solo presentation)
    debug_tools/    Menú de depuración (solo sabor dev; solo presentation)
  game/         QuerenciaGame y su componente de prueba
assets/data/    JSON de diseño + schemas/
```
Reglas de dependencia (se documentan en el README, RF-2, y las comprueba el test de §10):
- **domain**: solo Dart puro, fpdart, `core/errors` y `core/time`. Sin Flutter, `dart:ui`, `dart:io`, Drift, Bloc, get_it, go_router ni Flame, y sin `data` ni `presentation`.
- **data**: implementa los repositorios de su domain; es la única capa que usa Drift y `dart:io`.
- **presentation**: Bloc, páginas y widgets; usa casos de uso. No importa `data` (regla añadida para que un Bloc no llegue a Drift; consistente con principio 3).
- **lib/game**: solo casos de uso y entidades de `domain` (principio 3). Sin `data`, `presentation`, Drift ni `core/di`.
- **core/**: no importa `features/` salvo `core/di`, `core/router` y `core/app`, que son la raíz de composición.
- **Sabor prod**: nada alcanzable desde `main_prod.dart` importa `features/debug_tools` (RF-20).

## 3. Núcleo (`core/`)

### 3.1 Configuración y sabores (RF-18, 19, 20)
| Archivo | Responsabilidad | RF |
|---|---|---|
| `core/config/flavor.dart` | `enum Flavor { dev, prod }` | RF-18 |
| `core/config/app_config.dart` | `AppConfig(flavor)` con `isDev`; se pasa al bootstrap y se registra en DI | RF-19, 20 |
| `main_dev.dart` | Crea `AppConfig(dev)` y llama a `bootstrap` con los registros extra de depuración y la ruta del menú de depuración | RF-19 |
| `main_prod.dart` | Crea `AppConfig(prod)` y llama a `bootstrap` sin nada de depuración | RF-20 |
| `core/app/bootstrap.dart` | Orden: bloquear orientación → registrar dependencias → `runApp`. Captura errores no controlados y los pasa al logger | RF-9, 36 |

### 3.2 Errores y casos de uso (RF-8, 9)
| Archivo | Responsabilidad |
|---|---|
| `core/errors/failure.dart` | `Failure` base abstracta con mensaje y causa opcional; subtipos `StorageFailure`, `MigrationFailure`, `UnexpectedFailure`. (`DesignDataFailure` vive en `design_data/domain`) |
| `core/errors/use_case.dart` | `UseCase<T, P>` con `Future<Either<Failure, T>> call(P)` y `NoParams` |
| `core/errors/app_logger.dart` | Interfaz `AppLogger` (`info`, `error`) y su única implementación sobre `dart:developer`; un solo registro en DI |
| `core/errors/guard.dart` | Función que ejecuta una operación, convierte cualquier excepción en `Left(Failure)` y la registra en el logger. Los repositorios de `data` la usan; así ningún caso de uso lanza hacia presentation |

### 3.3 Reloj (RF-26 a RF-30, RF-21)
| Archivo | Responsabilidad |
|---|---|
| `core/time/game_clock.dart` | `GameClock` con `DateTime now()`. Única fuente de la hora de juego |
| `core/time/system_game_clock.dart` | Implementación con la hora local del dispositivo. **Único sitio del proyecto con `DateTime.now()`** (CLAUDE.md) |
| `core/time/adjustable_game_clock.dart` | `AdjustableGameClock` (extiende `GameClock`): `setSpeed(x)`, `skipDays(n)`, estado actual. Implementación para dev con ancla (ver §5.2) |
| `core/time/ticker.dart` | `Ticker.every(Duration)` → `Stream<void>`; implementación con `Stream.periodic`. Permite que un Bloc refresque la hora y que los tests lo controlen sin esperas reales |
| `core/time/catch_up.dart` | Entidad `CatchUp` y función pura `calculateCatchUp(now, lastPlayedAt)` (§5.1) |
Constantes de tiempo (15 min, 60 días, 30 s): son reglas de juego → `assets/data/time_rules.json` (§6), no fijas en el código (CLAUDE.md).

### 3.4 Base de datos (RF-31, 33, 34) — ver esquema en §7
| Archivo | Responsabilidad |
|---|---|
| `core/database/app_database.dart` | Clase Drift con las tablas de §7, `schemaVersion = 1` y estrategia de migración paso a paso (sin pasos todavía) |
| `core/database/database_opener.dart` | Abre el archivo en la carpeta de datos de la app. Si falla al abrir o al migrar, devuelve `Left(StorageFailure/MigrationFailure)` **sin borrar ni renombrar el archivo** (RF-34) |
| `core/database/app_database.g.dart` | Generado ([DEV] `build_runner`) |
| `drift_schemas/drift_schema_v1.json` | Volcado del esquema v1 (`drift_dev schema dump`) para generar los tests de la primera migración real |

### 3.5 Dependencias (RF-6, 7)
- `core/di/injection_container.dart`: instancia única de get_it; `configureDependencies(AppConfig, {List<void Function(GetIt)> extra})` y `resetDependencies()` (RF-7; para tests, vacía el contenedor).
- Un archivo por funcionalidad en `core/di/`: `register_core.dart`, `register_session.dart`, `register_settings.dart`, `register_design_data.dart`, y `register_debug_tools.dart` (solo lo importa `main_dev.dart`).
- Servicios y repositorios: `registerLazySingleton`. Blocs: `registerFactory`. Los Bloc de ámbito global (idioma, arranque, autoguardado) los crea un `BlocProvider` en la raíz.

### 3.6 Idiomas (RF-13 a RF-17)
| Archivo | Responsabilidad |
|---|---|
| `l10n.yaml` | Config de `flutter gen-l10n`: `arb-dir: lib/core/l10n/arb`, plantilla `app_es.arb`, salida en `lib/core/l10n/generated` |
| `core/l10n/arb/app_es.arb`, `app_en.arb` | Claves de §8, mismas en ambos, con `@` de metadatos, plurales y placeholders ICU |
| `core/l10n/app_formatters.dart` | Fecha, hora, número y monedas del juego según el `Locale` (con `intl`). «Monedas» = moneda del juego: número formateado + texto de ARB, no ISO 4217 |
| `core/l10n/locale_resolver.dart` | Resolución del idioma del dispositivo: `es` si es español, `en` en cualquier otro caso (RF-17) |

### 3.7 Tema e interfaz común (RF-44)
| Archivo | Responsabilidad |
|---|---|
| `core/ui/app_colors.dart` | Paleta cálida y apagada (papel, madera clara, cuero, verde musgo, terracota) con valores **provisionales** a validar por arte |
| `core/ui/app_typography.dart` | Títulos 20 sp en serif suave, cuerpo 14 sp y pequeño 12 sp en sans (GDD 19.0). Las fuentes definitivas las elige arte: se usa la lista de familias del sistema (serif / sans) y se cambia en un solo punto |
| `core/ui/app_theme.dart` | `ThemeData` con la paleta, la tipografía y botones de 48×48 dp mínimo, 8 dp de separación, borde de cuero fino |
| `core/ui/safe_zone.dart` | Widget que deja 32 dp a izquierda y derecha y 8 dp arriba y abajo (GDD 19.0) |
| `core/ui/error_page.dart` | Pantalla de error genérica (RF-25) y variante con detalle (RF-24, RF-34); solo muestra, sin lógica |

### 3.8 App raíz y navegación (RF-10, 11, 12, 39)
| Archivo | Responsabilidad |
|---|---|
| `core/app/app.dart` | `MaterialApp.router` con tema, `locale` del `LocaleBloc`, delegados de l10n y el router. Un `builder` muestra, según el estado de `StartupBloc`, carga, error o la app |
| `core/app/lifecycle_observer.dart` | Widget con `AppLifecycleListener` que solo **envía eventos** al `AutosaveBloc` (sin lógica) |
| `core/router/route_names.dart` | Nombres y rutas constantes: `loading`, `menu`, `createCharacter`, `choosePuppy`, `game`, `notebook`, `map`, `settings`, `credits`, `homeTest`, y hijas de `game`: `backpack`, `profiles`, `shop` (RF-10, 11) |
| `core/router/app_router.dart` | Construye el `GoRouter`. **Ruta inicial: `homeTest`** (RF-39). Las pantallas reales no existen: cada ruta usa `PlaceholderPage` con un texto de ARB. `redirect`: si la ruta es `game` o una hija y `HasSavedGame` devuelve falso → `createCharacter` (RF-12) |
| `core/router/placeholder_page.dart` | Pantalla provisional «Próximamente» con ARB |
La redirección se verifica solo con tests (decisión del usuario); no hay forma de llegar a ella desde la pantalla de prueba.

### 3.9 Orientación (RF-36)
- Android: `android:screenOrientation="sensorLandscape"` en la actividad principal.
- iOS: quitar las orientaciones de retrato de `UISupportedInterfaceOrientations` y de `~ipad` en `Info.plist`.
- Refuerzo en `bootstrap`: `SystemChrome.setPreferredOrientations([landscapeLeft, landscapeRight])`.
- Versiones mínimas (RNF-6): `minSdk = 26`; iOS `IPHONEOS_DEPLOYMENT_TARGET = 15.0`.

## 4. Funcionalidades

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

### 4.2 `settings` (RF-16, 17)
**Domain**: entidad `AppLanguage { es, en }`; `SettingsRepository` (`getLanguage()` devuelve nulo si no hay elección, `saveLanguage`); casos de uso `GetLanguage`, `SaveLanguage`.
**Data**: `SettingsRepositoryImpl` sobre `app_preferences`.
**Presentation**: `LocaleBloc` (§5.5).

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

### 4.4 `home_test` (RF-39 a RF-45)
Solo presentation. `HomeTestPage` (en `SafeZone`, con el tema) contiene: el `GameWidget` de `lib/game`, la hora de juego, la última vez jugada, los pasos recuperados y, solo en dev (`AppConfig.isDev`), los controles de tiempo acelerado incrustados (`DebugTimeControls`: ×1, ×60, ×1440 y salto de días, RF-42) y un botón que abre el menú de depuración. `HomeTestBloc` (§5.6).

### 4.5 `debug_tools` (solo dev; RF-19, 21, 42, 46, 47, 48)
Solo presentation. `DebugMenuPage` (ruta `/debug`, registrada solo desde `main_dev`) con: velocidad ×1/×60/×1440, salto de días, «Simular ausencia de N días» y selector de idioma. `DebugMenuBloc` (§5.7). Los controles de velocidad y salto de días son un único widget, `DebugTimeControls`, que se usa en el menú (RF-19) y en la pantalla de prueba (RF-42); ambos leen el estado del reloj ajustable, por lo que no se desincronizan. Vive en `debug_tools/presentation`; `home_test` solo lo recibe de `main_dev` como un constructor de widget opcional (nulo en prod), para que prod no lo importe (RF-20).

### 4.6 `lib/game/` (RF-39, 43)
| Archivo | Responsabilidad |
|---|---|
| `game/querencia_game.dart` | `FlameGame` mínimo con un fondo y el componente de prueba. No lee datos ni la hora |
| `game/components/pulse_component.dart` | Componente dibujado con el lienzo (sin imágenes): se escala y gira con `dt`, para ver la animación y medir 60 fps. La lógica de animación es una función pura testeable |
El juego no importa `data` ni `presentation` (RF-4).

## 5. Lógica no trivial (pseudocódigo)

### 5.1 Recuperación al abrir (RF-28, 29)
```
calculateCatchUp(now, lastPlayedAt):
  si lastPlayedAt es nulo:
      devolver CatchUp(previous: nulo, elapsed: 0, steps: 0, capped: falso, wentBack: falso)
  raw = now - lastPlayedAt
  si raw < 0:                                   # el reloj retrocedió
      devolver CatchUp(previous: lastPlayedAt, elapsed: 0, steps: 0, capped: falso, wentBack: verdadero)
  maxElapsed = tiempo.maxCatchUpDays * 24 h     # 60 días, de time_rules.json
  elapsed = min(raw, maxElapsed)
  steps = elapsed ~/ tiempo.stepMinutes         # pasos de 15 min, el resto se descarta
  devolver CatchUp(previous: lastPlayedAt, elapsed, steps, capped: raw > maxElapsed, wentBack: falso)

OpenSession(now = clock.now()):
  snapshot = repo.getSnapshot()
  catchUp  = calculateCatchUp(now, snapshot.lastPlayedAt)
  repo.saveLastPlayedAt(max(now, snapshot.lastPlayedAt ?? now))   # nunca retrocede
  devolver catchUp
```
No se simula nada todavía (no hay seres vivos): solo se calcula y se muestra.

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

### 5.5 Idioma (RF-16, 17, 46)
```
LocaleStarted:      guardado = GetLanguage(); locale = guardado ?? resolver(idioma del dispositivo)   # es → es; otro → en
LocaleChanged(l):   locale = l; SaveLanguage(l)            # la interfaz se reconstruye sin reiniciar
```

### 5.6 Pantalla de prueba (RF-40, 41)
```
HomeTestStarted:   snapshot + catchUp del StartupBloc; suscribirse a ticker.every(1 s)
HomeTestTicked:    now = clock.now()
Estado: now, previousLastPlayedAt, steps, wasCapped, clockWentBack
```

### 5.7 Menú de depuración (RF-19, 21, 46, 47, 48)
```
DebugSpeedSelected(x):   clock.setSpeed(x)
DebugDaysSkipped(n):     clock.skipDays(n)
DebugAbsenceSimulated(n): SimulateAbsence(n); AutosaveSuspended; mensaje «cierra y reabre la app»
DebugLanguageSelected(l): LocaleChanged(l) del LocaleBloc
```

## 6. Fuera del código Dart

### 6.1 Datos de diseño (RF-22 a RF-25, 49)
- `assets/data/`: `animals.json`, `crops.json`, `recipes.json`, `prices.json`, `neighbors.json`, `schedules.json`, `quests.json` y `time_rules.json` (`stepMinutes: 15`, `maxCatchUpDays: 60`, `autosaveSeconds: 30`). Cada colección lleva `schemaVersion` y una lista `items` con **un registro de ejemplo mínimo** (el contenido real queda fuera de alcance).
- `assets/data/schemas/<nombre>.schema.json` para cada archivo.
- Declarados en `pubspec.yaml` (`assets:`).

### 6.2 Validador propio
Subconjunto de JSON Schema: `type`, `required`, `properties`, `items`, `enum`, `minimum`, `maximum`, `additionalProperties`. Cada incumplimiento produce un `DesignDataIssue` con archivo, ruta del campo (por ejemplo `items[0].price`) y motivo. Se documenta en el README de datos. Alternativa descartada: el paquete json_schema (dependencia nueva sin necesidad).

### 6.3 Claves ARB (es y en, mismas claves; todo con `@` de metadatos)
`appTitle` · `startupLoading` · `errorGenericTitle` · `errorGenericBody` · `errorStorageTitle` · `errorStorageBody` · `errorDesignDataTitle` · `errorDesignDataItem(file, field, reason)` · `placeholderComingSoon` · `homeTestTitle` · `homeTestGameTime(time)` · `homeTestLastPlayed(date)` · `homeTestNeverPlayed` · `homeTestCatchUpSteps(n)` (**plural**) · `homeTestCatchUpCapped` · `homeTestClockWentBack` · `homeTestOpenDebug` · `coinsAmount(amount)` · `languageSpanish` · `languageEnglish` · `debugMenuTitle` · `debugSpeedLabel` · `debugSpeedValue(x)` · `debugSkipDays(n)` (**plural**) · `debugSimulateAbsence(n)` · `debugAbsenceDone` · `debugLanguageLabel`.

### 6.4 Plataforma
- **Android** (`android/app/build.gradle.kts`): `flavorDimensions`, sabores `dev` (`applicationIdSuffix ".dev"`, nombre «Querencia Dev») y `prod` (id actual `com.antoniojrp.querencia`, nombre «Querencia»); `minSdk = 26`.
- **iOS**: configuraciones y esquemas `dev` y `prod` con identificadores `com.antoniojrp.querencia.dev` y `com.antoniojrp.querencia`, nombre visible distinto; `.xcconfig`, configuraciones de compilación y esquemas compartidos creados por Claude editando `project.pbxproj` y `xcshareddata/xcschemes` (con copia previa del proyecto y comprobación con `xcodebuild -list` y un build de cada sabor). Podfile con `platform :ios, '15.0'`.
- Ejecución: `flutter run --flavor dev -t lib/main_dev.dart` (y `prod`). Hay que actualizar la línea «Ejecutar: pendiente» de CLAUDE.md.

### 6.5 CI (RF-37, 38) — amplía `.github/workflows/ci.yml`
- Se mantiene el job `check` (nombre intacto: es el check obligatorio). `flutter test --coverage` ya ejecuta los tests de capas, de ARB y de datos de diseño (RF-3, 14, 49), así que bloquean la integración sin pasos nuevos.
- `tool/coverage_summary.sh`: excluye de la cobertura el código generado (`*.g.dart`, `l10n/generated`) y **falla** si domain < 80 % o global < 60 % (tras aprobar el punto 4). Con domain sin líneas sigue mostrando «sin datos» y falla solo en cuanto exista domain bajo el umbral.
- Jobs nuevos `build-android` (ubuntu) y `build-ios` (macos), con `if: github.event_name == 'push'`, matriz de sabores `dev` y `prod`: `flutter build apk --flavor <f> -t lib/main_<f>.dart` y `flutter build ios --flavor <f> -t lib/main_<f>.dart --no-codesign`. Mismas acciones fijadas por SHA que el job actual.
- No añaden permisos ni secretos.

### 6.6 README (RF-2)
Estructura de carpetas, reglas de dependencia de §2, cómo ejecutar cada sabor, cómo regenerar Drift y l10n, y formato del esquema de datos.

## 7. Esquema de Drift v1 (RF-31, 33, 34, 48)
Fechas guardadas como milisegundos desde 1970 en UTC (el reloj entrega hora local; se convierte al guardar y al leer).
| Tabla | Columnas | Uso |
|---|---|---|
| `session_state` | `id` (fija en 1), `last_played_at` (nulo), `game_created_at` (nulo) | Última vez jugada; `game_created_at` no nulo ⇒ existe partida (RF-12). Nada la rellena en esta spec; los tests la insertan |
| `app_preferences` | `id` (fija en 1), `language_code` (nulo = seguir al dispositivo) | RF-16, 17 |
| `dev_time_state` | `id` (fija en 1), `speed` (por defecto 1), `offset_millis` (por defecto 0) | RF-48. Existe en ambos sabores por tener un solo esquema; en prod no se escribe nunca |
`schemaVersion = 1`. Migración con `stepByStep` y volcado de esquema versionado en `drift_schemas/`. Con una sola versión no hay migración real que probar; RF-33 se cubre como se explica en §9.

## 8. Mapa RF → parte del plan
| RF | Dónde |
|---|---|
| RF-1, 2 | §2, §6.6 |
| RF-3, 4 | §2, §10 (test de imports) |
| RF-5 | §6.5, `analysis_options.yaml` con very_good_analysis |
| RF-6, 7 | §3.5 |
| RF-8, 9 | §3.2 |
| RF-10, 11, 12 | §3.8 |
| RF-13 a 15, 17 | §3.6, §6.3 |
| RF-16, 46 | §5.5, §4.5 |
| RF-18, 19, 20 | §3.1, §6.4 |
| RF-21, 47, 48 | §3.3, §5.2, §5.3, §5.7, §7 |
| RF-22 a 25, 49 | §4.3, §5.4, §6.1, §6.2 |
| RF-26 a 30 | §3.3, §5.1 |
| RF-31 a 35 | §3.4, §7, §5.4. RF-35: no hay red ni servicios de terceros (comprobación en revisión de dependencias) |
| RF-36 | §3.9 |
| RF-37, 38 | §6.5 |
| RF-39 a 43 | §3.8, §4.4, §4.6, §5.6 |
| RF-44 | §3.7 |
| RF-45 | §5 (todos los estados son Bloc) y test de §10 |
| RNF-1 | §6.5 · RNF-3 | §4.6 y §10 (manual) · RNF-5 | §0 · RNF-6 | §3.9 |

## 9. Decisiones técnicas (con alternativa descartada)
1. **Preferencias en Drift** (tabla `app_preferences`), no en shared_preferences. Descartado: shared_preferences, dependencia nueva y un segundo almacén.
2. **Validador de esquema propio.** Descartado: json_schema, dependencia nueva para 7 archivos pequeños.
3. **Test de imports en vez de import_lint o custom_lint** (decisión del usuario). Descartado: ambos plugins.
4. **Logger propio sobre `dart:developer`.** Descartado: el paquete logger.
5. **`Ticker` inyectable** para refrescar la hora y el autoguardado. Descartado: `Timer.periodic` directo en el Bloc (no testeable sin esperas) y `DateTime.now()` (prohibido fuera de `core/time`).
6. **La ausencia simulada suspende el autoguardado** hasta el siguiente arranque. Descartado: guardar un indicador persistente (más estado en el esquema por una herramienta solo de dev).
7. **Validar los datos en dev y prod.** Descartado: validar solo en dev y en prod esperar al primer fallo de lectura (no cumple RF-25 de forma fiable).
8. **Registros de diseño sin tipar** (mapas). Descartado: entidades de animales, cultivos, etc. (son de otras specs y obligarían a inventar campos del GDD).
9. **Controles de tiempo incrustados en la pantalla de prueba y también en el menú de depuración, con un widget compartido** (RF-19 y RF-42; decisión del usuario). Descartado: controles solo en el menú (incumple RF-42) y dos implementaciones distintas.
10. **Estados y eventos con equatable** (aprobado, §0). Descartado: `==` a mano.
11. **Constantes de tiempo en `time_rules.json`.** Descartado: constantes en Dart (CLAUDE.md: reglas de juego en JSON).
12. **Pantallas provisionales de rutas con un único `PlaceholderPage`.** Descartado: una página por ruta (serían pantallas reales fuera de alcance).
13. **Sin Flame test:** el componente tiene su lógica en una función pura; el dibujo se comprueba a mano. Descartado: flame_test (dependencia nueva).

## 10. Estrategia de tests (mocktail, bloc_test; éxito, error y vacío por caso de uso, repositorio y Bloc)
Soporte: `test/support/fake_game_clock.dart` (hora controlada), `fake_ticker.dart` (stream que el test emite), base de datos Drift en memoria. Todo el tiempo entra por esos dobles.

| Qué | Tests | RF |
|---|---|---|
| `calculateCatchUp` | sin última vez jugada; 0 min; 14 min (0 pasos); 15 min (1 paso); 59 días; 61 días (tope y `wasCapped`); reloj retrocedido | RF-28, 29 |
| `OpenSession`, `SaveLastPlayed` | con repositorio mocktail: éxito, `Left` del repositorio, vacío; la última vez jugada no retrocede | RF-27, 29, 32 |
| `AdjustableGameClock` | ×1/×60/×1440, salto de días, persistencia y restauración, salto no negativo | RF-21, 48 |
| Repositorios sobre Drift en memoria | lectura vacía, guardado, lectura posterior, error de E/S → `Left` | RF-31 |
| `DatabaseOpener` con archivos temporales | archivo corrupto → `Left(StorageFailure)`, bytes **idénticos** y sin base nueva; base con versión de usuario superior → `Left(MigrationFailure)`; base v1 con datos se reabre intacta | RF-33, 34 |
| Migración (RF-33) | Con una sola versión, la migración real no es testeable: se prueba la reapertura sin pérdida y que existe el volcado v1. El primer cambio de esquema añadirá el test generado con `drift_dev schema` | RF-33 |
| `SchemaValidator` | éxito, cada tipo de incumplimiento (con archivo, campo y motivo), vacío | RF-23, 24 |
| `ValidateDesignData` | éxito, `Left` con varias incidencias, colección vacía | RF-24, 25 |
| **Test de CI de datos** | Lee todos los `assets/data/*.json` del disco y los valida con sus esquemas; falla si falta un esquema o sobra un archivo | RF-49 |
| **Test de capas** | Recorre `lib/**` y aplica las reglas de §2 (función pura sobre un mapa archivo→imports); se prueba a sí mismo con fixtures que violan cada regla; incluye el grafo de `main_prod.dart` sin `debug_tools` y la ausencia de `Cubit` y de `setState` en `lib/` | RF-3, 4, 20, 45 |
| **Test de paridad ARB** | Mismas claves y mismos placeholders en es y en; plural correcto (1 y 3) | RF-13, 14, 15 |
| `AppFormatters` | fecha, hora, número y monedas en es y en | RF-15 |
| `locale_resolver` | es → es; fr → en; sin elección → dispositivo | RF-17 |
| `injection_container` | `reset` vacía el contenedor; Blocs son factorías (instancias distintas) y servicios singleton; dev registra depuración y prod no | RF-6, 7, 19, 20 |
| Router | redirección de `/game` y de una hija sin partida → `createCharacter`; con partida entra; ruta inicial = `homeTest`; nombres únicos | RF-10, 11, 12 |
| Blocs con bloc_test | `StartupBloc` (Ready, Failed storage, Failed designData en dev y prod), `AutosaveBloc` (30 s, pausa, suspensión), `LocaleBloc`, `HomeTestBloc`, `DebugMenuBloc`: éxito, error y vacío | RF-16, 23 a 25, 27, 32, 40, 46 a 48 |
| Widget | Pantalla de prueba con Blocs falsos en es y en, con texto al 150 % sin desbordes, tema aplicado, controles de tiempo y botón de depuración solo en dev (en prod no se construyen); `ErrorPage` genérica y con detalle | RF-39 a 42, 44 |
| `PulseComponent` | función de animación pura | RF-39 |
| Manual en emulador, horizontal, sabor dev y prod | Instalar ambos a la vez; rotar a vertical sin cambio; ver el componente animado; cerrar y reabrir conserva la última vez jugada; velocidades y salto de días; «Simular ausencia de 3 días» y reabrir muestra 288 pasos; cambio de idioma sin reiniciar; romper un JSON en dev muestra archivo, campo y motivo; prod sin menú; ~60 fps con el medidor de rendimiento en `--profile` | RF-18 a 21, 36, 39 a 42, 46 a 48, RNF-3 |

Riesgo a verificar en la primera tarea: que `sqlite3` funcione en `flutter test` en el equipo y en el runner de CI (en ubuntu-latest puede hacer falta la biblioteca del sistema). Se comprueba antes de escribir más tests.

## 11. Casos límite de la spec y dónde se cubren
Primera apertura (§5.1) · reloj retrocedido (§5.1) · más de 60 días (§5.1) · tiempo acelerado al cerrar (§5.2, solo dev) · base ilegible o migración fallida (§3.4, §5.4) · idioma no soportado (§3.6) · dato inválido (§5.4) · giro a vertical (§3.9) · cierre abrupto: se pierde como máximo el último intervalo de 30 s (§5.3).

## 12. Orden y tamaño previsto
Previsión: unas 35-40 tareas de 20-30 min. La skill pide proponer dividir si salen más de 10. Propuesta de tres partes, cada una con su rama `feat/NNN-nombre`, PR y VEREDICTO:
- **001a Cimientos:** estructura, very_good_analysis, test de capas, errores, DI, l10n con ARB, tema, orientación y mínimos de plataforma, sabores, README.
- **001b Tiempo y guardado:** reloj, Drift, `session`, `settings`, autoguardado, arranque, rutas con redirección, pantalla de prueba y componente Flame.
- **001c Datos y herramientas:** `design_data` con su test de CI, menú de depuración, tiempo acelerado, umbral de cobertura y builds de CI.
Dependencias entre partes: 001b usa lo de 001a; 001c usa el arranque de 001b. Decídelo antes de `/sdd-tasks`.
