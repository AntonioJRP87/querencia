# Tareas 001a — Cimientos del proyecto
Estado: implementada (PR #6 mergeada). Spec: specs/001a-cimientos/spec.md · Plan: specs/001a-cimientos/plan.md · Rama: feat/001a-cimientos (desde develop actualizado).

Orden de dependencia: T1 → T2 → … → T10. Cada tarea: tests primero (en rojo), código, `flutter test` en verde, `flutter analyze` sin avisos, commit y parar. Las marcadas [DEV] requieren un comando que ejecutas tú. La orientación, las versiones mínimas y los sabores nativos están en 001d-plataforma.

- [x] **T1. [DEV] Dependencias y análisis estático.** Añadir a pubspec las dependencias aprobadas (flutter_bloc, equatable, get_it, go_router, fpdart, intl, flutter_localizations; dev: very_good_analysis, bloc_test, mocktail), cambiar `analysis_options.yaml` a very_good_analysis y eliminar el código y el test de plantilla. Tú ejecutas `flutter pub get`. RF-5
  - Hecho cuando: `flutter pub get` termina sin errores, `flutter analyze` no da avisos, `dart format --set-exit-if-changed .` no cambia nada y `flutter test` pasa (aunque sea con un solo test mínimo).

- [x] **T2. Estructura de carpetas y README.** Crear `lib/core/{app,config,di,errors,l10n,router,ui}`, `lib/features` y `lib/game` (con marcadores donde aún no haya archivos) y escribir en el README la estructura, las reglas de dependencia entre capas, cómo ejecutar cada punto de entrada (`flutter run -t lib/main_dev.dart`) y cómo regenerar l10n. RF-1, RF-2
  - Hecho cuando: las carpetas existen en git y el README contiene la estructura, las reglas de §2 del plan (domain, data, presentation, game, core) y los comandos de ejecución y de `flutter gen-l10n`.

- [x] **T3. Test de capas.** Escribir un test que recorre `lib/**`, extrae los imports y aplica las reglas (domain sin data, presentation, Flutter, Drift, Bloc, get_it, go_router ni Flame; game sin data ni presentation; presentation sin data; core sin features salvo `di`, `router` y `app`), y que además prohíbe `Cubit` y `setState` con lógica en `lib/`. La comprobación es una función pura probada con fixtures que violan cada regla. RF-3, RF-4, RF-45
  - Hecho cuando: hay un test en rojo por cada fixture que viola una regla (domain→data, domain→Flutter, game→data, presentation→data, core→features, uso de Cubit) y en verde con `lib/` real.

- [x] **T4. Errores, caso de uso base y logger.** Crear `Failure` con sus subtipos, `UseCase`/`NoParams`, `AppLogger` con su implementación sobre `dart:developer` y la función `guard` que convierte excepciones en `Left(Failure)` y las registra. RF-8, RF-9
  - Hecho cuando: los tests con `FakeAppLogger` cubren éxito, excepción convertida en `Left` con una llamada al logger, y resultado vacío, y pasan junto con el test de capas.

- [x] **T5. Configuración de sabor y contenedor de dependencias.** Crear `Flavor`, `AppConfig`, el contenedor único de get_it con `configureDependencies(config, extra)` y `resetDependencies()`, y `register_core.dart` (configuración, logger). RF-6, RF-7
  - Hecho cuando: los tests comprueban que `reset` deja el contenedor vacío, que un servicio de prueba es singleton perezoso y un Bloc de prueba es una factoría (instancias distintas), y que `AppConfig.isDev` depende del sabor.

- [x] **T6. [DEV] Textos en español e inglés.** Crear `l10n.yaml`, `app_es.arb` y `app_en.arb` con `appTitle` y `placeholderComingSoon`, el resolvedor de idioma (es → es; otro → en) y el test de paridad de claves y placeholders. Tú ejecutas `flutter gen-l10n`. RF-13, RF-14, RF-17
  - Hecho cuando: `flutter gen-l10n` genera sin errores, el test de paridad falla si se quita una clave de un idioma (comprobado a mano una vez) y pasa con los dos ARB, y el resolvedor devuelve es para `es`, en para `en` y en para `fr`.

- [x] **T7. Tema visual y zona segura.** Crear paleta cálida (valores provisionales), tipografía (títulos 20 sp en serif, cuerpo 14 sp y pequeño 12 sp), `ThemeData` con botones de 48×48 dp, 8 dp de separación y borde fino, y el widget de zona segura (32 dp laterales, 8 dp arriba y abajo). RF-44
  - Hecho cuando: los tests de widget comprueban los tamaños de texto, el tamaño mínimo de los botones y los márgenes de la zona segura, y no hay desbordes con el texto al 150 %.

- [x] **T8. Rutas con nombre y pantallas provisionales.** Crear los nombres y rutas constantes (carga, menú, crear personaje, elegir cachorro, juego, cuaderno, mapa, ajustes, créditos, `homeTest` y las hijas de juego: mochila, fichas, tienda), `PlaceholderPage` con texto de ARB y el `GoRouter` con `homeTest` como ruta inicial. RF-10, RF-11
  - Hecho cuando: los tests comprueban que los nombres son únicos, que mochila, fichas y tienda cuelgan de la ruta del juego, que la ruta inicial es `homeTest` y que cada ruta abre su página provisional.

- [x] **T9. App raíz, arranque y puntos de entrada.** Crear la app con tema, delegados de l10n, resolvedor de idioma y router, el `bootstrap` (registra dependencias y captura errores no controlados hacia el logger) y `main_dev.dart` y `main_prod.dart` con su `AppConfig` y sin registros extra. RF-13, RF-44
  - Hecho cuando: un test de widget arranca la app y muestra `appTitle` y `placeholderComingSoon` en es y en, con el tema aplicado y sin desbordes al 150 %, y `flutter analyze` no da avisos en ambos puntos de entrada.

- [x] **T10. [DEV] Verificación manual en el emulador y cierre.** Tú ejecutas `flutter run -t lib/main_dev.dart` y `-t lib/main_prod.dart` con el emulador girado a horizontal a mano y cambias su idioma a es, en y fr. Yo actualizo MEMORY.md (y CLAUDE.md si cambia algo permanente). RF-13, RF-17, RF-44
  - Hecho cuando: en ambos arranques se ve la pantalla provisional con el tema, el texto está en español con el emulador en es, en inglés con en y en inglés con fr, y `flutter analyze`, `dart format --set-exit-if-changed .` y `flutter test` pasan.

## Tamaño
10 tareas (el máximo pedido). La plataforma (orientación, versiones mínimas y sabores) se separó en specs/001d-plataforma.
