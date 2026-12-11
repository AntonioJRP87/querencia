# Plan 009 — Tiempo y calendario: estaciones, hemisferio, luz del día y clima
Estado: aprobado (11 dic 2026), junto con D-9 (solo en dev), las probabilidades de clima (copiadas al GDD §5), la lista de países del sur (Brasil y Perú enteros como sur) y la división en 009a (dominio, datos y base de datos) y 009b (juego, menú de depuración y medición).
Spec: specs/Estaciones/spec.md (aprobada el 11 dic 2026). Jira: QUER-40, 41, 42; cierre de QUER-39 y 44.
Skills: sdd, feature-flame y tests-flame (lib/game). feature-flutter y tests-flutter todavía no existen: para los Bloc y los widgets se sigue el patrón de las specs 004 y 008.

## 1. Resumen de la solución
- **Feature nueva `world_time`** (lib/features/world_time), con dominio puro, datos y presentación:
  - El **dominio** calcula, sin Flutter ni Flame, la estación, el hemisferio, la fase y el color de la luz, el clima de cada día (con un generador de azar propio) y las «condiciones del mundo» en un instante. Todo son funciones de la hora vista, de las reglas y de los días de clima ya cargados.
  - La capa de **datos** lee `assets/data/world_time.json` (aplicando los valores por defecto de RF-43), la región del dispositivo y Drift (partida, preferencia de hemisferio y días resueltos).
  - La **presentación** tiene un Bloc de desarrollo para la sección «Tiempo del mundo» del menú de depuración.
- **Juego (lib/game/world_time):** un controlador que no se dibuja lee el `GameClock` en cada fotograma, pide al dominio las condiciones y se las pasa a cuatro componentes de pantalla (velo de niebla, lluvia y tormenta, nieve, capa de luz), que se colocan bajo la interfaz. `MapSceneGame` los añade, así que los dos mapas de prueba los tienen.
- **Drift v1 → v2:** tres tablas nuevas, aprobadas de antemano: `GameSave` (partida), `WorldPreferences` (hemisferio) y `WeatherDays` (días resueltos).
- **Arranque:** `OpenSession` llama a `EnsureGameSave` en cada apertura, y esta crea la partida solo si no existe (RF-19).
- **Sin dependencias nuevas.** No se toca nada de core/ fuera de lo aprobado: core/database (tablas y migración) y core/di. core/time no cambia: `GameClock.now()` ya da la hora vista local, que puede retroceder.

## 2. Archivos por capa

### Dominio — lib/features/world_time/domain
| Archivo | Responsabilidad | RF |
| --- | --- | --- |
| entities/season.dart | `enum Season {spring, summer, autumn, winter}` | RF-1 |
| entities/hemisphere.dart | `enum Hemisphere {north, south}` y `enum HemispherePreference {automatic, north, south}` | RF-4–6 |
| entities/weather.dart | `enum Weather {sunny, cloudy, rain, storm, snow, fog}` con `bool get isRain` (lluvia o tormenta) | RF-20, 26 |
| entities/light_phase.dart | `enum LightPhase {night, dawn, day, dusk}` | RF-10 |
| entities/local_date.dart | `LocalDate(year, month, day)` (Equatable): `dayNumber` (días desde 1970-01-01, a partir de `DateTime.utc`), `previous`, `next`, `compareTo`, `LocalDate.of(DateTime)` con los campos locales | RF-1, 23 |
| entities/weather_day.dart | `WeatherDay(date, season, morning, afternoon?, changeMinute?)` (Equatable): `hasChange`, `hadRain`, `weatherAtMinute(m)` | RF-20–26 |
| entities/game_save.dart | `GameSave(seed, createdAt)` (Equatable) | RF-19, 27, 41 |
| entities/world_time_rules_read.dart | `WorldTimeRulesRead(rules, issues)`: lo que da el repositorio al leer las reglas (en el dominio porque el repositorio lo devuelve) | RF-43 |
| entities/world_time_rules.dart | `WorldTimeRules` (freezed) con `SeasonRules` (inicios en el norte y países del sur), `LightRules` (por estación: amanecer, atardecer, puntos de referencia; transición; fundidos de estación y de vuelta), `WeatherRules` (probabilidades y probabilidad de cambio por estación, ventana de cambio, fundido, factores) y `EffectRules` (lluvia, tormenta con destellos, nieve, niebla) | RF-2, 11, 15, 21, 35 |
| entities/light_sample.dart | `LightSample(r, g, b, intensity)`: `lerp`, `scaled(factor)`, `boosted(ratio)` limitado a 1 | RF-13–15, 31 |
| entities/weather_blend.dart | `WeatherBlend(from, to, progress)`: el clima de antes, el nuevo y el avance del fundido (de 0 a 1) | RF-16, 28 |
| entities/world_conditions.dart | `WorldConditions(date, season, hemisphere, phase, light, weather, weatherDate)`: lo que se ve en un instante | RF-10–18 |
| entities/world_overrides.dart | `WorldOverrides(weather?, season?)` para el forzado de dev | RF-47 |
| entities/world_time_failures.dart | `OutOfRangeFailure(date, reason)` (futuro, anterior a la partida, más de 60 días) | RF-27 |
| entities/world_time_defaults.dart | Valores por defecto fijos en código (excepción aprobada): luz neutra sin transiciones, fechas del norte, «siempre soleado», sin países del sur | RF-43 |
| services/season_calendar.dart | `seasonOf(LocalDate, Hemisphere)`, `bounds(LocalDate, Hemisphere)` (primer y último día) | RF-1, 3, 45 |
| services/hemisphere_resolver.dart | `resolve(preference, regionCode?, southCountries)` | RF-5, 6 |
| services/day_light.dart | `phaseAt(minuteOfDay, season)` y `sampleAt(minuteOfDay, season)` por tramos lineales | RF-10, 13 |
| services/weather_random.dart | Generador propio de 32 bits (mezcla tipo splitmix y salida tipo mulberry) | RF-23, RNF-3 |
| services/weather_calculator.dart | `compute(seed, LocalDate, Season)` → `WeatherDay` | RF-20–23 |
| services/weather_timeline.dart | `weatherDateOf(DateTime)` (regla de las 06:00) y `blendAt(DateTime, today, previous)` | RF-16, 28, 29 |
| services/world_conditions_model.dart | `at(now, hemisphere, days, overrides)` → `WorldConditions`: une calendario, luz, fundido de estación, clima y factor | RF-3, 8, 13–18, 22, 47 |
| services/flash_scheduler.dart | Destellos con un `Random` inyectado: `nextIntervalSeconds()` en [8, 25], duración de 150 ms, aumento de 0,4 y tope de 3 por segundo | RF-31, RNF-2 |
| services/effect_mix.dart | Densidad, opacidad y velocidad de cada efecto según `WeatherBlend` (el saliente × (1 − p) y el entrante × p) | RF-16, 30–35 |
| repositories/world_time_repository.dart | Interfaz: reglas, partida, preferencia y días resueltos (guardar sin pisar un día ya resuelto y podar antes de una fecha) | RF-4, 19, 24, 25 |
| repositories/device_sources.dart | Interfaces `RegionSource` (`regionCode()`) y `SeedSource` (`nextSeed()`), que implementan `DeviceRegionSource` y `SecureSeedSource`: así `GetHemisphere` y `EnsureGameSave` no importan `data` | RF-6, 19 |
| usecases/load_world_time_rules.dart | Reglas ya completadas con los valores por defecto; registra las incidencias | RF-2, 11, 43 |
| usecases/ensure_game_save.dart | Lee la partida o la crea (semilla nueva y `createdAt = clock.now()`); idempotente | RF-19 |
| usecases/get_hemisphere.dart | Preferencia, región y lista → `HemisphereInfo(preference, effective, regionCode)`. Si falla: norte y log | RF-4–7, 9 |
| usecases/save_hemisphere_preference.dart | Guarda Automático, Norte o Sur | RF-4, 46 |
| usecases/get_weather_day.dart | Uso estricto (para el huerto y otras features): comprueba el rango, lee el día resuelto o lo calcula y lo guarda; poda los de más de 60 días. Devuelve `ResolvedWeatherDay(day, wasStored)` | RF-23–27 |
| usecases/get_displayed_weather_days.dart | Para lo que se ve: con la hora vista, los días de clima de hoy y de ayer. Si la fecha es anterior a la creación, usa el día de creación y lo registra (RF-41). Resuelve y guarda los dos | RF-24, 28, 40, 41 |
| usecases/load_world_time_setup.dart | `WorldTimeSetup(rules, hemisphere, gameSave, today, previous)` para crear un juego, sin fallar nunca: lo que falla se sustituye por su valor por defecto | RF-8, 39 |

Todos los casos de uso devuelven `Future<Either<Failure, T>>`, nunca lanzan y reciben el `GameClock` en el constructor cuando necesitan la hora.

### Datos — lib/features/world_time/data
| Archivo | Responsabilidad | RF |
| --- | --- | --- |
| datasources/world_time_rules_source.dart | Lee `world_time.json` con `RulesFileReader` y valida cada sección por separado. Devuelve `WorldTimeRulesRead(rules, issues)`, con las secciones inválidas sustituidas por `WorldTimeDefaults` | RF-2, 11, 35, 43 |
| datasources/device_region_source.dart | `regionCode()` a partir de `PlatformDispatcher.instance.locale.countryCode` (inyectable): país en mayúsculas o null | RF-6, RNF-6 |
| datasources/secure_seed_source.dart | `nextSeed()` con `Random.secure().nextInt(1 << 32)`. Solo se usa al crear la partida | RF-19 |
| repositories/world_time_repository_impl.dart | Drift (`GameSave`, `WorldPreferences`, `WeatherDays`) con `guard` → `StorageFailure`; fechas en ms UTC como en la 001b; `id = 1` explícito en las tablas de una fila | RF-4, 9, 19, 24, 25 |

### Base de datos — lib/core/database (aprobado)
| Archivo | Cambio | RF |
| --- | --- | --- |
| tables.dart | `GameSave` (id = 1, `seed` INTEGER, `createdAt` INTEGER en ms UTC); `WorldPreferences` (id = 1, `hemisphere` TEXT nullable: null es Automático); `WeatherDays` (`dayNumber` INTEGER PK, `season`, `morning`, `afternoon?`, `changeMinute?` como TEXT o INTEGER) | RF-4, 19, 24 |
| app_database.dart | `schemaVersion` 2 y `onUpgrade` con `stepByStep` de 1 a 2 (crea las tres tablas). Sigue lanzando `SchemaMigrationException` si el archivo es más nuevo que la app | — |
| drift_schemas/drift_schema_v2.json y el archivo de pasos generado | Con `make-migrations` [DEV] | — |
| build.yaml (nuevo, en la raíz) | Opción `databases` de drift_dev para `make-migrations`. Es configuración, no código | — |

### Sesión (features/session, fuera de core)
| Archivo | Cambio | RF |
| --- | --- | --- |
| domain/usecases/open_session.dart | Recibe un `UseCase<GameSave, NoParams>? ensureGameSave` opcional y lo llama antes de guardar la última vez jugada. Si falla, lo registra y la apertura sigue | RF-19 |

### Juego — lib/game/world_time
| Archivo | Responsabilidad | RF |
| --- | --- | --- |
| world_time_controller.dart | `Component` que no se dibuja. Ver el pseudocódigo del apartado 4.6 | RF-12–18, 28, 29, 38, 40–42, 44, 47 |
| components/light_layer_component.dart | Rectángulo del tamaño del viewport con `BlendMode.multiply` y color `rgb × intensidad`. Aplica el destello | RF-12, 14, 15, 31, 37 |
| components/rain_effect_component.dart | Gotas en espacio de pantalla, un solo `drawRawPoints(PointMode.lines)` por fotograma; la tormenta usa los parámetros de tormenta. Conjunto fijo de gotas reciclado | RF-30, 31, 35, 36 |
| components/snow_effect_component.dart | Copos con vaivén, un solo `drawRawPoints` | RF-32, 35, 36 |
| components/fog_effect_component.dart | Velo de color y dos bandas con degradado que se desplazan | RF-33, 35, 36 |
| world_time_layers.dart | `addWorldTimeLayers(viewport, controller)`: prioridades de pantalla negativas, debajo de la interfaz (niebla −40, precipitación −30, luz −20). El joystick y el botón de acción siguen con prioridad ≥ 0 | RF-12, 36 |

Las capas van en el viewport y no en el mundo: así cubren la vista entera, también fuera del mapa y sobre el borde en zigzag, y acompañan a la cámara sin quedarse atrás (RF-36). La luz va por encima de la lluvia y de la niebla, así que de noche las tiñe sin reglas especiales (RF-37).

### Mapas que ya existen (lib/game/map, lib/game/controls)
| Archivo | Cambio | RF |
| --- | --- | --- |
| map/map_scene_game.dart | Parámetros opcionales `worldTime: WorldTimeSetup?`, `clock: GameClock?` y `effectsRandom: Random?`. Si hay setup, en `onSceneLoaded` añade el controlador y las capas. `lifecycleStateChange` → `controller.pause()` o `resume()`. Métodos `setOverrides(WorldOverrides)`, `setHemisphere(Hemisphere)` y `setMeasureLight(MeasureLight)` | RF-12, 38, 46, 47 |
| map/map_game.dart y controls/controls_game.dart | Pasan los parámetros nuevos a `super`. ControlsGame ya sobrescribe `lifecycleStateChange`, así que llama a `super` igual que ahora | — |

### Presentación — lib/features/world_time/presentation y pantallas de prueba
| Archivo | Responsabilidad | RF |
| --- | --- | --- |
| world_time/presentation/bloc/world_time_debug_{bloc,event,state}.dart | Bloc de la sección de depuración y del forzado (ver apartado 5) | RF-45–47 |
| world_time/presentation/widgets/world_time_debug_section.dart | Lectura y botones: hemisferio, forzar clima y forzar estación | RF-45–47, 49 |
| world_time/presentation/world_time_texts.dart | Nombre de cada estación, clima, fase y hemisferio con `AppLocalizations` (un `switch` exhaustivo por enum) | RF-49 |
| debug_tools/presentation/pages/debug_menu_page.dart | Añade `WorldTimeDebugSection` | RF-45 |
| controls/presentation/bloc/controls_test_bloc.dart y map/presentation/bloc/map_test_bloc.dart | Cargan `LoadWorldTimeSetup` junto a lo que ya cargan. El estado listo lleva `worldTime`. Si falla, se usa el setup por defecto y no hay pantalla de error | RF-12, 43 |
| controls/presentation/widgets/controls_game_view.dart y map/presentation/pages/map_test_page.dart | Pasan `worldTime` y `GameClock` al juego. Un `BlocListener<WorldTimeDebugBloc>` (que solo existe en dev) llama a `setOverrides` y `setHemisphere`. Un botón «Depuración» abre `/debug` encima del mapa, que sigue montado debajo | RF-8, 46, 47 |
| controls/presentation/bloc/measurement_bloc.dart y widgets/measurement_panel.dart | Selector «Sin capa» o «Tormenta noche» para la base y el peor caso de RNF-1 (decisión D-9) | RNF-1 |

### Navegación y DI — lib/core/di (aprobado)
| Archivo | Cambio |
| --- | --- |
| register_world_time.dart (nuevo) | Fuentes, repositorio y casos de uso como `registerLazySingleton`, en los dos sabores: `EnsureGameSave` corre en prod |
| injection_container.dart | Llama a `registerWorldTime` antes de `registerSession` |
| register_session.dart | Pasa `ensureGameSave` a `OpenSession` |
| register_debug_tools.dart | En `aboveRouter`, un `MultiBlocProvider` con el `DebugMenuBloc` de siempre y el nuevo `WorldTimeDebugBloc` |

No hay rutas nuevas: el menú de depuración ya tiene `/debug`.

## 3. Entidades y casos de uso (resumen de contratos)
- `LoadWorldTimeRules(repository, logger)`: `call(NoParams)` → `Right(rules)` aunque falten secciones. Cada incidencia se registra con `logger.error` y nombra el archivo y el campo.
- `EnsureGameSave(repository, clock, seeds)`: `call(NoParams)` → `GameSave`. La crea si no existe.
- `GetHemisphere(repository, regionSource, rules, logger)` → `HemisphereInfo(preference?, effective, regionCode)` y `SaveHemispherePreference(repository)`.
- `GetWeatherDay(repository, clock, rules, timeRules, getHemisphere)`: `call(LocalDate)` → `ResolvedWeatherDay` o `OutOfRangeFailure` / `MissingGameSaveFailure` / `StorageFailure`. Los 60 días salen de `TimeRules.maxCatchUpDays` (spec 001b) y la estación del hemisferio de ese momento.
- `GetDisplayedWeatherDays(getWeatherDay, repository, rules, clock, logger)`: `call(NoParams)` → `DisplayedWeatherDays(today, previous?)`. La hora sale del mismo `GameClock` que usa `GetWeatherDay`, para que los dos estén de acuerdo en qué día es hoy.
- `LoadWorldTimeSetup(rules, getHemisphere, repository, getDisplayedWeatherDays, clock, logger)`: `call(NoParams)` → `WorldTimeSetup`. Si algo falla, usa el valor por defecto y lo registra, nunca `Left`. Así el mapa no muestra una pantalla de error por la luz.

La hora entra siempre por un `GameClock` inyectado o como parámetro `DateTime now`. Nada llama a `DateTime.now()`.

## 4. Lógica no trivial (pseudocódigo)

### 4.1 Generador de azar propio (RF-23, RNF-3)
```
M = 0xFFFFFFFF
mix(x):                         # mezcla de 32 bits (splitmix32)
  x = (x + 0x9E3779B9) & M
  x = ((x ^ (x >>> 16)) * 0x85EBCA6B) & M
  x = ((x ^ (x >>> 13)) * 0xC2B2AE35) & M
  return x ^ (x >>> 16)
WeatherRandom(seed, dayNumber): state = mix(seed ^ mix(dayNumber & M))
nextDouble():                   # mulberry32, en [0, 1)
  state = (state + 0x6D2B79F5) & M
  t = state; t = ((t ^ (t >>> 15)) * (t | 1)) & M
  t = (t ^ (t + (((t ^ (t >>> 7)) * (t | 61)) & M))) & M
  return ((t ^ (t >>> 14)) & M) / 2^32
```
Las multiplicaciones caben en int de 64 bits (Dart nativo, solo Android e iOS); el `& M` se queda con los 32 bits bajos. El test de vector fijo (RNF-3) congela el resultado.

### 4.2 Clima de un día (RF-20–23)
```
compute(seed, date, season):
  rnd = WeatherRandom(seed, date.dayNumber)
  u1, u2, u3, u4 = rnd.next ×4          # siempre 4 sorteos, en este orden
  probs = rules.probabilities[season]   # orden fijo del enum Weather
  morning = pickWeighted(probs, u1)
  if u2 < rules.changeProbability[season]:
    rest = probs sin morning, solo los > 0
    if rest no vacío:
      afternoon = pickWeighted(normalize(rest), u3)
      changeMinute = 600 + floor(u4 * 600)      # [10:00, 20:00)
  return WeatherDay(date, season, morning, afternoon?, changeMinute?)
pickWeighted(p, u): acumula en el orden del enum; devuelve el primero con u < acumulado (el último > 0 si hay redondeo)
```
La nieve solo puede salir en invierno porque la validación exige probabilidad 0 en las demás estaciones (RF-22, RF-43).

### 4.3 Día de clima y fundidos (RF-16, 28, 29, casos límite de cambio de hora)
```
weatherDateOf(t):                   # hora de reloj local
  d = LocalDate.of(t)
  return t.hour < 6 ? d.previous : d
elapsedMinutes(t, wd):              # minutos desde las 00:00 de wd
  m = t.hour*60 + t.minute + t.second/60
  return LocalDate.of(t) == wd ? m : m + 1440
blendAt(t, today, previous):        # today.date == weatherDateOf(t)
  e = elapsedMinutes(t, today.date)
  current = today.weatherAtMinute(e)          # afternoon si e >= changeMinute
  if today.hasChange and changeMinute <= e < changeMinute + fade:
    return Blend(today.morning, today.afternoon, (e - changeMinute)/fade)
  if 360 <= e < 360 + fade:                   # 06:00–06:10
    return Blend(previous.finalWeather, today.morning, (e - 360)/fade)
  return Blend(current, current, 1)
```
Se trabaja con la hora de reloj local, así que un día de 23 o 25 h sale solo: si las 06:00 no existen, la primera hora ≥ 6 llega a las 07:00; si se repiten, la primera vez ya cambió el día de clima. Con RF-29 (cambio de zona horaria), el controlador vuelve a pedir los días si `weatherDateOf` cambia, y los días resueltos se leen tal cual.

### 4.4 Luz (RF-10, 13–18)
```
sampleAt(m, season):                # m en minutos con fracción
  L = rules.light[season]; h = transition/2
  if m < L.sunrise - h or m >= L.sunset + h: return L.night
  if m < L.sunrise:     return lerp(L.night, L.dawn, (m - (L.sunrise - h))/h)
  if m < L.sunrise + h: return lerp(L.dawn,  L.day,  (m - L.sunrise)/h)
  if m < L.sunset - h:  return L.day
  if m < L.sunset:      return lerp(L.day,   L.dusk, (m - (L.sunset - h))/h)
  return                       lerp(L.dusk,  L.night,(m - L.sunset)/h)
lerp: por separado r, g, b e intensidad
conditions.at(now, hemisphere, days, overrides):
  date = LocalDate.of(now); m = minutos de now
  season = overrides.season ?? calendar.seasonOf(date, hemisphere)
  light = sampleAt(m, season)
  prevSeason = calendar.seasonOf(date.previous, hemisphere)
  if overrides.season == null and prevSeason != season and m < seasonFade:
    light = lerp(sampleAt(m, prevSeason), light, m/seasonFade)        # RF-17
  blend = overrides.weather != null ? Blend(w, w, 1) : timeline.blendAt(now, days)
  factor = lerp(factors[blend.from], factors[blend.to], blend.progress) # RF-15, 16
  return WorldConditions(season, phaseAt(m, season), light.scaled(factor), blend, ...)
```
Cada transición se calcula por separado y se multiplican (RF-18). Validación (RF-43): `sunrise - h ≥ 0`, `sunrise + h ≤ sunset - h` y `sunset + h ≤ 1440`.

Comprobación de la continuidad de RF-14 con los valores propuestos: el cambio más brusco es el fundido de clima de soleado a tormenta en 600 s (0,35 / 600 por segundo ≈ 0,15/255). El de luz es de 0,46 / 1800 por segundo ≈ 0,07/255. Los dos están por debajo de 1/255.

### 4.5 Hemisferio (RF-5–9)
```
resolve(pref, region, south):
  pref == north → north; pref == south → south
  region != null and south.contains(region.toUpperCase()) → south
  else → north
GetHemisphere: leer preferencia (fallo o valor desconocido → log y norte, RF-9) → leer región → resolve
```

### 4.6 Controlador del juego (RF-12, 28, 38, 41, 44, 47)
```
update(dt):
  if paused: return
  now = clock.now()
  wd = weatherDateOf(now)
  if wd != loadedFor and not busy:           # 06:00, salto de días, retroceso, zona horaria
    busy = true; unawaited(getDisplayedDays(now).then(apply))   # patrón _busy/_working de la skill
  target = model.at(now, hemisphere, days, overrides)            # con los días que haya
  if returnFade > 0:                          # RF-38: 1 s real, solo tras volver
    shown = lerp(shownAtResume, target, 1 - returnFade/1s); returnFade -= dt
  else:
    shown = target                            # mientras se juega: sin suavizar; los saltos de dev se ven de golpe (RF-44)
  flash: si el clima mostrado es tormenta, flashScheduler con dt; mientras dura, light.boosted(0.4)
  capas.apply(shown)
pause(): paused = true; capas.stop()
resume(): paused = false; shownAtResume = shown; returnFade = 1 s
setOverrides / setHemisphere: se aplican al momento (acción de dev, sin fundido)
```
Mientras llegan los días nuevos se sigue con los anteriores, que como mucho tardan unos milisegundos. Las «condiciones del mundo» son una función de la hora, así que el controlador solo guarda lo que necesita para el fundido de vuelta.

## 5. Interfaz: Bloc, estados y eventos

### WorldTimeDebugBloc (solo dev, encima del router)
Eventos (sealed, Equatable; decisión del usuario del 11 dic 2026, sin build_runner):
- `WorldTimeDebugOpened`: carga el hemisferio, la región, la zona horaria y el día de hoy.
- `WorldTimeDebugRefreshed`: la sección lo envía cada segundo con `Stream.periodic` mientras está visible, para la fase de luz.
- `HemispherePreferenceSelected(pref)`.
- `WeatherForced(Weather?)` y `SeasonForced(Season?)`: null quita el forzado.

Estados:
- `WorldTimeDebugLoading`.
- `WorldTimeDebugReady(info, todayDay, isResolved, conditions, overrides, failed)`. Con `info` = preferencia, hemisferio efectivo, región y zona horaria (`clock.now().timeZoneName`); `todayDay` = mañana, tarde y hora del cambio; `conditions` = estación, primer y último día, amanecer, atardecer y fase.

Qué muestra cada estado:
- **Loading:** un indicador.
- **Ready:** las líneas de RF-45, con las horas formateadas por `AppFormatters.time` (24 h en español) y la región y la zona tal cual («—» si no hay región). Debajo, tres grupos de `DebugChoiceButton`: hemisferio (Automático, Norte, Sur), forzar clima (los 6 y «Sin forzar») y forzar estación (las 4 y «Sin forzar»).
- **`failed`:** el aviso `debugActionFailed`, que ya existe.

El forzado vive solo en el estado del Bloc: no se guarda (RF-47). Los mapas lo reciben con un `BlocListener`.

### ControlsTestBloc y MapTestBloc
Su estado listo gana `worldTime: WorldTimeSetup`. No hay estados nuevos.

### MeasurementBloc
Gana `MeasureLight {off, stormNight}`, que se envía al juego con `setMeasureLight`. `off` quita la capa y los efectos (la base); `stormNight` fuerza tormenta y la luz de la noche de la estación actual (el peor caso).

## 6. Fuera del código Dart

### assets/data/world_time.json (nuevo) y schemas/world_time.schema.json
```
{
  "seasons": { "northStarts": { "spring": "03-20", "summer": "06-21", "autumn": "09-23", "winter": "12-21" },
               "southCountries": ["AR","AU","BO","BR","BW","CL","FJ","LS","MG","MU","MW","MZ","NA","NZ","PE","PY","SZ","TO","UY","ZA","ZM","ZW","AO","WS","PG","RE"] },
  "light": { "transitionMinutes": 60, "seasonFadeMinutes": 10, "returnFadeSeconds": 1,
             "spring": { "sunrise": "07:30", "sunset": "20:30",
                         "night": {"color": "#E3EFFF", "intensity": 0.54}, "dawn": {...}, "day": {...}, "dusk": {...} },
             "summer": {...}, "autumn": {...}, "winter": {...} },
  "weather": { "fadeMinutes": 10, "changeWindow": {"from": "10:00", "to": "20:00"},
               "factors": {"sunny":1.0,"cloudy":0.85,"fog":0.85,"snow":0.9,"rain":0.75,"storm":0.65},
               "spring": {"changeProbability":0.3, "probabilities": {"sunny":..,"cloudy":..,"rain":..,"storm":..,"snow":0,"fog":..}},
               "summer": {...}, "autumn": {...}, "winter": {...} },
  "effects": { "rain":  {"drops":120,"speedDp":900,"angleDegrees":12,"opacity":0.45,"color":"#BFD0DC"},
               "storm": {"drops":260,"speedDp":1300,"angleDegrees":20,"opacity":0.55,"color":"#BFD0DC",
                         "flash": {"minSeconds":8,"maxSeconds":25,"durationMs":150,"boost":0.4}},
               "snow":  {"flakes":90,"speedDp":60,"swayDp":20,"opacity":0.85,"color":"#F4F6F8"},
               "fog":   {"color":"#DCE3E8","opacity":0.35,"bandOpacity":0.10,"bandSpeedDp":6} }
}
```
- Los colores de la luz son los de la tabla de la spec, pendientes de tu revisión.
- **Probabilidades iniciales que propongo** (el GDD no las da; suman 1). Aquí se aprueban junto con el plan:

  | Estación | Soleado | Nublado | Lluvia | Tormenta | Nieve | Niebla |
  | --- | --- | --- | --- | --- | --- | --- |
  | Primavera | 0,40 | 0,25 | 0,20 | 0,05 | 0 | 0,10 |
  | Verano | 0,60 | 0,15 | 0,08 | 0,12 | 0 | 0,05 |
  | Otoño | 0,30 | 0,25 | 0,25 | 0,05 | 0 | 0,15 |
  | Invierno | 0,25 | 0,25 | 0,15 | 0 | 0,20 | 0,15 |

  La probabilidad de cambio es 0,3 en todas.
- **No entra en `DesignCollection`.** Ese enum bloquea el arranque si el archivo no cumple su esquema, y RF-43 pide un valor por defecto, no una pantalla de error. Hace lo mismo que `animal_art.json` y `world_scenes.json`: tiene esquema y un test lo valida con el archivo real (D-6).

### ARB (app_es.arb / app_en.arb)
- Estaciones: `seasonSpring`, `seasonSummer`, `seasonAutumn`, `seasonWinter` (Primavera / Spring…).
- Climas: `weatherSunny`, `weatherCloudy`, `weatherRain`, `weatherStorm`, `weatherSnow`, `weatherFog` (Soleado, Nublado, Lluvia, Tormenta, Nieve, Niebla).
- Fases: `lightNight`, `lightDawn`, `lightDay`, `lightDusk`.
- Hemisferio: `hemisphereAutomatic`, `hemisphereNorth`, `hemisphereSouth` (Automático, Norte, Sur).
- Menú de depuración:
  - `debugWorldTimeTitle`: «Tiempo del mundo».
  - `debugHemisphereLine(preference, effective)`.
  - `debugRegionLine(region, zone)`.
  - `debugSeasonLine(season, first, last)`.
  - `debugSunLine(sunrise, sunset)`: «Amanece {sunrise} · Anochece {sunset}».
  - `debugLightPhaseLine(phase)`.
  - `debugWeatherLine(weather)`.
  - `debugWeatherChangeLine(time, weather)`.
  - `debugWeatherNoChange`.
  - `debugDayResolved` y `debugDayNotResolved`.
  - `debugForceWeather` y `debugForceSeason`.
  - `debugForceNone`: «Sin forzar».
  - `debugNoRegion`: «—».
- Mapas: `mapOpenDebug`: «Depuración».
- Medición: `measureLightOff`: «Sin capa»; `measureLightStormNight`: «Tormenta noche» (14 caracteres).

Ningún botón pasa de 14 caracteres. gen-l10n ordena los parámetros por nombre: hay que comprobar la firma generada de cada línea con varios parámetros. [DEV] `flutter gen-l10n`.

### Drift
- Esquema v2 con las tres tablas del apartado 2.
- [DEV] `dart run drift_dev make-migrations` (con build.yaml) genera `drift_schemas/drift_schema_v2.json`, el archivo de pasos y los tests de migración.
- [DEV] `dart run build_runner build --delete-conflicting-outputs`.

## 7. Decisiones técnicas
| # | Decisión | Alternativa descartada | Por qué |
| --- | --- | --- | --- |
| D-1 | Feature nueva `world_time` con dominio puro | Meterlo en `session` o en core/time | session es el arranque y la ausencia; core/time solo da la hora. Tocar core exige preguntar y el dominio del mundo no es infraestructura |
| D-2 | Condiciones del mundo como función pura de (hora, reglas, días) | Un estado que avanza fotograma a fotograma | Sin deriva, testeable con el reloj falso y con los saltos de dev y los retrocesos resueltos solos |
| D-3 | Generador propio splitmix32/mulberry32 | `dart:math Random(seed)` | La spec pide un generador propio. El de Dart no garantiza la misma secuencia entre versiones del SDK |
| D-4 | 4 sorteos fijos por día | Sortear solo lo necesario | Cambiar la probabilidad de cambio no altera el clima de la mañana de días sin resolver, y la secuencia es estable |
| D-5 | Capas en el viewport (pantalla) con `BlendMode.multiply` | Teñir cada sprite con `ColorFilter`, o una capa en el mundo | Un solo rectángulo por fotograma es lo más barato. Cubre fuera del mapa y el zigzag (RF-36) y la interfaz queda encima |
| D-6 | `world_time.json` fuera de `DesignCollection`, con esquema y test del archivo real | Añadirlo a `DesignCollection` | La validación del arranque bloquea el juego; RF-43 pide valores por defecto sin pantalla de error |
| D-7 | `EnsureGameSave` desde `OpenSession`, idempotente en cada apertura | Un paso nuevo en StartupBloc (core/app), o crear la partida la primera vez que se pide el clima | core/app no está aprobado. Crearla al pedir el clima retrasaría la fecha de creación. Además, los dispositivos de dev que ya tienen base de datos reciben su partida en la siguiente apertura |
| D-8 | Región con `PlatformDispatcher.locale.countryCode` en datos | Zona horaria o un plugin de localización | Así lo decidió el dueño del producto y no añade dependencias (RNF-6) |
| D-9 | `MeasureLight {off, stormNight}` solo en el panel de medición (solo en dev; aprobada el 11 dic 2026) | Forzar la hora desde el menú de depuración | RF-47 solo permite forzar clima y estación; la medición de RNF-1 necesita una base sin capa y una noche a cualquier hora |
| D-10 | El controlador no suaviza mientras se juega; solo hay fundido al volver | Suavizar siempre | Los saltos de dev se ven de golpe (RF-44) y la continuidad la da el propio modelo (RF-14) |
| D-11 | Cambiar el hemisferio o el forzado desde dev se aplica de golpe | Fundirlo | Son acciones de dev como los saltos de días (RF-44). RF-8 dice «al momento» |
| D-12 | Destello = intensidad × 1,4 con tope de 1 | Una capa aditiva blanca | Con `multiply` no se puede aclarar por encima de 1. El factor de tormenta de 0,65 × 1,4 = 0,91, así que el tope no se nota de día |
| D-13 | Días de clima con clave `dayNumber` (INTEGER) | Texto «aaaa-mm-dd» | Es más barato y el rango de 60 días y la poda son una comparación de enteros |

## 8. Estrategia de tests (mocktail, bloc_test, tests-flame)
- **Dominio puro**, con tablas de casos y sin mocks:
  - `SeasonCalendar`: las 8 fronteras a las 23:59 y a las 00:00 en los dos hemisferios, el 29 de febrero y los primeros y últimos días (QUER-171).
  - `HemisphereResolver`: con y sin región, en minúsculas y con región ecuatorial.
  - `DayLight`: horas exactas de cada tramo, mitades de transición y fase en cada frontera.
  - `WeatherTimeline`: antes y después de las 06:00, fundidos de 06:00 y del cambio, día de 23 y 25 h con `DateTime` locales simulados por campos, y zona cambiada.
  - `WorldConditionsModel`: fundido de estación a las 00:00, forzados y multiplicación de transiciones.
  - `FlashScheduler`: con un `Random` con semilla; intervalos en [8, 25] y nunca más de 3 por segundo (RNF-2).
  - `EffectMix`: valores de los datos con tolerancia del 1 % (RF-35).
- **Continuidad de RF-14:** reloj falso, una muestra cada segundo durante 48 h por estación y por cada pareja de climas. Comprueba que ningún componente de `light` cambia más de 1/255.
- **RNF-4:** 10.000 días por estación con semillas fijas. Comprueba ±2 puntos en el clima de la mañana, en el de la tarde, en los días con cambio y en las horas del cambio por franjas de 1 h.
- **RNF-3:** el fichero `test/fixtures/world_time/weather_vector.json` (365 días, semilla 12345, hemisferio norte, datos reales) debe salir igual que el cálculo. Si cambian los datos o el generador, el test falla a propósito.
- **Datos:**
  - `WorldTimeRulesSource` con un `AssetBundle` falso: archivo válido, ilegible, sin cada sección, probabilidades que no suman 1, nieve en verano, transiciones que cruzan la medianoche o se solapan, color inválido. Cada caso comprueba la incidencia y el valor por defecto de esa sección.
  - Un test con el archivo real (el `rootBundle` del test) sin incidencias, más la validación contra el esquema (RF-43).
  - `DeviceRegionSource` con un locale falso.
- **Repositorio** (Drift en memoria, `NativeDatabase.memory()`): éxito, error con `drop table` y vacío, para la partida, la preferencia (incluido un valor corrupto) y los días (guardar, no recalcular y podar más de 60).
- **Migración v1 → v2:** con el verificador generado, una base v1 con datos de sesión se migra sin perderlos y con las tablas nuevas. Se actualiza `app_database_test` (versión 2 y volcado del esquema).
- **Casos de uso con mocktail:**
  - `EnsureGameSave`: existe, no existe y falla al guardar.
  - `GetHemisphere`: fallo → norte con log.
  - `GetWeatherDay`: resuelto, sin resolver (lo guarda), futuro, anterior a la creación y más de 60 días → `OutOfRangeFailure`; cambio de hemisferio con el día ya resuelto (no cambia).
  - `GetDisplayedWeatherDays`: retroceso a antes de la creación → día de creación y log.
  - `LoadWorldTimeSetup`: cada fallo da su valor por defecto.
  - `OpenSession`: llama a `ensureGameSave` y, si falla, la apertura sigue.
- **Bloc con bloc_test**, creados dentro de cada test:
  - `WorldTimeDebugBloc`: abrir, refrescar, cada selección, forzar y quitar el forzado, y fallo al guardar con `failed`.
  - `ControlsTestBloc` y `MapTestBloc`: con setup y con fallo (setup por defecto).
  - `MeasurementBloc`: con `MeasureLight`.
- **Juego (tests-flame):** `ControlsGame` y `MapGame` con setup, reloj falso y `Random` con semilla.
  - Las capas están en el viewport con prioridad menor que el joystick y el botón.
  - Pausa y vuelta con el fundido de 1 s.
  - Salto del reloj (dev) sin fundido.
  - `setOverrides` cambia el efecto.
  - La tormenta dibuja destellos.
  - Al cruzar las 06:00 se piden los días nuevos (con `settled()`).
  - Con el setup por defecto no hay efectos.
- **Widgets:** `WorldTimeDebugSection` en es y en (textos y formato de 24 h). En prod el menú no existe: lo cubre el test de flavor que ya hay.
- **Manual (emulador, horizontal, dev):** ×1440 en el mapa grande; las 4 estaciones y los 4 efectos forzados; hemisferio Sur; 12 × 12 a ojo; volver del segundo plano.
- **Medición en el móvil del dueño del producto:** RNF-1 con «Sin capa» y «Tormenta noche».

## 9. Cobertura de RF
| RF | Dónde |
| --- | --- |
| 1–3 | SeasonCalendar, WorldConditionsModel (fundido), controlador |
| 4–9 | HemispherePreference, HemisphereResolver, GetHemisphere, SaveHemispherePreference, repositorio, DeviceRegionSource |
| 10–14 | DayLight, LightSample, WorldConditionsModel, LightLayerComponent, test de continuidad |
| 15–18 | WorldConditionsModel (factor y fundidos), EffectMix |
| 19 | EnsureGameSave, SecureSeedSource, OpenSession, tabla GameSave |
| 20–23 | WeatherRandom, WeatherCalculator, validación de datos |
| 24–27 | GetWeatherDay, repositorio (WeatherDays y poda) |
| 28–29 | WeatherTimeline, controlador (recarga al cambiar el día de clima) |
| 30–37 | componentes de efecto y de luz, FlashScheduler, EffectMix, world_time_layers |
| 38 | controlador (pausa y fundido de vuelta), MapSceneGame.lifecycleStateChange |
| 39–42 | GameClock como única fuente, GetDisplayedWeatherDays, OpenSession sin cambios en la simulación |
| 43 | WorldTimeRulesSource, WorldTimeDefaults, LoadWorldTimeRules, test del archivo real |
| 44 | AdjustableGameClock (ya existe) + controlador sin suavizado |
| 45–48 | WorldTimeDebugBloc, WorldTimeDebugSection, register_debug_tools (solo dev) |
| 49 | ARB, WorldTimeTexts, AppFormatters.time |
| RNF-1 | MeasureLight + sonda de la 008 |
| RNF-2 | FlashScheduler |
| RNF-3 | WeatherRandom + vector fijo |
| RNF-4 | test de distribución |
| RNF-5 | reloj falso, `Random` inyectado |
| RNF-6 | DeviceRegionSource sin red |

## 10. División propuesta
Salen unas 20 tareas, así que propongo dividir la spec:
- **009a — dominio, datos y base de datos:** entidades, servicios, generador, reglas y JSON, Drift v2, repositorio, casos de uso, OpenSession, DI de core y tests de distribución, vector y continuidad.
- **009b — juego y capas:** controlador, capas y efectos, MapSceneGame, carga del setup en las pantallas de prueba, y que un error al cargar las reglas no bloquee el arranque.
- **009c — depuración, medición y cierre:** ARB, Bloc de dev y sección del menú, botón «Depuración» en los mapas, MeasureLight, revisión de arte (máximo 3 rondas), medición y cierre. (La 009b se dividió en 009b y 009c el 11 dic 2026: salían 12 tareas.)

## 11. Riesgos del plan
- **Primer cambio de esquema del proyecto:** `make-migrations` necesita build.yaml y deja archivos generados nuevos. Si drift_dev 2.34 no lo admite como se espera, se recurre a `schema dump` + `schema steps` + `schema generate` (mismo resultado, más comandos).
- **Lista de países del sur:** es una propuesta (países mayoritariamente al sur del ecuador). Brasil y Perú cuentan como sur entero y los países ecuatoriales como norte, como se acordó.
- **Rendimiento de los efectos en tu móvil:** 260 gotas en un solo `drawRawPoints` deberían costar menos de 1 ms. Si RNF-1 falla, se bajan las densidades en los datos, sin tocar el código.
