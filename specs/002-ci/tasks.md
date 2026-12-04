# Tareas 002 — CI
Rama: `feat/002-ci` (desde develop). Un commit por tarea, Conventional Commits en inglés. Ninguna tarea es [DEV]: no hay comandos que ejecutar el desarrollador ni dependencias nuevas en pubspec.

- [x] **T1. Crear la rama y el script de cobertura.** Crear `feat/002-ci` desde develop y `tool/coverage_summary.sh` (shell + awk) según el pseudocódigo del plan. RF-6, RF-7, RF-8
  - Hecho cuando: ejecutado con el `coverage/lcov.info` real muestra la tabla global y domain ("sin datos" en domain) y sale con código 0.

- [x] **T2. Probar el script con casos de ejemplo.** Tres lcov en el scratchpad (no en el repo): con líneas en domain, solo fuera de domain y archivo ausente o vacío. RF-7, RF-8
  - Hecho cuando: las tres salidas son las esperadas (porcentaje con 1 decimal, "sin datos", aviso de objetivo solo como texto) y las tres terminan con código 0, incluso por debajo de 80 % / 60 %.

- [x] **T3. Obtener los SHA de las acciones.** Con `gh api` resolver el commit SHA del tag estable de `actions/checkout`, `actions/upload-artifact` y `subosa/flutter-action`. RF-10
  - Hecho cuando: los tres SHA están anotados (con su tag) para usarlos en T4.

- [x] **T4. Escribir el workflow `.github/workflows/ci.yml`.** Disparadores, concurrencia, permisos, `FLUTTER_VERSION: 3.44.4`, `timeout-minutes: 10` y los 8 pasos del plan. RF-1, RF-2, RF-3, RF-4, RF-5, RF-6, RF-9, RF-10, RF-11
  - Hecho cuando: el YAML es válido (comprobado con un parser YAML), `FLUTTER_VERSION` aparece una sola vez y las acciones usan SHA completos.

- [x] **T5. Verificar en local.** `flutter analyze`, `dart format --set-exit-if-changed .` y `flutter test --coverage`, más la ejecución de `tool/coverage_summary.sh` sobre el resultado. RF-3, RF-4, RF-5, RF-6
  - Hecho cuando: analyze sin avisos, formato sin cambios, tests en verde y resumen correcto.

- [x] **T6. Abrir la PR del CI contra develop (sin mergear).** Push de `feat/002-ci` y PR contra develop con el workflow y el script. RF-1
  - Hecho cuando: la PR existe, el CI corre solo (por la PR) y termina en verde, con resumen de cobertura visible y `lcov.info` como artefacto. Se avisa al usuario y se PARA: no se mergea.

- [x] **T7. Prueba en rojo: aviso de análisis.** Rama de prueba desde `feat/002-ci` con un aviso de análisis introducido a propósito; PR de prueba contra `feat/002-ci` o develop. RF-3
  - Hecho cuando: el CI falla en el paso analyze. La PR se cierra sin mergear y la rama se borra.

- [x] **T8. Prueba en rojo: formato.** Igual con un archivo sin formatear. RF-4
  - Hecho cuando: el CI falla en el paso de formato. PR cerrada sin mergear y rama borrada.

- [x] **T9. Prueba en rojo: test fallido.** Igual con un test que falle. RF-5
  - Hecho cuando: el CI falla en el paso de tests y, aun así, el resumen de cobertura se muestra. PR cerrada sin mergear y rama borrada.

- [x] **T10. Validación y cierre.** Recorrer la spec RF por RF con las evidencias de T1 a T9 y actualizar MEMORY.md (CI creado; falta marcarlo como check obligatorio y activar el umbral de cobertura tras la primera feature). RF-1 a RF-11
  - Hecho cuando: cada RF tiene su evidencia, el reviewer da `VEREDICTO: APROBADO` y la spec 002 pasa a `Estado: implementada` tras el merge que apruebe el usuario.

## Notas
- Las pruebas de T7 a T9 se hacen sobre ramas desechables y nunca se mergean. Son ramas de prueba del CI y se borran al terminar.
- T6 es el punto de parada: la PR real del CI se mergea solo con tu visto bueno.
- 10 tareas, dentro del máximo.
