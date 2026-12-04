# Tareas 001e — Arranque, idioma y pantalla de prueba
Estado: borrador. Spec: specs/001e-arranque-pantalla/spec.md · Plan: specs/001e-arranque-pantalla/plan.md · Rama: feat/001e-arranque-pantalla (desde develop con 001b ya integrada).

Orden de dependencia: T1 → T2 → … → T8. Cada tarea: tests primero (en rojo), código, `flutter test` en verde, `flutter analyze` sin avisos, commit y parar. Las marcadas [DEV] requieren un comando que ejecutas tú. Los tests que arrancan la app usan `mockPlatformChannel(tester)` (test/support). Usa el reloj, el ticker, la base de datos, `session` y `settings` de 001b.

- [x] **T1. [DEV] Formateadores y textos de la pantalla.** Crear `AppFormatters` (fecha, hora, número y monedas del juego según el idioma) y añadir a los dos ARB las claves de esta parte: `startupLoading`, `errorGenericTitle`, `errorGenericBody`, `errorStorageTitle`, `errorStorageBody`, `homeTestTitle`, `homeTestGameTime`, `homeTestLastPlayed`, `homeTestNeverPlayed`, `homeTestCatchUpSteps` (plural), `homeTestCatchUpCapped`, `homeTestClockWentBack`, `coinsAmount`, `languageSpanish`, `languageEnglish`. ARB sencillos, clave y valor. Tú ejecutas `flutter gen-l10n`. Si el plural exige metadatos, los añado solo a esa clave y te lo aviso. RF-15, RF-41
  - Hecho cuando: `flutter gen-l10n` genera sin errores; el test de paridad pasa; los tests comprueban el plural (0, 1 y 3 pasos) y los marcadores en es y en, y que `AppFormatters` da fecha, hora, número y monedas distintos en es y en.

- [x] **T2. Idioma elegido y cambio en caliente.** Crear `LocaleBloc` (`LocaleStarted`, `LocaleChanged`): al arrancar usa el idioma guardado, o el del dispositivo con `resolveAppLocale` si no hay elección; al cambiar, guarda y reconstruye los textos sin reiniciar. Hacer que `App` use su `locale`. RF-16 (RF-17 ya es de 001a)
  - Hecho cuando: los tests con bloc_test cubren sin elección guardada (es, en y fr → en), con elección guardada que gana al dispositivo, cambio en caliente que guarda y emite el nuevo idioma, y error al guardar (se mantiene el idioma y se registra); y un test de widget cambia el idioma y los textos cambian sin recrear la app.

- [x] **T3. Arranque y pantalla de error.** Crear `ErrorPage` (genérica y con detalle, solo muestra) y `StartupBloc` (`StartupRequested`): abre la base con `DatabaseOpener`, ejecuta `OpenSession` y emite `Ready(catchUp)` o `Failed`; hacer que `App` muestre carga, error o la app según su estado. RF-34
  - Hecho cuando: los tests con bloc_test cubren Ready, base ilegible (`Failed` y la app no sigue), migración fallida y error de `OpenSession`; los de widget comprueban la pantalla de carga y el error con textos en es y en y sin desbordes al 150 %; y con la base corrupta el archivo queda con los mismos bytes.

- [x] **T4. Autoguardado y ciclo de vida.** Crear `AutosaveBloc` (guarda cada 30 s con `Ticker` y `TimeRules`, y al pasar a segundo plano o salir) y el widget `LifecycleObserver` que solo envía eventos. RF-27, RF-32
  - Hecho cuando: los tests con bloc_test, `FakeTicker` y `FakeGameClock` cubren guardado al tic de 30 s, guardado al pausar, sin guardado de más al reanudar, error de guardado (estado de fallo y error registrado) y el caso de cierre abrupto (como máximo se pierden 30 s); y un test de widget comprueba que `LifecycleObserver` envía el evento al cambiar el estado de la app.

- [x] **T5. Redirección por partida y registros de dependencias.** Crear `register_session.dart` y `register_settings.dart`, hacer que `register_core` registre la base de datos y que el `GoRouter` se cree de forma perezosa con `HasSavedGame`; añadir la redirección: `game` y sus hijas sin partida → `createCharacter`. Adaptar `bootstrap` y `App` para crear los Bloc globales (idioma, arranque, autoguardado) desde el contenedor. RF-12 (y usa los registros de RF-6 de 001a)
  - Hecho cuando: los tests del router cubren `game` y sus hijas sin partida → `createCharacter`, con partida entra, y las demás rutas no se redirigen; el test del contenedor comprueba que los Bloc son factorías y los repositorios singletons perezosos; y los tests existentes de `App`, `bootstrap` y router se ajustan y pasan.

- [x] **T6. Componente de juego.** Crear `QuerenciaGame` (`FlameGame` mínimo, sin leer datos ni la hora) y `PulseComponent` dibujado con el lienzo, cuya animación (escala y giro con `dt`) es una función pura. RF-39, RF-43
  - Hecho cuando: los tests de la función de animación comprueban valores para `dt` de 0, 1/60 s y 1 s y que es periódica; un test comprueba que el juego se crea con un solo componente; y el test de capas confirma que `lib/game` no importa `data` ni `presentation`.

- [x] **T7. Pantalla de inicio de prueba.** Crear `HomeTestBloc` (`HomeTestStarted`, `HomeTestTicked` cada segundo) y `HomeTestPage` (en `SafeZone`, con el tema): el `GameWidget`, la hora de juego, la última vez jugada y los pasos recuperados, sin controles de depuración. Hacer que la ruta `homeTest` la use. RF-39, RF-40, RF-41, RF-43
  - Hecho cuando: los tests con bloc_test cubren primera apertura (sin última vez jugada), tic que actualiza la hora, pasos recuperados, recuperación con tope y reloj retrocedido; los de widget con Blocs falsos (y el juego sustituido para no depender del bucle de Flame) cubren es y en, texto al 150 % sin desbordes y el tema; y no hay lógica de negocio en los widgets.

- [x] **T8. [DEV] Verificación manual en el emulador y cierre.** Tú pruebas en el emulador en horizontal con `flutter run --flavor dev -t lib/main_dev.dart`: componente animado, hora y última vez jugada, cierre y reapertura, cambio de idioma y fps. Yo actualizo MEMORY.md. RF-16, RF-39, RF-40, RF-41, RNF-3 (y comprueba de extremo a extremo RF-28 de 001b)
  - Hecho cuando: la hora de juego y los pasos recuperados se ven, la última vez jugada se conserva tras cerrar y reabrir, el idioma cambia sin reiniciar y se recuerda, con el emulador en francés se ve en inglés, el componente se mueve a ~60 fps con el medidor de rendimiento en `--profile`, y `flutter analyze`, `dart format --set-exit-if-changed .` y `flutter test` pasan con la cobertura mínima.

## Tamaño
8 tareas. La base de datos, el reloj y los casos de uso se hicieron en specs/001b-tiempo-guardado.

## Decisiones de diseño a confirmar (cambian poco el plan)
1. **Apertura de la base:** `AppDatabase` se crea de forma perezosa y `DatabaseOpener` (de 001b) la abre y verifica; así los repositorios no dependen de registrar nada después del arranque.
2. **Router:** `createRouter` recibe la comprobación de partida y el constructor de la pantalla `homeTest`, para probarlo sin contenedor ni Flame.
3. **Tests con Flame:** en los tests de widget se sustituye el `GameWidget` por un marcador, porque su bucle impide `pumpAndSettle`.
4. **Plurales sin metadatos:** si gen-l10n exige `@metadata` en `homeTestCatchUpSteps`, se añade solo a esa clave y te aviso, porque quieres ARB sencillos.
