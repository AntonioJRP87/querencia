# Plan 002 — CI
Estado: aprobado. Spec: specs/002-ci/spec.md (aprobada). Sin código Dart: no hay Bloc, entidades ni casos de uso, ni cambios en domain, data, presentation o lib/game.

## Estado de partida (comprobado en local)
`flutter analyze` sin avisos, `dart format --set-exit-if-changed .` sin cambios y `flutter test --coverage` en verde (1 test, genera lcov.info). La primera ejecución del CI debería salir en verde.

## Archivos
| Archivo | Responsabilidad | RF |
|---|---|---|
| `.github/workflows/ci.yml` | Workflow único, un job `check` en ubuntu-latest | RF-1 a RF-11 |
| `tool/coverage_summary.sh` | Lee coverage/lcov.info y escribe el resumen de cobertura (global y domain) en `$GITHUB_STEP_SUMMARY`; nunca devuelve error por el umbral | RF-6, RF-7, RF-8 |

No se tocan pubspec.yaml, core/, DI, Drift, ARB ni assets.

## Workflow (ci.yml)
- **Disparadores (RF-1, RF-2, RF-11):** `pull_request` con `branches: [develop, main]` y `push` con `branches: [develop, main]`. Sin trigger para otras ramas.
- **Concurrencia:** `group: ci-${{ github.workflow }}-${{ github.ref }}`, `cancel-in-progress: true` (caso límite de dos pushes seguidos).
- **Permisos:** `contents: read` (mínimo; sin secretos, vale para forks).
- **Versión de Flutter (RF-10):** variable `FLUTTER_VERSION: 3.44.4` en el `env` del workflow; es el único sitio donde aparece.
- **Pasos del job, en orden:**
  1. `actions/checkout`.
  2. Instalar Flutter 3.44.4, canal stable, con caché de SDK y pub (requisito no funcional de caché).
  3. `flutter pub get`.
  4. `dart format --set-exit-if-changed .` (RF-4).
  5. `flutter analyze` (RF-3; con avisos devuelve código distinto de 0 por defecto, incluidos infos).
  6. `flutter test --coverage` (RF-5).
  7. `tool/coverage_summary.sh` (con `if: always()` tras los tests para mostrar la cobertura aunque falle algo, solo si existe lcov.info).
  8. `actions/upload-artifact` de `coverage/lcov.info` (RF-9), con `if: always()` y `if-no-files-found: ignore`.
- `timeout-minutes: 10` para cumplir el requisito de duración.
- Las acciones se fijan por commit SHA completo (con el tag en comentario), obtenido con `gh api` al implementar.

## Lógica de tool/coverage_summary.sh (pseudocódigo)
```
entrada: coverage/lcov.info (si no existe → "sin datos", exit 0)
por cada bloque SF..end_of_record: sumar LF y LH
global  = suma de todos los bloques
domain  = suma de bloques cuyo SF coincide con lib/features/*/domain/*
para cada grupo:
  si LF == 0 → "sin datos"           (RF-8)
  si no     → LH/LF*100 con 1 decimal
escribir tabla en $GITHUB_STEP_SUMMARY (o en stdout si no está definida)
indicar objetivo (80 % domain, 60 % global) y si está por debajo, solo como texto (RF-7)
exit 0 siempre
```
Se implementa en shell + awk, sin dependencias nuevas.

## Decisiones (con alternativa descartada)
1. **Versión en una variable de entorno del workflow.** Descartado: `environment.flutter` en pubspec.yaml (toca pubspec y es un rango, no una versión exacta) y un `.fvmrc` (obliga a FVM).
2. **Cobertura con awk propio.** Descartado: acciones de terceros o la herramienta lcov (instalar paquetes, más lento y más dependencias) y servicios como Codecov (datos fuera de GitHub, principio 5).
3. **Un solo job.** Los pasos son rápidos y comparten el `pub get`; descartado separar en tres jobs (más minutos y más caché).
4. **No marcar el CI como obligatorio aún.** Descartado hacerlo en la misma PR: GitHub solo deja elegir checks que ya han corrido (queda fuera de alcance por spec).

## Decisión aprobada (principios 1 y 5)
Opción A: instalar Flutter con la acción de terceros **subosito/flutter-action**, fijada por commit SHA. Aprobada por el usuario. `actions/checkout` y `actions/upload-artifact` son de GitHub.

## Estrategia de tests
Sin código Dart nuevo no hay tests de unidad ni de Bloc (no aplican mocktail ni bloc_test). Verificación:
- `tool/coverage_summary.sh` con tres lcov de ejemplo: con líneas de domain, solo con líneas fuera de domain (domain = "sin datos") y archivo ausente o vacío. Se comprueba la salida y el código 0.
- `flutter analyze`, `dart format --set-exit-if-changed .` y `flutter test` en local (hecho en la línea base).
- Validación real de los criterios de finalización: una PR de prueba contra develop en verde y tres PRs de prueba que fallen (aviso de análisis, archivo sin formatear, test fallido). Las ramas de prueba se cierran sin mergear y se borran.
- No se puede probar en el emulador: no hay cambios de interfaz.

## Cobertura de RF
RF-1, RF-2, RF-11 → disparadores · RF-3, RF-4, RF-5 → pasos 4 a 6 · RF-6, RF-7, RF-8 → coverage_summary.sh · RF-9 → paso 8 · RF-10 → variable FLUTTER_VERSION.
Casos límite: concurrencia, forks y proyecto sin features están cubiertos arriba. Si se borra el último test, queda para una spec posterior.
