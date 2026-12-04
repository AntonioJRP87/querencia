# Plan 001b — Reloj de juego y guardado local
Estado: aprobado. Spec: specs/001b-tiempo-guardado/spec.md. Rama: feat/001b-tiempo-guardado. Sin código en esta fase.

Derivado del plan maestro specs/001-base/plan.md (aprobado el 2026-12-02), que sigue siendo la referencia de las decisiones comunes. Los apartados copiados conservan su numeración original; los recortes indican lo que se difiere a otra parte.

## Alcance
Reloj de juego e inyectable con su ticker, reglas de tiempo y cálculo de recuperación, base de datos Drift (esquema v1 completo, con las 3 tablas) y su apertura a prueba de fallos, y las funcionalidades `session` y `settings` en dominio y datos. Sin Bloc ni pantallas: el cableado con la interfaz es 001e. Cubre RF-26, 28, 29, 30, 31, 33 y 35, y deja listos los mecanismos de RF-12, 16, 27, 32 y 34 que completa 001e. `assets/data/time_rules.json` trae `stepMinutes` 15, `maxCatchUpDays` 60 y `autosaveSeconds` 30.

## Dependencias nuevas que se instalan en esta parte (aprobadas en el plan maestro, §0)
- Normales: flame (se usa en 001e), drift, path_provider, path. `sqlite3_flutter_libs` se descartó: está fuera de mantenimiento (`+eol`) y `sqlite3` 3.x ya empaqueta SQLite.
- Dev: drift_dev, build_runner.
- [DEV] `flutter pub get` y `dart run build_runner build --delete-conflicting-outputs`.

## Estado de partida
Parte de lo que dejan 001a (estructura, DI con `register_core`, errores y logger, ARB, tema, rutas con placeholders) y 001d (orientación y sabores nativos, con el Podfile aún inexistente). Esta parte añade los plugins nativos de Drift, y con ellos el Podfile, que debe mapear las configuraciones de sabor.

# Plan técnico

### 3.3 Reloj (RF-26 a RF-30, RF-21)
| Archivo | Responsabilidad |
|---|---|
| `core/time/game_clock.dart` | `GameClock` con `DateTime now()`. Única fuente de la hora de juego |
| `core/time/system_game_clock.dart` | Implementación con la hora local del dispositivo. **Único sitio del proyecto con `DateTime.now()`** (CLAUDE.md) |
| `core/time/adjustable_game_clock.dart` | `AdjustableGameClock` (extiende `GameClock`): `setSpeed(x)`, `skipDays(n)`, estado actual. Implementación para dev con ancla (ver §5.2) |
| `core/time/ticker.dart` | `Ticker.every(Duration)` → `Stream<void>`; implementación con `Stream.periodic`. Permite que un Bloc refresque la hora y que los tests lo controlen sin esperas reales |
| `core/time/catch_up.dart` | Entidad `CatchUp` y función pura `calculateCatchUp(now, lastPlayedAt)` (§5.1) |
Constantes de tiempo (15 min, 60 días, 30 s): son reglas de juego → `assets/data/time_rules.json` (§6), no fijas en el código (CLAUDE.md).

> **Recorte en esta parte:** sin `adjustable_game_clock.dart` (001c). Las constantes de tiempo se leen de `assets/data/time_rules.json` con una pequeña fuente de datos de `session` (`TimeRulesSource`); en 001c esos mismos archivos entran en la validación de esquema.

### 3.4 Base de datos (RF-31, 33, 34) — ver esquema en §7
| Archivo | Responsabilidad |
|---|---|
| `core/database/app_database.dart` | Clase Drift con las tablas de §7, `schemaVersion = 1` y estrategia de migración paso a paso (sin pasos todavía) |
| `core/database/database_opener.dart` | Abre el archivo en la carpeta de datos de la app. Si falla al abrir o al migrar, devuelve `Left(StorageFailure/MigrationFailure)` **sin borrar ni renombrar el archivo** (RF-34) |
| `core/database/app_database.g.dart` | Generado ([DEV] `build_runner`) |
| `drift_schemas/drift_schema_v1.json` | Volcado del esquema v1 (`drift_dev schema dump`) para generar los tests de la primera migración real |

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

> **Recorte en esta parte:** solo dominio y datos: sin `AutosaveBloc` ni `StartupBloc` (001e) y sin los casos de uso de dev (`SimulateAbsence`, `LoadDevTimeState`, `SaveDevTimeState`, de 001c); el repositorio sí incluye `getDevTimeState` y `saveDevTimeState` porque la tabla existe desde v1. Los registros en el contenedor (`register_session`, `register_settings`) se hacen en 001e junto al cableado.

### 4.2 `settings` (RF-16, 17)
**Domain**: entidad `AppLanguage { es, en }`; `SettingsRepository` (`getLanguage()` devuelve nulo si no hay elección, `saveLanguage`); casos de uso `GetLanguage`, `SaveLanguage`.
**Data**: `SettingsRepositoryImpl` sobre `app_preferences`.
**Presentation**: `LocaleBloc` (§5.5).

> **Recorte en esta parte:** solo dominio y datos: sin `LocaleBloc` (001e).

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

## 7. Esquema de Drift v1 (RF-31, 33, 34, 48)
Fechas guardadas como milisegundos desde 1970 en UTC (el reloj entrega hora local; se convierte al guardar y al leer).
| Tabla | Columnas | Uso |
|---|---|---|
| `session_state` | `id` (fija en 1), `last_played_at` (nulo), `game_created_at` (nulo) | Última vez jugada; `game_created_at` no nulo ⇒ existe partida (RF-12). Nada la rellena en esta spec; los tests la insertan |
| `app_preferences` | `id` (fija en 1), `language_code` (nulo = seguir al dispositivo) | RF-16, 17 |
| `dev_time_state` | `id` (fija en 1), `speed` (por defecto 1), `offset_millis` (por defecto 0) | RF-48. Existe en ambos sabores por tener un solo esquema; en prod no se escribe nunca |
`schemaVersion = 1`. Migración con `stepByStep` y volcado de esquema versionado en `drift_schemas/`. Con una sola versión no hay migración real que probar; RF-33 se cubre como se explica en §9.

> **Recorte en esta parte:** las tres tablas se crean en esta parte (esquema v1 único y aprobado); `dev_time_state` no se usa hasta 001c.


## Mapa RF → parte del plan
| RF | Dónde |
|---|---|
| RF-26, 30 | §3.3 |
| RF-28, 29 | §5.1 |
| RF-31, 33 | §3.4, §7 |
| RF-35 | sin red ni servicios de terceros (revisión de dependencias en T1) |
| RNF-4 | §7 |
| Mecanismos para 001e | RF-12 (`HasSavedGame`), RF-16 (`SettingsRepository`), RF-27 y RF-32 (`SaveLastPlayed`), RF-34 (`DatabaseOpener`) |

## Decisiones técnicas aplicables (con alternativa descartada)
1. **Preferencias en Drift** (tabla `app_preferences`), no en shared_preferences. Descartado: shared_preferences, dependencia nueva y un segundo almacén.
5. **`Ticker` inyectable** para refrescar la hora y el autoguardado. Descartado: `Timer.periodic` directo en el Bloc (no testeable sin esperas) y `DateTime.now()` (prohibido fuera de `core/time`).
11. **Constantes de tiempo en `time_rules.json`.** Descartado: constantes en Dart (CLAUDE.md: reglas de juego en JSON).

## Estrategia de tests (mocktail, bloc_test; éxito, error y vacío)
Soporte: `FakeGameClock`, `FakeTicker`, Drift en memoria (`NativeDatabase.memory()`).
**Riesgo, primera tarea:** comprobar que `sqlite3` funciona en `flutter test` en el equipo y en el runner de ubuntu del CI antes de escribir más tests.
| Qué | Tests | RF |
|---|---|---|
| `calculateCatchUp` | sin última vez jugada; 0 min; 14 min (0 pasos); 15 min (1 paso); 59 días; 61 días (tope y `wasCapped`); reloj retrocedido | RF-28, 29 |
| `OpenSession`, `SaveLastPlayed` | con repositorio mocktail: éxito, `Left` del repositorio, vacío; la última vez jugada no retrocede | RF-27, 29, 32 |
| Repositorios sobre Drift en memoria | lectura vacía, guardado, lectura posterior, error de E/S → `Left` | RF-31 |
| `DatabaseOpener` con archivos temporales | archivo corrupto → `Left(StorageFailure)`, bytes **idénticos** y sin base nueva; base con versión de usuario superior → `Left(MigrationFailure)`; base v1 con datos se reabre intacta | RF-33, 34 |
| Migración (RF-33) | Con una sola versión, la migración real no es testeable: se prueba la reapertura sin pérdida y que existe el volcado v1. El primer cambio de esquema añadirá el test generado con `drift_dev schema` | RF-33 |
| `SystemGameClock`, `FakeGameClock`, `Ticker` | hora local del dispositivo, hora controlada por el test, emisión controlada; sin `DateTime.now()` fuera de `core/time` | RF-26, RF-30 |
| Ajustes (`settings`) | sin elección guardada devuelve nulo, guarda y relee es y en, valor desconocido tratado como sin elección, error de E/S → `Left` | mecanismo de RF-16 |
| Podfile y sabores de iOS | builds de los dos sabores con los plugins nativos, `xcodebuild -list` y tests de `test/platform` | RF-18 (se mantiene) |

## Previsión de tareas
9 tareas de 20-30 min (detalle en `tasks.md`): dependencias y SQLite en el CI; Podfile de iOS; reloj y ticker; reglas de tiempo y recuperación; esquema de Drift; apertura segura; sesión (dominio); sesión (datos); ajustes. Con [DEV]: `pub add`, `build_runner` y `drift_dev schema dump`.
