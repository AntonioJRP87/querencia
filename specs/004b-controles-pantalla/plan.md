# Plan 004b — Controles y cámara: juego y pantalla
Estado: aprobado (3 dic 2026). Spec: specs/004b-controles-pantalla/spec.md. Rama: feat/004b-controles-pantalla (tras mergear 004a). Sin código en esta fase.

Derivado del plan maestro specs/004-controles-camara/plan.md (aprobado el 3 dic 2026), que sigue siendo la referencia de entidades, lógica, decisiones, riesgos y tests. No se copia aquí para no tener dos versiones.

## Alcance
| Del plan maestro | Qué se hace en 004b |
|---|---|
| §1 | `mapa_grande.tmx` (escalonado, 48 × 36) con su arte provisional y las claves ARB (es, en) |
| §2.2 (parte) | `LoadControlsSetup` y `ControlsRepository(loadControlsRules, loadCameraRules)` |
| §4 | `features/controls/presentation`: `ControlsTestBloc` (eventos y estados), página, ruta, interruptor del lado y `TouchSurface` |
| §5 | `lib/game/controls` (`ControlsGame`, componentes, adaptador de cámara) y el suelo escalonado en `lib/game/map` |
| §6 | Ruta, registro en get_it y botón solo dev; test del grafo de `main_prod` y de capas |
| §7 | La parte que usa el juego (seguir la ruta, el perro, la cámara) con la lógica de 004a |
| §8 | Decisiones 4, 5, 10, 11 y 12 |

## Estado de partida
`develop` con 004a integrada: reglas, mapas escalonados en el dominio, casos de uso y servicios. Existen `MapGame`, `MapTestPage`, `register_map_test` y el test del grafo de `main_prod`.

## Tareas
Ocho: ver specs/004b-controles-pantalla/tasks.md.
