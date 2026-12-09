# Tareas 008a — Velocidades, datos y dominio
Hija de specs/008-integracion-prueba-vertical (spec y plan aprobados 9 dic 2026). Plan: secciones A, B y C. Rama: feat/008a-integracion-datos-dominio.
Jira: QUER-152 (En curso al empezar). Sin tocar lib/game.

- [x] **T1. Velocidades nuevas en los datos y los tests.** RF-13
  - Hecho cuando: `controls_rules.json` da 1,6 / 3,5 / 4; `design-data.md` y las líneas del plan 004 lo dicen; los tests de controles que fijaban 3/5/6 pasan con los valores nuevos (o leen el JSON); `flutter test` y `flutter analyze` limpios.
- [x] **T2. CI: filtro de rutas y comprobación de prod.** RF-13, RF-21
  - Hecho cuando: `sprites-export-vertical.yml` se dispara con cambios en `controls_rules.json` (test del trigger); el job de compilación de prod falla si el paquete contiene `assets/sprites/` (probado en la PR). Toca `ci.yml`: avisar antes.
- [x] **T3. Datos de diseño del arte y de la escena.** RF-5, 7, 9, 10, 11, 12, 18, 19
  - Hecho cuando: `animal_art.json`, `world_scenes.json` y sus esquemas existen y pasan `design_data_files_test`; las entidades `AnimalRules`, `HenWanderRules`, `AnimalArt` (con velocidades nominales) y `AnimalFacing` tienen tests de lectura y de valores erróneos.
- [x] **T4. `DirectionSelector`.** RF-4
  - Hecho cuando: tests de los 8 sectores de 45°, histéresis de 10°, parado conserva la última dirección y giro de 180°.
- [x] **T5. `AnimationSelector` y `FrameClock`.** RF-5, 6, 10, 11
  - Hecho cuando: tests de umbral 0,1 tiles/s, punto medio caminar/correr, gallina sin correr, velocidad de reproducción acotada a 0,8-1,2, 12 fps en bucle y pausa sin avance.
- [x] **T6. `HenBrain`.** RF-18, 19, 6
  - Hecho cuando: tests con `Random` fijo de reposo 2-6 s, paseo ≤ 3 tiles a punto libre visible en línea recta, comer 1-3 s, probabilidades 50/30/20, ≤ 1 recálculo cada 2 s, sin solape y reinicio de temporizadores.
- [x] **T7. `ScenePlacement` y `AnimalDepth`.** RF-8, 17, 19
  - Hecho cuando: tests de aparición determinista en celdas libres (0-29, sin sitio suficiente = las que caben y aviso) y del orden de profundidad con desempate por x y luego id.
- [x] **T8. Carga del arte: fuente, repositorio y `LoadAnimalArt`.** RF-3, 20, 22
  - Hecho cuando: tests con `FakeAssetBundle` y mocktail para JSON bueno, ausente, formato distinto de «1», falta de atlas y modelo no declarado (el error lleva el nombre del modelo); registro en `register_animal_art.dart`.
- [x] **T9. `LoadWorldScene` y registro DI.** RF-17, 19
  - Hecho cuando: caso de uso con tests de datos válidos y erróneos (error de configuración, no pantalla en blanco); `register_world_scene.dart` y los registros del arte en `get_it` con test.
- [x] **T10. Arte versionado: script de sincronización y comprobación de zancada.** RF-1, 12, 15, 21
  - Hecho cuando: `tools/sync_sprites.sh` baja los artefactos de la última ejecución verde, copia a `assets/sprites/<modelo>/` y escribe `PROVENANCE.md`; `assets/sprites/` solo en el sabor dev del pubspec; el arte actual de perro y gallina está commiteado; un test lee los JSON reales y comprueba la zancada ±10 %.
  - Nota (T10 hecha): la zancada no se puede leer del JSON de la exportación (solo trae rectángulos, desplazamientos y pivotes), así que el test de zancada ±10 % del plan no se hizo en Dart. La zancada la comprueba el CI de la herramienta (`stride_check` lee `controls_rules.json`, y el filtro de la T2 relanza la exportación al cambiar las velocidades). Para detectar arte viejo, `PROVENANCE.md` anota las velocidades del juego con las que se exportó: el perro versionado es de 3/5/6 y la 008c lo sustituye. En su lugar hay tests del arte real: carga completa con `LoadAnimalArt`, 8 direcciones, tamaños de los PNG, fotogramas dentro del atlas y pubspec solo-dev.
