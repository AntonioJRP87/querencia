# CLAUDE.md — Querencia

Simulador de vida rural 2D (aspecto 3D, isométrico) para móvil: granja, huerto, animales con ciclo de vida completo y un perro compañero, en tiempo real. Un jugador, sin conexión, solo en horizontal. Diseño completo en docs/gdd.md.

## Stack y estructura
- Flutter + Flame (flame_tiled, flame_audio) · Android e iOS · sabores dev y prod.
- Estado: flutter_bloc (solo Bloc; tests con bloc_test y mocktail) · DI: get_it · Rutas: go_router · Datos: Drift · Errores: fpdart.
- lib/core/{di,router,l10n,errors,time,ui} · lib/features/<feature>/{domain,data,presentation} · lib/game/ (Flame) · assets/data/*.json (datos de diseño).
- Las pantallas de referencia están en docs/pantallas.pdf (45 páginas: las 21 pantallas de la sección 19 del GDD, con sus estados).
- Guía de estilo: docs/guia-estilo.pdf · Tono y personajes: docs/tono-y-personajes.pdf · Escena de Blender (plantilla de render isométrico): tools/blender/escena_plantilla.blend, con querencia_render.py y LEEME.md.

## Comandos
- Instalar: `flutter pub get`
- Código generado (Drift): `dart run build_runner build --delete-conflicting-outputs`
- Análisis: `flutter analyze` · Formato: `dart format .`
- Tests: `flutter test` · Cobertura: `flutter test --coverage` (genera coverage/lcov.info; mínimo 80 % en domain y 60 % global)
- Ejecutar: `flutter run --flavor dev -t lib/main_dev.dart` (o `--flavor prod -t lib/main_prod.dart`) · Traducciones: `flutter gen-l10n`

## Convenciones
- Código, nombres y commits en inglés. Textos visibles solo en ARB (es, en).
- Archivos snake_case, clases PascalCase. Un Bloc por pantalla o panel, con eventos y estados explícitos.
- Reglas de juego (tiempos, precios, edades) en assets/data/*.json, nunca fijas en el código.
- Los textos de interfaz siguen docs/tono-y-personajes.pdf: botones de 14 caracteres como máximo, avisos de 28 y diálogos de 120.

## Trampas conocidas
- docs/constitution.md (local): principios innegociables; si un cambio choca con uno, para y pregunta.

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
Lee @MEMORY.md al empezar y actualízalo al terminar cada tarea (máx. 50 líneas). Lo permanente pasa a CLAUDE.md. Nunca datos sensibles.

## Verificación
Un cambio está terminado cuando `flutter analyze` no da avisos, `flutter test` pasa, la spec se cumple y se ha probado en el emulador en horizontal.
