# CLAUDE.md — Querencia

Simulador de vida rural 2D (aspecto 3D, isométrico) para móvil: granja, huerto, animales con ciclo de vida completo y un perro compañero, en tiempo real. Un jugador, sin conexión, solo en horizontal. Diseño completo en docs/gdd.md.

## Stack y estructura
- Flutter + Flame (flame_tiled; flame_audio aún no está en pubspec: añadirlo con el primer sonido, previa aprobación) · Android e iOS · sabores dev y prod.
- Estado: flutter_bloc (solo Bloc; tests con bloc_test y mocktail) · DI: get_it · Rutas: go_router · Datos: Drift · Errores: fpdart.
- lib/core/{app,config,database,di,errors,l10n,router,time,ui} · lib/features/<feature>/{domain,data,presentation} · lib/game/ (Flame: map/ base de los mapas, controls/ y components/) · assets/data/*.json (datos de diseño; ver docs/design-data.md) · specs/ (SDD) · tool/coverage_summary.sh (mínimos de cobertura, lo usa el CI).
- DI: un lib/core/di/register_<feature>.dart por feature; lo solo-dev se registra desde register_debug_tools.
- Skills de .claude/skills: sdd, feature-flame y tests-flame (código de lib/game y su dominio); feature-flutter y tests-flutter se crearán con la primera feature de pantallas con datos (el huerto).
- Las pantallas de referencia están en docs/pantallas/ (45 PNG de 2400 × 1080: las 21 pantallas de la sección 19 del GDD, con sus estados; nombre NN-pantalla[-estado].png, con NN = número de pantalla del GDD, p. ej. 05-hud.png).
- Guía de estilo: docs/guia-estilo.pdf · Tono y personajes: docs/tono-y-personajes.pdf · Escena de Blender (plantilla de render isométrico): tools/blender/escena_plantilla.blend, con querencia_render.py y LEEME.md.

## Comandos
- Instalar: `flutter pub get`
- Código generado (Drift y freezed): `dart run build_runner build --delete-conflicting-outputs`
- Análisis: `flutter analyze` · Formato: `dart format .`
- Tests: `flutter test` · Cobertura: `flutter test --coverage` (genera coverage/lcov.info; mínimo 80 % en domain y 60 % global)
- Ejecutar: `flutter run --flavor dev -t lib/main_dev.dart` (o `--flavor prod -t lib/main_prod.dart`) · Traducciones: `flutter gen-l10n`

## Convenciones
- Código, nombres y commits en inglés. Textos visibles solo en ARB (es, en).
- Archivos snake_case, clases PascalCase. Un Bloc por pantalla o panel, con eventos y estados explícitos.
- Reglas de juego (tiempos, precios, edades) en assets/data/*.json, nunca fijas en el código.
- Los textos de interfaz siguen docs/tono-y-personajes.pdf: botones de 14 caracteres como máximo, avisos de 28 y diálogos de 120.
- Mapas: todos los de zona se hacen en Tiled con orientación escalonada (staggered, eje y): son un rectángulo en pantalla, así la cámara y la zona transitable se ajustan sin perder superficie (un rombo isométrico obligaría a una zona transitable del 16 %). Tile de archivo 256 × 128 = 128 × 64 lógicos × 2; objetos y colisiones en la capa `objetos`/`colisiones`; la lógica va en el espacio isométrico en tiles. `mapa_prueba.tmx` (12 × 12) es isométrico y solo de prueba. flame_tiled no dibuja capas de objetos (son componentes propios); no se soportan tilesets externos (.tsx).
- Dependencias fijadas: drift y drift_dev 2.34.0 exactos (flutter_test 3.44.4 limita analyzer < 13), freezed 3.2.5 + freezed_annotation ^3.1.0 (los .freezed.dart se versionan como los .g.dart), flame_tiled ^3.1.2 (pubspec.lock en 3.1.2), tiled ^0.11.1, Flutter 3.44.4 en ci.yml (FLUTTER_VERSION). Sin sqlite3_flutter_libs (sqlite3 3.x ya empaqueta SQLite).

## Trampas conocidas
- docs/constitution.md: principios innegociables; si un cambio choca con uno, para y pregunta.
- Tests: los que arrancan la app (bootstrap/main_*) llaman a `mockPlatformChannel(tester)` (test/support) y van en `tester.runAsync` si usan assets o I/O; con la pantalla de carga usar `pump`, no `pumpAndSettle` (go_router redirige de forma asíncrona: un `pumpAndSettle` tras `pumpWidget`). Los Bloc de un testWidgets se crean DENTRO del test; un Bloc emite siempre el primer estado. Una prueba en rojo debe fallar por UNA causa. Para simular un fallo de base de datos, `drop table`.
- Drift/SQLite: SQLite ignora el DEFAULT de una INTEGER PRIMARY KEY omitida: quien escriba en session_state, app_preferences o dev_time_state pone `id = 1`.
- gen-l10n: ordena los parámetros por nombre (no por aparición): comprobar la firma generada; exige `flutter: generate: true`; los ARB son solo clave-valor, sin @metadatos.
- Android: tras cambiar dependencias nativas un build incremental puede dejar el APK sin libsqlite3.so (error de almacenamiento): borrar build/app/intermediates. `flutter build/run --profile` puede usar código antiguo por caché: borrar .dart_tool/flutter_build y build/app/intermediates. Con sabores, `flutter run` exige --flavor; el nombre del lanzador va en manifestPlaceholders["appName"] (AGP deshabilita resValue). Emulador: idioma `adb shell cmd locale set-app-locales <paquete> --locales en-US`, girar `adb shell wm user-rotation lock 1`/`free`; simular ausencias: leer `files/querencia.sqlite` con `adb exec-out run-as <paquete> cat`, editar last_played_at y devolverla con push a /data/local/tmp + `run-as cp`; el emulador no da latencias de SurfaceFlinger: medir fps con un addTimingsCallback temporal.
- iOS: `export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` antes de flutter build ios/xcodebuild; `flutter build ios --simulator` falla en este equipo (Xcode 27.2 + Flutter 3.44.4): `flutter build ios --config-only --simulator --flavor X -t lib/main_X.dart` y luego `xcodebuild -project ios/Runner.xcodeproj -scheme X -configuration Debug-X -destination 'platform=iOS Simulator,id=<UDID>' build` y `xcrun simctl install`. El Podfile mapea Debug/Release/Profile-dev|prod y fuerza IPHONEOS_DEPLOYMENT_TARGET 15.0 (pod install reescribe el pbxproj con comillas; los tests de test/platform lo toleran).
- Mapas escalonados: su borde es un zigzag de medio tile (en las filas pares y las impares); la cámara solo puede llegar a medio ancho/fila de tile del borde del dibujo o enseña el fondo. El validador exige la zona a `cameraMargin*Tiles` + medio ancho/fila de tile del borde; el margen vertical (1,5 tiles) es la altura del jugador de prueba.
- Flame: `DragUpdateEvent.canvasEndPosition` va un paso por delante del dedo (acumular `canvasDelta`); FlameGame ya tiene `world`, por eso el parámetro del mapa se llama `map`; los objetos de prueba y el arte provisional se generan con scripts no versionados (PNG con alfa 0-255, no 0-1).
- CI y ramas: main y develop protegidas (solo PR, también admin); el check `check` del CI es obligatorio y su paso de cobertura bloquea (domain < 80 % o global < 60 %); acciones por SHA; en CI GITHUB_STEP_SUMMARY ya existe; build-ios prod puede esperar ~10 min en la cola del runner macOS. Verifica el nombre de una acción o paquete con `gh api` antes de pedir aprobación.
- docs/pantallas.pdf pesa 153 MB, no se versiona (.gitignore; GitHub rechaza > 100 MB) y la herramienta Read no lo lee: usar los PNG de docs/pantallas/. Para volver a convertirlo no hay pdftoppm: script Swift con PDFKit (CGContext.drawPDFPage a 4×).
- Herramientas dev: probarlas a velocidad alta (un bug de ausencia simulada a ×1440 solo lo vio el reviewer).

## Forma de trabajar
- Ante cualquier ambigüedad, pregunta antes de escribir código.
- Cambios pequeños y enfocados en la tarea; nada de refactors no pedidos.
- Al terminar, resumen corto: qué cambió, cómo se ha verificado y qué queda.
- Commits con Conventional Commits (feat:, fix:, refactor:, test:, docs:, chore:).
- Git: Claude crea los commits, las PRs y los merges a develop (ramas feat/NNN-nombre). Nunca merge a main sin pedirlo.
- Antes de crear una rama feat/NNN-nombre: `git checkout develop && git pull origin develop`. Tras mergear una PR: volver a develop, hacer pull y borrar la rama local. Si una rama queda por detrás de develop, actualizarla (`git merge origin/develop`) antes de abrir la PR.

## Jira
- Solo trabajas en el proyecto QUER. Nunca toques otros proyectos.
- Lee la historia y sus subtareas antes de escribir una spec, y nombra sus claves en la spec.
- Al empezar /sdd-implement, mueve la historia a "En curso".
- Cuando la PR esté mergeada en develop, mueve la historia y sus subtareas a "Listo" y deja un comentario con el enlace a la PR.
- Nunca crees, borres ni cambies el texto de incidencias sin preguntarme.

## Límites
- ✅ Siempre: tests de lo que cambias · `flutter analyze` sin avisos · textos en ARB · tiempo inyectado · actualizar MEMORY.md al terminar cada tarea.
- ⚠️ Pregunta antes: añadir dependencias · cambiar el esquema de Drift · tocar core/ · cambiar reglas del GDD · crear o borrar incidencias en Jira.
- 🚫 Nunca: Cubit · lógica de negocio en widgets o en Flame · DateTime.now() fuera de core/time · subir secretos.

## Memoria
Lee @MEMORY.md al empezar y actualízalo al terminar cada tarea (máx. 40 líneas). Lo permanente pasa a CLAUDE.md. Nunca datos sensibles.

## Verificación
Un cambio está terminado cuando `flutter analyze` no da avisos, `flutter test` pasa, la spec se cumple y se ha probado en el emulador en horizontal.
