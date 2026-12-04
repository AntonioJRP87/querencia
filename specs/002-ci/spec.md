# Spec 002 — CI (integración continua)
Estado: implementada

## Contexto y objetivo
main y develop solo admiten cambios por pull request, pero hoy nada comprueba que el código esté sano antes de mergear. Se quiere una comprobación automática en cada PR que impida entrar código con avisos de análisis, mal formateado o con tests en rojo, y que informe de la cobertura sin bloquear todavía.

## Usuarios
- Desarrollador (Antonio) y Claude, que abren PRs contra develop y main.
- Futuros colaboradores del repositorio.

## Historias de usuario
- HU-1. Como desarrollador, quiero que cada PR se compruebe automáticamente para detectar errores antes de mergear.
- HU-2. Como desarrollador, quiero ver el porcentaje de cobertura en cada ejecución para vigilar su evolución antes de que sea obligatoria.
- HU-3. Como desarrollador, quiero que el CI use la misma versión de Flutter que mi máquina para que los resultados coincidan.

## Definiciones
- Comprobación (CI): ejecución automática en GitHub Actions de análisis, formato y tests.
- Versión fijada: la versión exacta de Flutter (canal stable) que usa el proyecto en local.

## Requisitos funcionales
- RF-1: CUANDO se abre o se actualiza una PR contra develop o main, EL SISTEMA ejecuta la comprobación.
- RF-2: CUANDO se hace push (merge) a develop o main, EL SISTEMA ejecuta la comprobación.
- RF-3: EL SISTEMA ejecuta `flutter analyze` y marca la comprobación como fallida si hay algún aviso.
- RF-4: EL SISTEMA ejecuta `dart format --set-exit-if-changed .` y marca la comprobación como fallida si algún archivo no está formateado.
- RF-5: EL SISTEMA ejecuta `flutter test --coverage` y marca la comprobación como fallida si algún test falla.
- RF-6: EL SISTEMA muestra en el resumen de la ejecución el porcentaje de líneas cubiertas (LH/LF de coverage/lcov.info), global y en lib/features/*/domain.
- RF-7: SI la cobertura está por debajo de 80 % en domain o de 60 % global, ENTONCES EL SISTEMA no marca la comprobación como fallida.
- RF-8: SI no existe código en lib/features/*/domain o no hay líneas medibles, ENTONCES EL SISTEMA muestra la cobertura de esa parte como "sin datos" y no falla.
- RF-9: EL SISTEMA publica coverage/lcov.info como artefacto de cada ejecución.
- RF-10: EL SISTEMA usa en todas las ejecuciones la versión fijada de Flutter, definida en un único lugar del repositorio.
- RF-11: EL SISTEMA no ejecuta la comprobación en pushes a ramas distintas de develop y main que no tengan una PR abierta.

## Requisitos no funcionales
- Una ejecución sobre el proyecto actual (sin features) termina en menos de 10 minutos.
- La comprobación reutiliza la caché de dependencias entre ejecuciones.
- No usa secretos ni servicios de terceros distintos de GitHub (principio 5 de la constitución).

## Casos límite
- Proyecto sin tests en el momento de la spec: `flutter test` no debe fallar por falta de tests si existe test/ con al menos uno (el actual widget_test.dart); si se borra el último test, se decide en la spec posterior.
- Dos pushes seguidos a la misma PR: la ejecución anterior se cancela para no gastar minutos.
- El proyecto aún no genera código (build_runner/Drift): el CI no lo ejecuta en esta spec.
- Fork o PR de un colaborador externo: el workflow corre sin secretos y debe seguir funcionando.

## Fuera de alcance
- Builds de Android/iOS, firma y despliegue o releases.
- Bloqueo por umbral de cobertura (solo se informa).
- Marcar el CI como check obligatorio en la protección de main y develop (hecho tras la spec, a petición del usuario).
- Ejecutar build_runner y gen-l10n en el CI.

## Criterios de finalización
- Una PR de prueba contra develop muestra la comprobación ejecutándose y pasando en verde.
- Una PR de prueba con un aviso de análisis, un archivo sin formatear o un test fallido muestra la comprobación en rojo (una prueba por causa).
- El resumen de la ejecución muestra el porcentaje de cobertura; los artefactos incluyen lcov.info.
- `flutter analyze` y `flutter test` pasan en local.

## Dudas abiertas
Ninguna. Resueltas por el usuario: Flutter fijado en 3.44.4 (stable) y RF-11 confirmado.
