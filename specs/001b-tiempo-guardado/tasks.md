# Tareas 001b — Reloj de juego y guardado local
Estado: implementada (PR #9 mergeada). Spec: specs/001b-tiempo-guardado/spec.md · Plan: specs/001b-tiempo-guardado/plan.md · Rama: feat/001b-tiempo-guardado (desde develop actualizado).

Orden de dependencia: T1 → T2 → … → T9. Cada tarea: tests primero (en rojo), código, `flutter test` en verde, `flutter analyze` sin avisos, commit y parar. Las marcadas [DEV] requieren un comando que ejecutas tú. Esta parte no cambia lo que ve el jugador: el cableado con la interfaz es 001e.

## A. Base de datos y reloj

- [x] **T1. [DEV] Dependencias y verificación de SQLite en los tests.** Añadir las dependencias aprobadas (normales: flame, drift, path_provider, path; dev: drift_dev, build_runner). Tú ejecutas `flutter pub add flame drift path_provider path` y `flutter pub add --dev drift_dev build_runner`. Escribir un test que abre una base de datos en memoria con Drift y ejecuta `select 1`. Empujar la rama y abrir una PR en borrador para ver el CI de ubuntu. RF-31, RF-35
  - Hecho cuando: el test pasa en local con `flutter test`; `flutter analyze` sigue sin avisos; `pubspec.yaml` no incluye ningún paquete de red, analítica ni servicios de terceros (RF-35); y el job `check` de la PR en borrador pasa en el CI (si SQLite falla en ubuntu, se resuelve aquí antes de seguir).

- [x] **T2. iOS: Podfile con los sabores.** Al añadir plugins nativos aparece el Podfile. Fijar `platform :ios, '15.0'`, mapear las configuraciones (`Debug-dev`, `Release-dev`, `Profile-dev`, `Debug-prod`, …, además de las tres originales) a los modos de CocoaPods, e incluir en cada `xcconfig` de modo y sabor el archivo de Pods que le corresponde. Si `pod install` falla por el entorno (CocoaPods o Ruby), paro y te pido el comando. sin RF nuevo: mantiene RF-18 de 001d con plugins nativos
  - Hecho cuando: `flutter build ios --debug --no-codesign --flavor dev -t lib/main_dev.dart` y el de `prod` terminan bien, `xcodebuild -list` sigue mostrando los esquemas `dev` y `prod`, y los tests de `test/platform` pasan (ajustados si el Podfile añade configuraciones o includes).

- [x] **T3. Reloj de juego y ticker.** Crear `GameClock` (`now()`), `SystemGameClock` (el único `DateTime.now()` del proyecto) y `Ticker.every(Duration)` con su implementación sobre `Stream.periodic`. Crear en test/support `FakeGameClock` (hora controlada por el test) y `FakeTicker` (stream que emite el test). RF-26, RF-30
  - Hecho cuando: los tests comprueban que `SystemGameClock` devuelve la hora local del dispositivo (dentro de un margen), que `FakeGameClock` se puede fijar y avanzar y que sustituye al real en un caso de uso de prueba, que `FakeTicker` emite bajo control del test, y que `grep` no encuentra `DateTime.now()` fuera de `core/time`.

- [x] **T4. Reglas de tiempo y cálculo de recuperación.** Crear `TimeRules` (paso de 15 min, máximo 60 días, autoguardado cada 30 s) leídas de `assets/data/time_rules.json` (declarado en pubspec), la entidad `CatchUp` y la función pura `calculateCatchUp(now, lastPlayedAt, rules)`. RF-28, RF-29
  - Hecho cuando: los tests cubren sin última vez jugada, 0 min, 14 min (0 pasos), 15 min (1 paso), 59 días, 61 días (tope y `wasCapped`) y reloj retrocedido (`clockWentBack`, tiempo cero), y otro test comprueba que `time_rules.json` existe y trae los tres valores como enteros positivos.

- [x] **T5. [DEV] Esquema de Drift v1 y migraciones.** Crear `AppDatabase` con las tres tablas del plan §7 (`session_state`, `app_preferences`, `dev_time_state`), `schemaVersion = 1` y migración paso a paso sin pasos todavía. Tú ejecutas `dart run build_runner build --delete-conflicting-outputs` y `dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/` para versionar el volcado v1. RF-31, RF-33
  - Hecho cuando: con la base en memoria, los tests comprueban que las tres tablas existen con los valores por defecto (`speed` 1, `offset_millis` 0), que cada tabla admite una sola fila (id fijo en 1) y que `user_version` es 1; y que el archivo `drift_schemas/drift_schema_v1.json` existe. El código generado queda versionado.

- [x] **T6. Apertura segura de la base de datos.** Crear `DatabaseOpener`: abre (o crea) el archivo en la carpeta de datos de la app y verifica que se puede leer; si falla al abrir o al migrar devuelve `Left(StorageFailure)` o `Left(MigrationFailure)`, lo registra y **no borra ni renombra** el archivo. RF-33 (y el mecanismo de RF-34, que completa 001e)
  - Hecho cuando: los tests con archivos temporales comprueban que un archivo corrupto da `Left(StorageFailure)` con los mismos bytes antes y después y sin base nueva ni archivos de más, que una base con `user_version` superior da `Left(MigrationFailure)` sin modificarse, que una base v1 con datos se reabre intacta (RF-33), y que una carpeta nueva crea la base vacía.

## B. Sesión y ajustes (dominio y datos)

## B. Sesión y ajustes (dominio y datos)

- [x] **T7. Sesión: dominio.** Crear en `features/session/domain` las entidades `SessionSnapshot` y el repositorio abstracto `SessionRepository` (`getSnapshot`, `saveLastPlayedAt`, `getDevTimeState`, `saveDevTimeState`), y los casos de uso `OpenSession`, `SaveLastPlayed`, `HasSavedGame` y `GetSessionSnapshot`, con el tiempo inyectado por `GameClock` y `TimeRules`. RF-28, RF-29 (y el mecanismo de RF-12, RF-27 y RF-32, que completa 001e)
  - Hecho cuando: los tests con repositorio mocktail y `FakeGameClock` cubren éxito, `Left` del repositorio y vacío en cada caso de uso, que `OpenSession` calcula el `CatchUp` y guarda la nueva última vez jugada, que `SaveLastPlayed` nunca la retrocede (con el reloj retrocedido no cambia nada), y el test de capas sigue en verde (domain solo con Dart puro, `core/errors` y `core/time`).

- [x] **T8. Sesión: datos.** Crear `SessionRepositoryImpl` sobre `session_state` y `dev_time_state` (fechas en milisegundos UTC, todo dentro de `guard`) y la fuente que lee `time_rules.json`. RF-31 (y el almacenamiento que usarán RF-27 y RF-32 de 001e y RF-48 de 001c)
  - Hecho cuando: con Drift en memoria los tests cubren lectura vacía (sin última vez jugada y `hasSavedGame` falso), guardado y lectura posterior, `hasSavedGame` verdadero cuando `game_created_at` está relleno (insertado por el test), conversión correcta entre hora local y UTC, y error de E/S convertido en `Left` con el error registrado.

- [x] **T9. Ajustes (idioma): dominio y datos.** Crear `AppLanguage { es, en }`, `SettingsRepository` (`getLanguage`, `saveLanguage`), los casos de uso `GetLanguage` y `SaveLanguage` y `SettingsRepositoryImpl` sobre `app_preferences`. mecanismo de RF-16 (lo completa 001e)
  - Hecho cuando: los tests cubren éxito, error y vacío: sin elección guardada devuelve nulo, guarda y vuelve a leer es y en, un valor desconocido en la base se trata como sin elección, y un error de E/S da `Left`.

## C. Idioma, arranque y pantalla de prueba

## Tamaño
9 tareas. El cableado con la interfaz (formatos e idioma, arranque, autoguardado, redirección, componente Flame y pantalla de prueba) se separó en specs/001e-arranque-pantalla.
