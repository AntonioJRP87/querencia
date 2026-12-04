# Plan 004a — Controles y cámara: dominio
Estado: aprobado (3 dic 2026). Spec: specs/004a-controles-dominio/spec.md. Rama: feat/004a-controles-dominio. Sin código en esta fase.

Derivado del plan maestro specs/004-controles-camara/plan.md (aprobado el 3 dic 2026), que sigue siendo la referencia de entidades, lógica, decisiones, riesgos y tests. No se copia aquí para no tener dos versiones.

## Alcance
Lo que el plan maestro llama dominio y datos, más las reglas y el cambio de la spec 003:
| Del plan maestro | Qué se hace en 004a |
|---|---|
| §1 (reglas) | `controls_rules.json`, `camera_rules.json`, `cameraMarginTiles` en `map_rules.json`, sus esquemas y `DesignCollection` a 11 archivos. El archivo `mapa_grande.tmx` y las claves ARB son de 004b |
| §2.1 | Cambios en `features/map/domain` (mapas escalonados, zona transitable, `bounds`, `blockedZones`, proyección con origen explícito, `CollisionResolver`, `MoveOnMap`, validador, `LoadMap`) |
| §2.2 | `features/controls/domain`: `TouchClassifier`, `JoystickModel`, `MovementMapper`, `NavigationGrid`, `Pathfinder`, `DestinationResolver`, `RouteFollower`, `FollowerPlanner`, `FindPath`. `LoadControlsSetup` y el repositorio de reglas son de 004b |
| §2.3 | `features/camera/domain`: `CameraRules`, `CameraView`, `CameraBounds`, `CameraFollow` |
| §3 | Fuentes de reglas de controles y de cámara; cambios del `MapDocumentParser` |
| §7.1 a §7.7 | Toda la lógica no trivial |
| §8 | Decisiones 1 a 9 |

## Estado de partida
`develop` con la spec 003 integrada y la spec 004 (maestra) con su spec y plan aprobados. Ninguna dependencia nueva.

## Cambios en código de 003 (autorizados por el usuario el 3 dic 2026)
Soporte de mapas escalonados y zona transitable, y `MapRules.cameraMarginTiles`. El mapa de 12 × 12 sigue siendo isométrico y debe seguir pasando todos sus tests.

## Tareas
Diez: ver specs/004a-controles-dominio/tasks.md.
