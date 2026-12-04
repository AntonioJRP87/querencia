# Tareas 005a — Botón de acción: datos, mapa y dominio
Estado: aprobado (4 dic 2026). Spec: specs/005a-boton-dominio/spec.md · Plan: specs/005a-boton-dominio/plan.md (y el maestro specs/005-boton-accion/plan.md) · Rama: feat/005a-boton-dominio.

Cada tarea: tests primero (en rojo), después el código; `flutter test` en verde, `flutter analyze` sin avisos, `dart format`, un commit con Conventional Commits en inglés y parar. Las marcadas [DEV] necesitan un comando que ejecuta el desarrollador.

- [x] **T1. Reglas de la acción (datos).** `assets/data/action_rules.json` y su esquema, `DesignCollection.actionRules`, `ActionRules` y `ActionDefinition`, `ActionRulesSource` con su validación y `loadActionRules()` en `ControlsRepository` y su implementación, más el helper de tests `readActionRules()`. RF-10, RF-30 [DEV: `dart run build_runner build --delete-conflicting-outputs`]
  - Hecho cuando: los tests de la fuente y del repositorio pasan con el JSON real del disco y con cada fallo (archivo ausente, JSON mal formado, cada valor inválido —alcance ≤ 0, cono fuera de 1–360°, margen < 0, acción sin `id`, `objectName` o `textKey`, `objectName` repetido, `holeDp` menor que `buttonDp`—, una fuente que explota); los tests de `design_data` que cuentan colecciones cuentan 12.

- [x] **T2. Huella en `MapObject` y en el parser.** `MapObject.footprint` (polígono de `colisiones`, opcional) y `MapDocumentParser` que lo enlaza por nombre y por origen (x, y) del archivo. RF-1 (huella), RF-27 [DEV: `build_runner`]
  - Hecho cuando: un test del parser da huella a la casa y a los árboles de `mapa_grande.tmx` y ninguna a un objeto sin colisión; el mapa de 12 × 12 sigue cargando igual y sus tests de 003 pasan sin cambios.

- [x] **T3. La seta en el mapa grande.** `assets/tiles/seta.png` provisional (PNG con alfa 0-255, con un script no versionado), un tile nuevo en el tileset `objetos` de `mapa_grande.tmx` (sin tileset externo) y el objeto `seta` en la capa `objetos`, sin forma en `colisiones`, cerca de la casa. RF-27
  - Hecho cuando: el test de CI del mapa grande pasa (válido sin avisos), y comprueba que la seta está dentro de la zona transitable, fuera de las zonas bloqueadas, sin colisión y alcanzable desde el inicio con `FindPath`; la comprobación en Tiled no es posible (ordenador corporativo sin Tiled): la sustituyen los tests de CI (el parser `tiled` y `flame_tiled` cargan el archivo y la imagen en los tests del juego) y la comprobación en el móvil físico conectado en T15 de 005b (la seta se ve a la derecha del inicio).

- [x] **T4. Objetivo: huella y buscador.** `Footprint` (polígono y círculo con su punto más cercano), `ActionCandidate`, `TargetState`, `ActionTarget` y `ActionTargetFinder` según §7.4 del plan. RF-1, RF-2, RF-3, RF-4 [DEV: `build_runner`]
  - Hecho cuando: los tests del dominio cubren alcance 1,5 y 2 exactos y justo fuera, ángulo de 45° exacto y de 45,1°, distancia 0 con la mirada contraria, árbol sin acción, empate de 0,05 (gana el más bajo en pantalla) y de 0,06, margen de 0,25 exacto y mayor, cambio hacia y desde «ninguno», intervalo de 149 y 150 ms y candidatos vacíos.

- [ ] **T5. Caso de uso `FindActionTarget`.** Envuelve el buscador, recibe el tiempo del fotograma como parámetro y devuelve `Either<Failure, ActionTargetResult>`. RF-1, RF-3, RF-5 (resultado único para botón y contorno)
  - Hecho cuando: los tests comprueban el éxito, el vacío (sin candidatos → sin objetivo) y el error (punto con NaN o infinito → `InvalidPositionFailure`), y que el estado vuelve en el resultado.

- [ ] **T6. Mirada y hueco.** `FacingModel` (inicial «abajo en la pantalla» desde la proyección, desplazamiento real, zona muerta del 10 % solo para la mirada, giro hacia un objeto al llegar) y `ActionZone` (hueco de 96 × 96 dp a cada lado, dentro de la zona segura, bordes incluidos). RF-6, RF-7, RF-8, RF-9, RF-11, RF-12, RF-22
  - Hecho cuando: los tests cubren mirada inicial, muro (sin avance), inclinación < 10 %, ruta cancelada y sin tramo, giro hacia la huella al llegar y distancia 0; y el hueco a izquierda y derecha, en el borde exacto, con otro tamaño de lienzo y dentro de la zona segura.

- [ ] **T7. Modelo del botón.** `ActionButtonModel` (primer dedo manda, segundo ignorado, entrar deslizando no pulsa, salir descarta, mantenido = una acción al soltar, cancelar sin registro) y `ActionPressed`. RF-16, RF-17, RF-19, RF-20
  - Hecho cuando: los tests pasan los siete casos anteriores con `ActionZone` y comprueban que la acción se captura al apoyar y se emite al levantar dentro del hueco.

- [ ] **T8. `TouchClassifier` y `TouchEvent` (cambio de la 004).** `down` recibe `inHole`; nuevos `interfaceDown`, `interfaceMoved` e `interfaceUp`; los dedos de interfaz no cuentan como el único dedo de suelo. RF-19, RF-20 y RF-5, RF-18, RF-40 de la 004 [DEV: `build_runner`]
  - Hecho cuando: los tests de la 004 del clasificador siguen en verde y los nuevos comprueban apoyar, mantener, arrastrar y toque corto en el hueco (ni ruta ni joystick, con o sin dedo en el joystick), un segundo dedo en el hueco con el joystick activo, un dedo que sale del hueco, un dedo de suelo que entra y `cancel`.

- [ ] **T9. Textos y su validación.** Claves ARB es/en (`actionEnter`, `actionPickUp`, `actionPet`, `actionUse`), `ActionTextCatalog`, `ValidateActionTexts` y `L10nActionTextCatalog`. RF-21, RF-30 [DEV: `flutter gen-l10n`]
  - Hecho cuando: los tests de `ValidateActionTexts` (con un doble de mocktail del catálogo) cubren éxito, clave ausente en es o en en, texto vacío o de 15 caracteres, y el caso vacío; un test lee los dos ARB reales y comprueba las cuatro claves con 14 caracteres como máximo y las mismas claves en los dos idiomas.
