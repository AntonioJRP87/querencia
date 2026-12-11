# Tareas 009a — Tiempo y calendario: dominio, datos y base de datos
Hija de specs/Estaciones/ (spec y plan aprobados el 11 dic 2026). Los RF, RNF y decisiones (D-n) son los de la spec y el plan maestros, que no se copian aquí para que no se desincronicen. Plan: apartados 2 (Dominio, Datos, Base de datos, Sesión, DI), 3, 4.1–4.5, 6 (JSON y Drift) y 8 (tests de dominio y de datos).
Rama: feat/009a-tiempo-dominio (desde develop). Jira: QUER-40, 41 y 42 a En curso al empezar; subtareas QUER-166, 167, 168, 169, 170, 171, 172, 174 y 176. Sin tocar lib/game, la presentación ni los ARB: eso es de la 009b.
Aprobado de antemano: las tablas Drift GameSave, WorldPreferences y WeatherDays con su migración y test, los registros en core/di y la conexión con core/time. Para cualquier otro cambio en core/, preguntar antes. Sin dependencias nuevas.

- [x] **T1. Enums, `LocalDate`, `SeasonCalendar` y `HemisphereResolver`.** RF-1, RF-3, RF-5, RF-6, RNF-5
  - Hecho cuando:
    - existen `Season`, `Hemisphere`, `HemispherePreference`, `Weather` (con `isRain`), `LightPhase` y `LocalDate` (`dayNumber`, `previous`, `next`, `of(DateTime)`);
    - `SeasonCalendar.seasonOf` y `bounds` pasan los tests de las 8 fronteras a las 23:59 y a las 00:00 en los dos hemisferios, del 29 de febrero y de los primeros y últimos días (QUER-171);
    - `HemisphereResolver` pasa los tests de Norte o Sur fijos, de Automático con región del sur, del norte y ecuatorial, de región en minúsculas y sin región;
    - `flutter test` y `flutter analyze` limpios.

- [x] **T2. [DEV] Datos de diseño: `world_time.json`, su esquema y las entidades de reglas.** RF-2, RF-11, RF-15, RF-21, RF-35
  - Nota (T2 hecha): las entidades de reglas usan Equatable, como `AnimalRules` y `HenWanderRules` de la 008a, en vez de freezed. Por eso no hizo falta build_runner. Lo mismo vale para `WeatherDay` en la T5. Los efectos por defecto no dibujan nada: la spec no fijaba su valor por defecto, y un clima válido con efectos inválidos se ve sin partículas, pero con su luz. El esquema solo comprueba tipos y rangos (el validador no admite patrones); las horas, los colores, las sumas y la nieve fuera del invierno los valida la fuente (T3).
  - Hecho cuando:
    - `assets/data/world_time.json` tiene los valores aprobados (luz de la tabla de la spec, probabilidades del GDD §5, cambio 0,3, factores, efectos, países del sur);
    - `schemas/world_time.schema.json` lo describe y un test valida el archivo real contra el esquema;
    - `WorldTimeRules` y sus partes (`SeasonRules`, `LightRules`, `WeatherRules`, `EffectRules`) y `WorldTimeDefaults` existen, con un test de los valores por defecto: luz neutra sin transiciones, fechas del norte, siempre soleado, sin países del sur;
    - `docs/design-data.md` nombra el archivo;
    - el archivo NO entra en `DesignCollection` (D-6).
  - [DEV]: `dart run build_runner build --delete-conflicting-outputs` (freezed).

- [x] **T3. `WorldTimeRulesSource`: validación por secciones con valores por defecto.** RF-43, RF-22
  - Hecho cuando hay tests con un `AssetBundle` falso para:
    - archivo válido;
    - archivo ilegible o que no es JSON (todo por defecto);
    - falta cada sección o la lista de países del sur;
    - probabilidades que no suman 1 ±0,001 o todas a 0;
    - nieve fuera del invierno;
    - transiciones que cruzan la medianoche o se solapan;
    - color u hora inválidos y factores u opacidades fuera de rango.

    Cada caso devuelve la incidencia con archivo y campo, y solo esa sección pasa a su valor por defecto. Un test lee el archivo real y no da ninguna incidencia.
  - Nota (T3 hecha; corregida tras el reviewer): sin la lista de países del sur (o con un país inválido, o sin la sección `seasons`) pasan a sus valores por defecto las estaciones y también el clima, que queda soleado (RF-43). También se validan: días de inicio que existen todos los años (MM-DD; el 29 de febrero NO vale como inicio de estación) y distintos entre sí; países de dos mayúsculas; amanecer antes del atardecer; ventana de cambio con «from» antes de «to»; inclinación de −60° a 60°; y relámpagos con `minSeconds` ≥ 1/3 s (RNF-2, como mucho 3 por segundo) y `maxSeconds` ≥ `minSeconds`.

- [x] **T4. `LightSample` y `DayLight`.** RF-10, RF-13
  - Hecho cuando:
    - hay tests de `phaseAt` y `sampleAt` en cada tramo (noche, comienzo, mitad y final del amanecer y del atardecer, día) para las 4 estaciones con las horas nuevas (mitad = hora de la tabla, transición de 60 min);
    - la interpolación es por componentes RGB y la intensidad va aparte;
    - `scaled` y `boosted` (con tope 1) tienen sus tests.
  - Nota (T4 hecha): `LightSample` guarda r, g y b de 0 a 255 con decimales, sin redondear, para que una transición lenta cambie un poco en cada fotograma (RF-14); `LightSample.of(LightPoint)` y `LightSample.lerp` son constructores. Los tramos son semiabiertos: el amanecer va de `sunrise − h` (incluido) a `sunrise + h` (excluido), igual que el atardecer.

- [x] **T5. Clima: `WeatherRandom`, `WeatherDay` y `WeatherCalculator`.** RF-20, RF-21, RF-22, RF-23, RNF-3, RNF-4
  - Hecho cuando:
    - el generador sigue el pseudocódigo 4.1 y el cálculo el 4.2 (4 sorteos fijos por día);
    - hay tests de la mañana, del cambio con renormalización, de una estación con un solo clima (no cambia) y del minuto en [600, 1200);
    - el test de vector fijo (`test/fixtures/world_time/weather_vector.json`, 365 días, semilla 12345, norte, datos reales) pasa (QUER-174);
    - el test de distribución con 10.000 días por estación queda dentro de ±2 puntos en la mañana, la tarde, los días con cambio y las horas en franjas de 1 h (QUER-176);
    - `WeatherDay.hadRain` y `weatherAtMinute` tienen sus tests.
  - ~~[DEV]: build_runner (freezed de `WeatherDay`).~~ Ya no hace falta: el usuario eligió Equatable el 11 dic 2026.
  - Nota (T5 hecha): `WeatherDay` usa Equatable; su constructor exige `afternoon` y `changeMinute` juntos y tiene `finalWeather`, que el fundido de las 06:00 usará en la T6. `WeatherCalculator` expone `drawsOf` y `fromDraws` para probar los sorteos uno a uno. El minuto del cambio sale de `changeWindow` de los datos, no fijo en 600. El vector de referencia lo generó un script de Python aparte del juego (no versionado), que coincide con el cálculo de Dart en los 365 días (123 con cambio). El test de distribución usa la semilla 20271211 y los días 0-9999.

- [x] **T6. `WeatherTimeline`, `WorldConditionsModel`, `EffectMix` y `FlashScheduler`.** RF-14, RF-15, RF-16, RF-17, RF-18, RF-28, RF-29, RF-31, RF-35, RF-47, RNF-2
  - Hecho cuando hay tests de:
    - `weatherDateOf` y `blendAt` antes y después de las 06:00, el fundido de 06:00–06:10 y el del cambio, días de 23 y 25 h y zona horaria cambiada;
    - el modelo, con el fundido de estación a las 00:00, el factor de clima multiplicado de día y de noche, las transiciones simultáneas multiplicadas y los forzados (`WorldOverrides`);
    - **continuidad de RF-14** con reloj falso: una muestra por segundo durante 48 h por estación y por pareja de climas, sin que ningún componente cambie más de 1/255;
    - `EffectMix`, con los valores de los datos al ±1 % y el fundido saliente y entrante;
    - `FlashScheduler`, con un `Random` con semilla: intervalos en [8, 25] s, 150 ms, +40 % y nunca más de 3 por segundo.
  - Nota (T6 hecha):
    - `WorldConditions` lleva `blend` (`WeatherBlend`) y `weather` = el clima entrante.
    - `EffectMix` escala por la parte de cada clima solo la cantidad de gotas o copos y la opacidad (también la de la niebla). La velocidad, la inclinación, el vaivén y el color quedan como en los datos, para que la lluvia que se va no se frene en el aire. `flashes` es la parte de tormenta.
    - `FlashScheduler` mide el intervalo de inicio a inicio; un paso largo da como mucho un destello.
    - RF-29 «con su transición»: una zona nueva que cae dentro de los 10 minutos del cambio muestra el fundido en ese punto (el modelo es una función de la hora); si cae después, el clima de la tarde directamente.
    - Continuidad (RF-14): 48 h desde las 00:00 del día anterior a cada estación (incluye el fundido de estación), las 15 parejas de climas con cambios a las 06:00, a las 14:00 y en mitad del atardecer; se comprueban r·I, g·I, b·I e I. Con un fundido de clima de 1 minuto el test falla (1,06/255): comprobado a mano.

- [x] **T7. [DEV] Drift v2: tablas nuevas y migración.** RF-4, RF-19, RF-24
  - Hecho cuando:
    - `GameSave`, `WorldPreferences` y `WeatherDays` están en `tables.dart`;
    - `schemaVersion` es 2, con `stepByStep` de 1 a 2 (un archivo más nuevo que la app sigue dando `SchemaMigrationException`);
    - `build.yaml` tiene la opción `databases`;
    - `drift_schemas/drift_schema_v2.json` y los pasos están generados;
    - el test de migración v1 → v2 conserva los datos de sesión y crea las tablas;
    - `app_database_test` está actualizado (versión 2 y volcado).

    Riesgo del plan: si `make-migrations` no funciona con drift_dev 2.34, se usan `schema dump`, `schema steps` y `schema generate`.
  - [DEV]: `dart run drift_dev make-migrations` (o los tres comandos `schema`) y `dart run build_runner build --delete-conflicting-outputs`.
  - Nota (T7 hecha): `make-migrations` de drift_dev 2.34 funcionó (no hizo falta el plan B). Guarda los volcados en una carpeta por base de datos: el v1 se movió con `git mv` a `drift_schemas/app_database/drift_schema_v1.json` y el v2 está en `drift_schemas/app_database/drift_schema_v2.json`. Generó `lib/core/database/app_database.steps.dart` y `test/drift/app_database/` (`migration_test.dart` y `generated/`). `onUpgrade` lanza `SchemaMigrationException` si `from > to` y si no aplica `stepByStep` (`from1To2` crea las tres tablas). El test de migración rellena la plantilla con datos de sesión, idioma y tiempo dev, y comprueba que las tablas nuevas empiezan vacías. `database_opener_test` espera ahora `user_version` 2. El archivo de pasos cuenta en la cobertura global (no es `*.g.dart`).

- [x] **T8. Repositorio, región y semilla.** RF-4, RF-6, RF-9, RF-19, RF-24, RF-25, RNF-6
  - Hecho cuando hay tests con Drift en memoria de éxito, error (`drop table`) y vacío para:
    - la partida (leer y crear con `id = 1`);
    - la preferencia (null = Automático, valor desconocido = fallo);
    - los días resueltos (guardar, leer sin recalcular, podar más de 60 días).

    Además, `DeviceRegionSource` tiene tests con un locale falso (con y sin país) y `SecureSeedSource` da un entero de 32 bits. Las fechas se guardan en ms UTC como en la 001b.
  - Nota (T8 hecha): `RegionSource` y `SeedSource` son interfaces del dominio (domain/repositories/device_sources.dart) que implementan las fuentes de datos; `WorldTimeRulesRead` pasó al dominio. `createGameSave` y `saveWeatherDay` usan `insertOrIgnore` y devuelven lo guardado: si ya había partida o día resuelto, se queda el primero (RF-19, RF-24). La poda es `pruneWeatherDaysBefore(firstKept)`; el «60 días» lo decide el caso de uso (T9). Un valor desconocido guardado (hemisferio o clima) da `StorageFailure` con log. Plan sincronizado.

- [x] **T9. Casos de uso.** RF-4, RF-7, RF-8, RF-9, RF-19, RF-23, RF-24, RF-26, RF-27, RF-39, RF-40, RF-41, RF-42, RF-43
  - Hecho cuando hay tests con mocktail y reloj falso de:
    - `LoadWorldTimeRules`, que registra cada incidencia y devuelve las reglas con sus valores por defecto;
    - `EnsureGameSave`: existe, no existe y fallo al guardar;
    - `GetHemisphere`: fallo o valor corrupto → norte con log;
    - `SaveHemispherePreference`;
    - `GetWeatherDay`:
      - resuelto;
      - sin resolver (lo guarda y lo poda);
      - futuro, anterior a la creación o de más de 60 días → `OutOfRangeFailure` sin guardar nada;
      - cambio de hemisferio con el día ya resuelto (no cambia);
      - reloj adelantado hasta 2100 (solo resuelve el día pedido);
    - `GetDisplayedWeatherDays`: hoy y ayer, antes de las 06:00, y retroceso a antes de la creación → día de creación con log;
    - `LoadWorldTimeSetup`: cada fallo da su valor por defecto, nunca `Left`.

    Todos devuelven `Either` y nunca lanzan.
  - Nota (T9 hecha):
    - El rango de `GetWeatherDay` va por días de clima: «hoy» es `weatherDateOf(hora vista)` (antes de las 06:00, el día anterior es hoy y la fecha de hoy es «futuro») y la creación es `weatherDateOf(createdAt)`. Los 60 días salen de `TimeRules.maxCatchUpDays`; se conservan los 61 días de `hoy − 60` a hoy, y se poda lo anterior tras guardar un día nuevo.
    - Si el reloj está antes de la creación, «hoy» pasa a ser el día de la creación, que se puede pedir (RF-41); los demás días siguen fuera de rango.
    - Sin partida: `MissingGameSaveFailure`. Si `GetHemisphere` fallara, se usa el norte (nunca lanza).
    - `GetHemisphere` devuelve `HemisphereInfo` con `preference` nula si no se pudo leer, y registra con `info` que usa el norte (el repositorio ya registró el error).
    - `LoadWorldTimeSetup` recibe las reglas ya cargadas; sin partida usa una provisional (semilla 0, creada ahora) y sin días un día soleado de la estación vista, con log; nunca `Left`.
    - Plan sincronizado (firmas de los casos de uso).

- [x] **T10. Arranque y registro en DI.** RF-19, RF-39
  - Hecho cuando:
    - `OpenSession` recibe `ensureGameSave` opcional y la llama en cada apertura (si falla, lo registra y la apertura sigue), con tests;
    - `register_world_time.dart` existe y está registrado desde `injection_container.dart` antes de `registerSession`;
    - `register_session.dart` le pasa `EnsureGameSave` a `OpenSession`;
    - un test de DI resuelve todos los registros en los dos sabores;
    - el test que arranca la app (con `mockPlatformChannel`) crea la partida en la primera apertura y no la cambia en la segunda;
    - en el emulador (dev, horizontal) la app abre igual que antes, y una instalación previa con base de datos v1 se migra sin perder nada;
    - `flutter analyze` sin avisos, `flutter test` en verde y la cobertura de dominio ≥ 80 % y la global ≥ 60 %.
  - Nota (T10 hecha):
    - `OpenSession` recibe la dependencia como `UseCase<Object?, NoParams>`, para que session no importe world_time.
    - El repositorio de world_time pide la base de datos de forma perezosa (`AppDatabase Function()`): así las reglas (`registerSingletonAsync<WorldTimeRules>`) se cargan antes de abrir la base de datos.
    - El test de arranque (test/core/di/world_time_wiring_test.dart, en los dos sabores) usa el `StartupBloc` del contenedor real sobre una carpeta temporal, como los tests «todo junto» de dependencies_test, en lugar de `bootstrap` con `mockPlatformChannel`.
    - Emulador Pixel_10 (dev, horizontal):
      - la v1 (commit 97b1414) se instaló con velocidad ×60 y una sesión;
      - al instalar la T10 encima, la base de datos pasó a la versión 2 con las tablas nuevas, sin perder la sesión ni el ×60, y con la partida creada;
      - al reabrir, la partida no cambió;
      - la app abre igual que antes.
    - Resultados: 2733 tests; cobertura de dominio 96,5 % y global 96,2 %.

- Cambios tras el reviewer (1.ª pasada, CAMBIOS PEDIDOS; decididos por el usuario el 11 dic 2026):
  - **RF-43:** sin la lista del sur el clima pasa a soleado, como dice la spec.
  - **Riesgos arreglados:**
    - el 29 de febrero ya no vale como inicio de estación (`SeasonCalendar.bounds` no puede dar una fecha inexistente);
    - si ningún clima puede salir, `WeatherCalculator` da soleado en vez de lanzar;
    - `GetDisplayedWeatherDays` lee la hora del mismo `GameClock` que `GetWeatherDay` (`call(NoParams)`), así los dos están de acuerdo en qué día es hoy.
  - **Riesgos que quedan para la 009b:**
    - la poda va por la hora vista: con el reloj adelantado se borran los días resueltos;
    - un error inesperado al cargar las reglas bloquearía `allReady` (hoy no es alcanzable).

Al acabar la 009a: reviewer, PR a develop y merge. Las historias de Jira siguen En curso hasta que acabe la 009b, salvo QUER-40, que queda abierta hasta QUER-102.
