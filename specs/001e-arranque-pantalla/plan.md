# Plan 001e — Arranque, idioma y pantalla de prueba
Estado: aprobado. Spec: specs/001e-arranque-pantalla/spec.md. Rama: feat/001e-arranque-pantalla. Sin código en esta fase.

Derivado del plan maestro specs/001-base/plan.md (aprobado el 2026-12-02), que sigue siendo la referencia de las decisiones comunes. Los apartados copiados conservan su numeración original; los recortes indican lo que se difiere a otra parte.

## Alcance
Formateadores y textos de la pantalla, idioma persistido y cambio en caliente (`LocaleBloc`), arranque con `StartupBloc` y pantalla de error, autoguardado con ciclo de vida, redirección por partida y registros de dependencias, componente Flame y pantalla de inicio de prueba. Cubre RF-12, 15, 16, 27, 32, 34, 39, 40, 41 y 43 y RNF-3.

## Dependencias nuevas que se instalan en esta parte (aprobadas en el plan maestro, §0)
- Ninguna nueva (todas llegan en 001a y 001b).
- [DEV] `flutter gen-l10n` al añadir las claves de ARB.

## Estado de partida
Parte de lo que dejan 001a (estructura, DI, ARB, tema, rutas con placeholders), 001d (orientación y sabores) y 001b (reloj, ticker, `TimeRules`, base de datos con apertura segura, `session` y `settings` en dominio y datos). Esta parte sustituye la pantalla `homeTest` provisional por la de prueba.

# Plan técnico

### 3.5 Dependencias (RF-6, 7)
- `core/di/injection_container.dart`: instancia única de get_it; `configureDependencies(AppConfig, {List<void Function(GetIt)> extra})` y `resetDependencies()` (RF-7; para tests, vacía el contenedor).
- Un archivo por funcionalidad en `core/di/`: `register_core.dart`, `register_session.dart`, `register_settings.dart`, `register_design_data.dart`, y `register_debug_tools.dart` (solo lo importa `main_dev.dart`).
- Servicios y repositorios: `registerLazySingleton`. Blocs: `registerFactory`. Los Bloc de ámbito global (idioma, arranque, autoguardado) los crea un `BlocProvider` en la raíz.

> **Recorte en esta parte:** se crean `register_session.dart` y `register_settings.dart`, `register_core` registra la base de datos y el `GoRouter` se crea de forma perezosa con la comprobación de partida y el constructor de la pantalla de prueba; `register_design_data` y `register_debug_tools` llegan en 001c.

### 3.6 Idiomas (RF-13 a RF-17)
| Archivo | Responsabilidad |
|---|---|
| `l10n.yaml` | Config de `flutter gen-l10n`: `arb-dir: lib/core/l10n/arb`, plantilla `app_es.arb`, salida en `lib/core/l10n/generated` |
| `core/l10n/arb/app_es.arb`, `app_en.arb` | Claves de §8, mismas en ambos, con `@` de metadatos, plurales y placeholders ICU |
| `core/l10n/app_formatters.dart` | Fecha, hora, número y monedas del juego según el `Locale` (con `intl`). «Monedas» = moneda del juego: número formateado + texto de ARB, no ISO 4217 |
| `core/l10n/locale_resolver.dart` | Resolución del idioma del dispositivo: `es` si es español, `en` en cualquier otro caso (RF-17) |

> **Recorte en esta parte:** se añaden `app_formatters.dart` y el guardado del idioma; el selector de dev es de 001c.

### 3.7 Tema e interfaz común (RF-44)
| Archivo | Responsabilidad |
|---|---|
| `core/ui/app_colors.dart` | Paleta cálida y apagada (papel, madera clara, cuero, verde musgo, terracota) con valores **provisionales** a validar por arte |
| `core/ui/app_typography.dart` | Títulos 20 sp en serif suave, cuerpo 14 sp y pequeño 12 sp en sans (GDD 19.0). Las fuentes definitivas las elige arte: se usa la lista de familias del sistema (serif / sans) y se cambia en un solo punto |
| `core/ui/app_theme.dart` | `ThemeData` con la paleta, la tipografía y botones de 48×48 dp mínimo, 8 dp de separación, borde de cuero fino |
| `core/ui/safe_zone.dart` | Widget que deja 32 dp a izquierda y derecha y 8 dp arriba y abajo (GDD 19.0) |
| `core/ui/error_page.dart` | Pantalla de error genérica (RF-25) y variante con detalle (RF-24, RF-34); solo muestra, sin lógica |

> **Recorte en esta parte:** se añade `error_page.dart` (genérica y con detalle).

### 3.8 App raíz y navegación (RF-10, 11, 12, 39)
| Archivo | Responsabilidad |
|---|---|
| `core/app/app.dart` | `MaterialApp.router` con tema, `locale` del `LocaleBloc`, delegados de l10n y el router. Un `builder` muestra, según el estado de `StartupBloc`, carga, error o la app |
| `core/app/lifecycle_observer.dart` | Widget con `AppLifecycleListener` que solo **envía eventos** al `AutosaveBloc` (sin lógica) |
| `core/router/route_names.dart` | Nombres y rutas constantes: `loading`, `menu`, `createCharacter`, `choosePuppy`, `game`, `notebook`, `map`, `settings`, `credits`, `homeTest`, y hijas de `game`: `backpack`, `profiles`, `shop` (RF-10, 11) |
| `core/router/app_router.dart` | Construye el `GoRouter`. **Ruta inicial: `homeTest`** (RF-39). Las pantallas reales no existen: cada ruta usa `PlaceholderPage` con un texto de ARB. `redirect`: si la ruta es `game` o una hija y `HasSavedGame` devuelve falso → `createCharacter` (RF-12) |
| `core/router/placeholder_page.dart` | Pantalla provisional «Próximamente» con ARB |
La redirección se verifica solo con tests (decisión del usuario); no hay forma de llegar a ella desde la pantalla de prueba.

> **Recorte en esta parte:** se añaden `lifecycle_observer`, el `builder` con `StartupBloc` y la redirección de `game` y sus hijas. La ruta `homeTest` apunta a la pantalla de prueba real.

### 4.4 `home_test` (RF-39 a RF-45)
Solo presentation. `HomeTestPage` (en `SafeZone`, con el tema) contiene: el `GameWidget` de `lib/game`, la hora de juego, la última vez jugada, los pasos recuperados y, solo en dev (`AppConfig.isDev`), los controles de tiempo acelerado incrustados (`DebugTimeControls`: ×1, ×60, ×1440 y salto de días, RF-42) y un botón que abre el menú de depuración. `HomeTestBloc` (§5.6).

> **Recorte en esta parte:** sin los controles de tiempo ni el botón del menú de depuración (001c): el cuerpo de la pantalla recibe un constructor de widget opcional, nulo en esta parte.

### 4.6 `lib/game/` (RF-39, 43)
| Archivo | Responsabilidad |
|---|---|
| `game/querencia_game.dart` | `FlameGame` mínimo con un fondo y el componente de prueba. No lee datos ni la hora |
| `game/components/pulse_component.dart` | Componente dibujado con el lienzo (sin imágenes): se escala y gira con `dt`, para ver la animación y medir 60 fps. La lógica de animación es una función pura testeable |
El juego no importa `data` ni `presentation` (RF-4).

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

> **Recorte en esta parte:** sin `AutosaveSuspended` (001c).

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

> **Recorte en esta parte:** el arranque solo abre la base de datos y ejecuta `OpenSession`; el paso de validación de datos de diseño se añade en 001c.

### 5.5 Idioma (RF-16, 17, 46)
```
LocaleStarted:      guardado = GetLanguage(); locale = guardado ?? resolver(idioma del dispositivo)   # es → es; otro → en
LocaleChanged(l):   locale = l; SaveLanguage(l)            # la interfaz se reconstruye sin reiniciar
```

> **Recorte en esta parte:** solo `LocaleStarted` y `LocaleChanged`; el selector de dev es de 001c.

### 5.6 Pantalla de prueba (RF-40, 41)
```
HomeTestStarted:   snapshot + catchUp del StartupBloc; suscribirse a ticker.every(1 s)
HomeTestTicked:    now = clock.now()
Estado: now, previousLastPlayedAt, steps, wasCapped, clockWentBack
```

### 6.3 Claves ARB (es y en, mismas claves; todo con `@` de metadatos)
`appTitle` · `startupLoading` · `errorGenericTitle` · `errorGenericBody` · `errorStorageTitle` · `errorStorageBody` · `errorDesignDataTitle` · `errorDesignDataItem(file, field, reason)` · `placeholderComingSoon` · `homeTestTitle` · `homeTestGameTime(time)` · `homeTestLastPlayed(date)` · `homeTestNeverPlayed` · `homeTestCatchUpSteps(n)` (**plural**) · `homeTestCatchUpCapped` · `homeTestClockWentBack` · `homeTestOpenDebug` · `coinsAmount(amount)` · `languageSpanish` · `languageEnglish` · `debugMenuTitle` · `debugSpeedLabel` · `debugSpeedValue(x)` · `debugSkipDays(n)` (**plural**) · `debugSimulateAbsence(n)` · `debugAbsenceDone` · `debugLanguageLabel`.

> **Recorte en esta parte:** claves de esta parte: `startupLoading`, `errorGenericTitle`, `errorGenericBody`, `errorStorageTitle`, `errorStorageBody`, `homeTestTitle`, `homeTestGameTime`, `homeTestLastPlayed`, `homeTestNeverPlayed`, `homeTestCatchUpSteps` (plural), `homeTestCatchUpCapped`, `homeTestClockWentBack`, `coinsAmount`, `languageSpanish`, `languageEnglish`. El resto llega en 001c.


## Mapa RF → parte del plan
| RF | Dónde |
|---|---|
| RF-12 | §3.8 |
| RF-15 | §3.6 (formateadores, plural y placeholders) |
| RF-16 | §4.2 (001b), §5.5 |
| RF-27, 32 | §5.3 |
| RF-34 | §5.4 y §3.7 |
| RF-39, 40, 41, 43 | §4.4, §4.6, §5.6 |
| RNF-3 | §4.6 y manual |

## Decisiones técnicas aplicables (con alternativa descartada)
5. **`Ticker` inyectable** para refrescar la hora y el autoguardado. Descartado: `Timer.periodic` directo en el Bloc (no testeable sin esperas) y `DateTime.now()` (prohibido fuera de `core/time`).
13. **Sin Flame test:** el componente tiene su lógica en una función pura; el dibujo se comprueba a mano. Descartado: flame_test (dependencia nueva).

## Estrategia de tests (mocktail, bloc_test; éxito, error y vacío)
Soporte: `FakeGameClock`, `FakeTicker` y `mockPlatformChannel(tester)` (de 001b y 001d), repositorios con mocktail.
| Qué | Tests | RF |
|---|---|---|
| `AppFormatters` | fecha, hora, número y monedas en es y en | RF-15 |
| Blocs con bloc_test | `StartupBloc` (Ready, Failed storage), `AutosaveBloc` (cada 30 s, pausa, error de guardado), `LocaleBloc` (guardado, idioma sin elección, cambio en caliente), `HomeTestBloc` (tic, sin última vez jugada, reloj retrocedido): éxito, error y vacío | RF-16, 27, 32, 34, 40 |
| Widget | Pantalla de prueba con Blocs falsos en es y en, texto al 150 % sin desbordes, tema; `ErrorPage` genérica y con detalle | RF-39 a 41, 44 |
| `PulseComponent` | función de animación pura | RF-39 |
| Manual en emulador, horizontal, sabor dev | Componente animado; hora, última vez jugada y pasos recuperados; cerrar y reabrir conserva la última vez jugada; cambio de idioma sin reiniciar y recordado; ~60 fps con el medidor de rendimiento en `--profile` | RF-16, 39 a 41, RNF-3 |

## Previsión de tareas
8 tareas de 20-30 min (detalle en `tasks.md`): formateadores y textos; idioma persistido; arranque y pantalla de error; autoguardado y ciclo de vida; redirección y registros; componente Flame; pantalla de prueba; verificación manual. Con [DEV]: `gen-l10n`.
