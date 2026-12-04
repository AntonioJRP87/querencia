# Plan 001a — Cimientos del proyecto
Estado: aprobado. Spec: specs/001a-cimientos/spec.md. Rama: feat/001a-cimientos. Sin código en esta fase.

Derivado del plan maestro specs/001-base/plan.md (aprobado el 2026-12-02), que sigue siendo la referencia de las decisiones comunes. Los apartados copiados conservan su numeración original; los recortes indican lo que se difiere a otra parte.

## Alcance
Estructura de capas y su test, very_good_analysis, errores y logger, contenedor de dependencias, rutas con nombre y pantallas provisionales, ARB es/en con resolución de idioma y test de paridad, tema visual, puntos de entrada dev y prod y README. Cubre RF-1 a 11, 13, 14, 17, 44 y 45. La orientación, las versiones mínimas y los sabores nativos van en 001d.

## Dependencias nuevas que se instalan en esta parte (aprobadas en el plan maestro, §0)
- Normales: flutter_bloc, equatable, get_it, go_router, fpdart, intl, flutter_localizations (SDK).
- Dev: very_good_analysis (sustituye a flutter_lints), bloc_test, mocktail.
- No se añaden Drift, Flame ni build_runner (001b).

## Estado de partida
Proyecto Flutter recién creado, con `lib/main.dart` y `test/widget_test.dart` de plantilla y `flutter_lints`; CI `check` de la spec 002 operativo (001a no lo cambia: ya ejecuta los tests nuevos). La configuración nativa de Android e iOS no se toca en esta parte (001d).

# Plan técnico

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

> **Recorte en esta parte:** las carpetas de `database`, `features/session`, `settings`, `design_data`, `home_test`, `debug_tools` y `game` se crean cuando se usan (001b, 001c); aquí solo existen `core/{app,config,di,errors,l10n,router,time?,ui}` y los `.gitkeep` o README necesarios para documentar la estructura. `core/time` llega en 001b.

### 3.1 Configuración y sabores (RF-18, 19, 20)
| Archivo | Responsabilidad | RF |
|---|---|---|
| `core/config/flavor.dart` | `enum Flavor { dev, prod }` | RF-18 |
| `core/config/app_config.dart` | `AppConfig(flavor)` con `isDev`; se pasa al bootstrap y se registra en DI | RF-19, 20 |
| `main_dev.dart` | Crea `AppConfig(dev)` y llama a `bootstrap` con los registros extra de depuración y la ruta del menú de depuración | RF-19 |
| `main_prod.dart` | Crea `AppConfig(prod)` y llama a `bootstrap` sin nada de depuración | RF-20 |
| `core/app/bootstrap.dart` | Orden: bloquear orientación → registrar dependencias → `runApp`. Captura errores no controlados y los pasa al logger | RF-9, 36 |

> **Recorte en esta parte:** `main_dev.dart` llama al bootstrap con la lista `extra` vacía (el menú de depuración llega en 001c). El bootstrap solo registra dependencias y captura errores no controlados (el bloqueo de orientación llega en 001d); no hay `StartupBloc`. `Flavor` y `AppConfig` se crean aquí como apoyo del contenedor y de los puntos de entrada; los sabores nativos son de 001d.

### 3.2 Errores y casos de uso (RF-8, 9)
| Archivo | Responsabilidad |
|---|---|
| `core/errors/failure.dart` | `Failure` base abstracta con mensaje y causa opcional; subtipos `StorageFailure`, `MigrationFailure`, `UnexpectedFailure`. (`DesignDataFailure` vive en `design_data/domain`) |
| `core/errors/use_case.dart` | `UseCase<T, P>` con `Future<Either<Failure, T>> call(P)` y `NoParams` |
| `core/errors/app_logger.dart` | Interfaz `AppLogger` (`info`, `error`) y su única implementación sobre `dart:developer`; un solo registro en DI |
| `core/errors/guard.dart` | Función que ejecuta una operación, convierte cualquier excepción en `Left(Failure)` y la registra en el logger. Los repositorios de `data` la usan; así ningún caso de uso lanza hacia presentation |

### 3.5 Dependencias (RF-6, 7)
- `core/di/injection_container.dart`: instancia única de get_it; `configureDependencies(AppConfig, {List<void Function(GetIt)> extra})` y `resetDependencies()` (RF-7; para tests, vacía el contenedor).
- Un archivo por funcionalidad en `core/di/`: `register_core.dart`, `register_session.dart`, `register_settings.dart`, `register_design_data.dart`, y `register_debug_tools.dart` (solo lo importa `main_dev.dart`).
- Servicios y repositorios: `registerLazySingleton`. Blocs: `registerFactory`. Los Bloc de ámbito global (idioma, arranque, autoguardado) los crea un `BlocProvider` en la raíz.

> **Recorte en esta parte:** solo `register_core.dart` (configuración, logger, router). Los registros de `session`, `settings`, `design_data` y `debug_tools` llegan con sus partes.

### 3.6 Idiomas (RF-13 a RF-17)
| Archivo | Responsabilidad |
|---|---|
| `l10n.yaml` | Config de `flutter gen-l10n`: `arb-dir: lib/core/l10n/arb`, plantilla `app_es.arb`, salida en `lib/core/l10n/generated` |
| `core/l10n/arb/app_es.arb`, `app_en.arb` | Claves de §8, mismas en ambos, con `@` de metadatos, plurales y placeholders ICU |
| `core/l10n/app_formatters.dart` | Fecha, hora, número y monedas del juego según el `Locale` (con `intl`). «Monedas» = moneda del juego: número formateado + texto de ARB, no ISO 4217 |
| `core/l10n/locale_resolver.dart` | Resolución del idioma del dispositivo: `es` si es español, `en` en cualquier otro caso (RF-17) |

> **Recorte en esta parte:** ARB con solo `appTitle` y `placeholderComingSoon`; `locale_resolver` y su test aquí. Los formateadores (`app_formatters`), el guardado del idioma y el `LocaleBloc` llegan en 001b; la app usa `localeResolutionCallback` con el resolver (idioma del dispositivo).

### 3.7 Tema e interfaz común (RF-44)
| Archivo | Responsabilidad |
|---|---|
| `core/ui/app_colors.dart` | Paleta cálida y apagada (papel, madera clara, cuero, verde musgo, terracota) con valores **provisionales** a validar por arte |
| `core/ui/app_typography.dart` | Títulos 20 sp en serif suave, cuerpo 14 sp y pequeño 12 sp en sans (GDD 19.0). Las fuentes definitivas las elige arte: se usa la lista de familias del sistema (serif / sans) y se cambia en un solo punto |
| `core/ui/app_theme.dart` | `ThemeData` con la paleta, la tipografía y botones de 48×48 dp mínimo, 8 dp de separación, borde de cuero fino |
| `core/ui/safe_zone.dart` | Widget que deja 32 dp a izquierda y derecha y 8 dp arriba y abajo (GDD 19.0) |
| `core/ui/error_page.dart` | Pantalla de error genérica (RF-25) y variante con detalle (RF-24, RF-34); solo muestra, sin lógica |

> **Recorte en esta parte:** sin `error_page.dart` (001b).

### 3.8 App raíz y navegación (RF-10, 11, 12, 39)
| Archivo | Responsabilidad |
|---|---|
| `core/app/app.dart` | `MaterialApp.router` con tema, `locale` del `LocaleBloc`, delegados de l10n y el router. Un `builder` muestra, según el estado de `StartupBloc`, carga, error o la app |
| `core/app/lifecycle_observer.dart` | Widget con `AppLifecycleListener` que solo **envía eventos** al `AutosaveBloc` (sin lógica) |
| `core/router/route_names.dart` | Nombres y rutas constantes: `loading`, `menu`, `createCharacter`, `choosePuppy`, `game`, `notebook`, `map`, `settings`, `credits`, `homeTest`, y hijas de `game`: `backpack`, `profiles`, `shop` (RF-10, 11) |
| `core/router/app_router.dart` | Construye el `GoRouter`. **Ruta inicial: `homeTest`** (RF-39). Las pantallas reales no existen: cada ruta usa `PlaceholderPage` con un texto de ARB. `redirect`: si la ruta es `game` o una hija y `HasSavedGame` devuelve falso → `createCharacter` (RF-12) |
| `core/router/placeholder_page.dart` | Pantalla provisional «Próximamente» con ARB |
La redirección se verifica solo con tests (decisión del usuario); no hay forma de llegar a ella desde la pantalla de prueba.

> **Recorte en esta parte:** sin `lifecycle_observer`, sin `StartupBloc` en el `builder` y sin redirección por partida (001b). La ruta inicial `homeTest` usa `PlaceholderPage` con tema y textos ARB; el tema se aplica en ella.

### 6.6 README (RF-2)
Estructura de carpetas, reglas de dependencia de §2, cómo ejecutar cada sabor, cómo regenerar Drift y l10n, y formato del esquema de datos.

> **Recorte en esta parte:** sin la parte de ejecución por sabor (`--flavor`), que se documenta en 001d; aquí `flutter run -t lib/main_dev.dart` y `-t lib/main_prod.dart`.


## Mapa RF → parte del plan
| RF | Dónde |
|---|---|
| RF-1, 2 | §2, §6.6 |
| RF-3, 4 | §2 y test de capas |
| RF-5 | `analysis_options.yaml` con very_good_analysis; CI existente |
| RF-6, 7 | §3.5 |
| RF-8, 9 | §3.2 |
| RF-10, 11 | §3.8 |
| RF-13, 14, 17 | §3.6 |
| RF-44 | §3.7 y pantalla provisional (§3.8) |
| RF-45 | test de capas (sin `Cubit` ni `setState` en `lib/`) y revisión |
| RNF-2, 5 | convenciones, §0 del maestro |

## Decisiones técnicas aplicables (con alternativa descartada)
3. **Test de imports en vez de import_lint o custom_lint** (decisión del usuario). Descartado: ambos plugins.
4. **Logger propio sobre `dart:developer`.** Descartado: el paquete logger.
10. **Estados y eventos con equatable** (aprobado, §0). Descartado: `==` a mano.
12. **Pantallas provisionales de rutas con un único `PlaceholderPage`.** Descartado: una página por ruta (serían pantallas reales fuera de alcance).

## Estrategia de tests (mocktail, bloc_test; éxito, error y vacío)
Doble de pruebas: `FakeAppLogger` (registra llamadas). No hay tiempo en esta parte.
| Qué | Tests | RF |
|---|---|---|
| **Test de capas** | Función pura sobre un mapa archivo→imports; se prueba con fixtures que violan cada regla (domain→data, domain→Flutter, game→data, presentation→data, core→features); aplica las reglas a `lib/**`; busca `Cubit` y `setState` con lógica | RF-3, 4, 45 |
| **Test de paridad ARB** | Mismas claves y placeholders en es y en | RF-13, 14 |
| `locale_resolver` | es → es; fr → en; sin idioma → en | RF-17 |
| `guard` y `Failure` | éxito, excepción convertida en `Left` y registrada en el logger, vacío | RF-8, 9 |
| `injection_container` | `reset` deja el contenedor vacío; servicios singleton y Blocs factoría | RF-6, 7 |
| Router | nombres únicos y constantes; hijas de `game`; ruta inicial `homeTest` | RF-10, 11 |
| `AppConfig` | `isDev` según sabor (apoyo del contenedor y de los puntos de entrada) | RF-6 |
| Widget | Pantalla provisional con tema, texto es y en, sin desbordes con texto al 150 %, dentro de `SafeZone` | RF-13, 44 |
| Manual en emulador (girado a horizontal a mano; el bloqueo llega en 001d) | `flutter run -t lib/main_dev.dart` y `-t lib/main_prod.dart`; tema y texto traducido; idioma del emulador en es, en y fr (fr → inglés) | RF-13, 17, 44 |

## Previsión de tareas
10 tareas de 20-30 min (detalle en `tasks.md`): análisis y dependencias; estructura y README; test de capas; errores, `UseCase`, logger; DI y configuración; ARB y resolver; tema; rutas y placeholders; app y puntos de entrada; verificación manual.
