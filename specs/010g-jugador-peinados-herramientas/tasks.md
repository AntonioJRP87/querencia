# Tareas 010g — Jugador por capas: peinados, herramientas y cierre del catálogo
Estado: aprobado (25 dic 2026; el dueño del producto delega las decisiones en Claude: diseño tal cual, brazo opción a, T7 en trozos si hace falta, versionado opción c con release)

Hija de specs/jugador/ (spec y plan aprobados el 12 dic 2026; orden: 010d → 010e → 010f → **010g** → 010c). Los RF, RNF y D-n son los de la maestra y no se copian aquí.

**Qué cubre del plan:**
- apartado 3.1: los 8 peinados (`Hair_<id>`) en las 2 siluetas = 16 capas de pelo, con las 18 animaciones y 8 direcciones, y las 8 herramientas (`Tool_<id>`, comunes a las dos siluetas), cada una solo con las animaciones que la usan;
- RF-5, RF-6 (el pelo en grises, la herramienta con su color final), RF-7, RF-8, RF-9, RF-11, RF-12 (lámina de peinados con los 6 colores de pelo y GIF), RF-13 (profundidad por fotograma: el pelo y la herramienta pasan por delante y por detrás del cuerpo), RF-14 (rampa del color de pelo), RF-15 (los 2 aspectos de referencia que faltan) y RNF-3, RNF-4, RNF-6;
- el versionado del arte en `assets/player` (D-2), con la comprobación de prod de `ci.yml`, y las mediciones finales de tamaño y tiempo.

**Qué NO cubre:** el juego, el shader, el horneado y los menús de depuración (010c); el reparto en paquetes de activos (otra spec, decidido en la puerta del piloto); la pantalla Crear personaje (QUER-46); los niveles reforzado y maestro de las herramientas (QUER-47).

**Rama:** feat/010g-jugador-peinados-herramientas (desde develop). **Jira:** QUER-45 sigue En curso (182-184 sin mover; QUER-184 es de la 010c).

**Punto de partida:** hoy solo existen el peinado `short` en la silueta 1 (`hair/short.py`, un casquete de 2400 hebras con semilla 1301, constantes en `layout.py`: `HAIR_COLLECTION`, `HAIR_PARTS`, `HAIR_FUR`, `HAIR_BONES`) y la azada (`tools/hoe.py`, `HOE_PARTS`, `TOOL_BONES` a `hand_r`). La ropa ya tiene el patrón que hay que copiar: un módulo por conjunto, registrado en `OUTFIT_MODULES`, con `outfit_of(id, silueta)` y `build_all` (010f). Los ids están en `assets/data/player_catalog.json`: peinados `short, buzz, bob, long, ponytail, bun, curly, braid`; herramientas `hoe, spade, watering-can, sickle, bucket, shears, brush, basket`. Animaciones con herramienta: cavar (azada y pala), regar (regadera), cosechar (hoz), recoger (cesta), ordeñar (cubo), esquilar (tijeras) y cepillar (cepillo). Los gestos de 010e dejan la mano derecha en la posición de agarre (`poses.GRIP`).

**Límites:**
- Sin dependencias ni acciones nuevas. No toca `lib/` (salvo el pubspec en T9, ya hecho en 010d) ni `core/`. No cambia `player_catalog.json`.
- **Rondas de arte (RNF-6):** se han gastado 2 de 3 (010e ronda 1, 010f ronda 2). La 010g usa la **ronda 3 = aprobación final del catálogo** (T8). No hay otra: si el usuario pide retoques, se hacen y se vuelve a enseñar dentro de esa misma ronda (RF-11: solo se vuelven a producir las capas tocadas).
- El pelo es rígido (como el cuerpo y la ropa): sigue al hueso `head`; el pelo largo (`long`, `ponytail`, `braid`) puede llevar una pieza más que sigue al hueso `body` para no atravesar los hombros, sin simulación. Las hebras son partículas `HAIR` sobre las piezas, con semilla fija, como `short`.
- Colores finales: el pelo se produce en grises (la rampa del color de pelo lo tiñe en el juego); las herramientas en color final, nunca negro ni blanco puro, con tono oscuro al menos 22 niveles de luminancia bajo el claro (el quitaruido aplana el grano fino y falla `flat_blocks`; lo resuelve `cloth.with_gap`).
- Nadie tiene Blender en local: lo que dependa de Blender se comprueba en el CI de la PR.
- **Regla de trabajo (acordada el 25 dic 2026):** medir en local todo lo medible antes de empujar; empujar a la PR lo mínimo; **no relanzar la exportación completa** (T7) por un fallo suelto: si algo falla, se mide con los artefactos en local, se corrige y se relanza solo lo tocado o se para y se pregunta. Cada push a la PR relanza el workflow «Sprites export - player»; se cancela si no hace falta.
- Si un peinado o una herramienta saca el dibujo del recuadro, el export falla con `render.box_clipped`: se sube `render.box_margin_px` o se recorta la pieza.

**Diseño propuesto** (a aprobar con las tareas; el aspecto es decisión del dueño del producto). Peinados en grises, herramientas en color final, ambos legibles a la escala del juego:

| Id | Peinado | Cómo se hace |
|---|---|---|
| short | corto con raya (ya hecho en s1; se añade s2) | casquete, 2400 hebras |
| buzz | rapado | casquete muy fino, hebras de 0,01 tiles |
| bob | media melena a la altura de la mandíbula | casquete + faldón que sigue a `head` |
| long | melena hasta media espalda | casquete + cortina que sigue a `head` y mechón sobre `body` |
| ponytail | coleta alta | casquete + cola que sigue a `head` |
| bun | moño alto | casquete + esfera de hebras |
| curly | rizado voluminoso | casquete grande con hebras rizadas |
| braid | trenza larga por la espalda | casquete + trenza en 3 segmentos que sigue a `head` y `body` |

| Id | Herramienta | Mide (tiles) | Color |
|---|---|---|---|
| hoe | azada (ya hecha) | 1,1 de mango | madera, hierro |
| spade | pala | 1,0 de mango, hoja plana | madera, hierro |
| watering-can | regadera | 0,35 de cuerpo, pitorro | metal azul grisáceo |
| sickle | hoz | 0,5, hoja curva | madera, hierro |
| bucket | cubo | 0,3 de alto, asa | cinc, madera |
| shears | tijeras de esquilar | 0,3 | hierro, rojo apagado |
| brush | cepillo | 0,25 | madera, cerdas crudas |
| basket | cesta | 0,3 de alto, asa | mimbre |

## Tareas

- [x] **T1. Peinados y herramientas como módulos, en las dos siluetas.** RF-5, RF-6, RF-11
  - Hecho cuando:
    - `hair/__init__.py` y `tools/__init__.py` registran cada pieza (`HAIR_MODULES`, `TOOL_MODULES`) como hace `OUTFIT_MODULES`, con `hair_of(id, silueta)` y `tool_of(id)`; los datos (piezas, hebras, huesos) son Python puro con tests de pytest; `short` pasa a su módulo con los mismos números y se añade en s2 (cráneo de s2); `hoe` pasa a su módulo sin cambiar sus números;
    - `build.py` construye en cada silueta sus peinados y, en la primera, todas las herramientas; `layout.py` pierde las constantes sueltas del piloto (`HAIR_PARTS`, `HOE_PARTS`…) y los tests que las usaban pasan a los módulos;
    - `player_checks` y `player_manifest` ya piden las colecciones por id; el plan (`player_plan`) sigue exportando solo la capa que cambia más cuerpo y rasgos de su silueta;
    - pytest verde y cobertura 100 %.
  - Nota (25 dic 2026): hecho. `hair/hairstyle.py` (`Hair`, `in_scene`, grises `HAIR_LIGHT/DARK`) y `tools/tool.py` (`Tool`, `WOOD`/`IRON`/`ALT`, colección `Tool_<id>` con guiones como guiones bajos para coincidir con `player_index.collection_name`: `Tool_watering_can`); `short.py` y `hoe.py` son datos puros con `make(cloth)`; `hair/scene.py` y `tools/scene.py` construyen en Blender; `layout.hair_of(id, silueta)`, `layout.tool_of(id)`, `HAIR_MODULES`, `TOOL_MODULES`. Los objetos de Blender se llaman `<id>_<pieza>` (`short_Scalp`): las hebras, semillas y números no cambian y el test de la silueta 1 (hash) sigue pasando. `short` se construye ya en s2; `player_checks` pide las colecciones de todos los peinados en ambas siluetas y las herramientas solo en la primera, y las hebras esperadas salen de `hair_of`. El job `scene` de Blender se verá en el CI de la PR (T6). 2151 tests, cobertura 100 %.
- [x] **T2. Peinados sencillos: buzz, bob y curly.** RF-5, RF-6, RF-7, RF-8, RF-13
  - Hecho cuando:
    - cada peinado es un módulo de datos puros con su semilla propia (1302 en adelante, sin repetir las de la ropa ni el perro) y su número de hebras, con tests de forma (las piezas cubren la coronilla y la nuca, dejan libre la cara y los rasgos, no pasan del tamaño máximo por silueta);
    - el pelo no baja de la coronilla más que lo previsto (medido sobre las piezas, no a ojo: `model_measure.hair_coverage`, solo cráneo y las piezas propias);
    - el job `scene` los construye en las 2 siluetas y pasa `same_geometry`, `same_fur` y `same_materials`.
  - Nota (25 dic 2026): hecho. `hair/{buzz,bob,curly}.py` (semillas 1302, 1303-1304 y 1305; buzz 1800 hebras de 0,012; bob = casquete + `BobSkirt` que sigue a `head`, con su frente 0,04 tiles detrás de la cara y su borde inferior sobre los hombros; curly 4200 hebras de 0,07 con `Hair.strand` —grosor, agrupación y rizo de `common.fur.add_hair`—). `model_measure.hair_fit_check` (coronilla, nuca y cara libre: ninguna pieza más de 0,002 por delante del plano de la cara) y `hair_height_check` (≤ 2,25 tiles con la hebra más larga; `player_checks` las usará en T5). Medido: altura con peinado short 2,06, buzz 2,02, bob 2,07, curly 2,12; hueco delante de la cara 0,004-0,015; igual en s1 y s2. Solo geometría: que las hebras no tapen la cara y el aspecto del rizo se ve en el CI (T6). 2193 tests, cobertura 100 %.
- [x] **T3. Peinados largos: long, ponytail, bun y braid.** RF-5, RF-6, RF-7, RF-8, RF-13
  - Hecho cuando:
    - los 4 módulos están hechos con el mismo criterio que T2; `long`, `ponytail` y `braid` reparten sus piezas entre `head` y `body` (la cola y la trenza no atraviesan los hombros ni la espalda al girar la cabeza en `idle`, `walk` y `sleep`: se mide la distancia mínima a las piezas del cuerpo en esas animaciones);
    - en `sleep` (tumbado boca arriba) el pelo largo no atraviesa el suelo (`floor_check` de la 010f, por fotograma) y el recuadro de render los contiene sin recorte: `ci/box_checks.py` con estos peinados dentro de `ci/box_cases.py` en las 2 siluetas (la 010f lo dejó pendiente);
    - si el recuadro los corta, se sube `render.box_margin_px` o se acorta la pieza, y se anota cuál.
  - Nota (25 dic 2026): hecho. `hair/{long,ponytail,bun,braid}.py` (semillas 1306-1316): `long` = casquete + `LongNape` (sigue a `head`) + `LongBack` (sigue a `body`, detrás del torso y entre los brazos); `ponytail` = casquete + `Tail` colgando de la nuca sobre los hombros; `bun` = casquete + moño sobre la coronilla; `braid` = casquete + 3 segmentos (el primero en `head`, los otros dos en `body`; los segmentos se tocan). Los 8 peinados del catálogo están registrados. Tests de geometría: toda pieza de `head` queda por encima de los hombros (≥ techo del torso − 0,03) y toda pieza de `body` queda detrás del torso y dentro de los brazos; coronilla, nuca y cara libre OK en las dos siluetas. `ci/box_cases.py` añade `long`, `ponytail` y `braid` en s1 y s2 con `walk`, `run`, `sleep` y `celebrate` (6 casos nuevos; `box_checks` los pasará en el CI de T6: si cortan el recuadro se sube `render.box_margin_px` o se acorta la pieza). **Sin medir todavía en Blender:** la distancia a las piezas del cuerpo por animación (`idle`, `walk`, `sleep`) y el suelo con el pelo largo tumbado se comprueban en el job `scene` (T5/T6). 2269 tests, cobertura 100 %.
- [x] **T4. Herramientas: spade, watering-can, sickle, bucket, shears, brush y basket.** RF-5, RF-6, RF-7, RF-8, RF-13
  - Hecho cuando:
    - cada herramienta es un módulo de datos puros con sus piezas y colores (con `with_gap`), sujeta a `hand_r` en el punto de agarre `poses.GRIP`, y de las dimensiones de la tabla (±15 %);
    - el job `scene` comprueba por animación que la herramienta de esa animación queda en la mano derecha (distancia entre `hand_r` y el agarre de la pieza ≤ 0,03 tiles en cada fotograma) y que ninguna herramienta se sale del lienzo de 1024 en las 8 direcciones (el margen de RF-8; las largas, azada y pala, son el caso límite: `box_cases.py` las incluye);
    - cada herramienta tiene en el manifiesto solo las animaciones del catálogo que la usan (`dig`: hoe y spade; `water`; `harvest`; `gather`; `milk`; `shear`; `brush`).
  - Nota (26 dic 2026): hecho. `tools/{spade,watering_can,sickle,bucket,shears,brush,basket}.py` con piezas de cilindros y elipsoides pegadas a `hand_r` (las 8 herramientas del catálogo registradas en `TOOL_MODULES`); colores nuevos con su tono oscuro (`BLUE_METAL`, `ZINC`, `RED`, `BRISTLE`, `WICKER`; `with_gap` en `layout`; la madera y el hierro de la azada conservan sus tonos). Medidas (±15 % de la tabla): mango de la azada 1,1 y de la pala 0,9; hoz 0,51 de diagonal; cuerpo del cubo 0,28; tijeras 0,28; cepillo 0,22; cesta 0,32 de alto; cuerpo de la regadera 0,2 (la tabla decía «0,35 de cuerpo»: queda en 0,17-0,3 y 0,46 de largo con el pitorro). La mano está dentro de alguna pieza de cada herramienta (±0,03). `ci/player_checks.py` añade `tool_<id>_grip` (el centro de la caja de la herramienta, en el sistema del hueso `hand_r`, no se mueve más de 0,03 tiles en las animaciones que la usan; solo en s1) y `ci/box_cases.py` los 7 casos de recuadro (un gesto por herramienta). **Sin ver en Blender:** el agarre medido y el recuadro de la regadera y las herramientas largas se comprueban en el CI de T6. 2320 tests, cobertura 100 %.
- [x] **T5. Comprobaciones de la escena de pelo y herramientas.** RF-7, RF-8, RF-9, RF-13
  - Hecho cuando:
    - `player_checks` añade `hair` (cada peinado de cada silueta: altura total con peinado ≤ 2,25 tiles, la cara visible: el alfa de los rasgos no queda tapado por el pelo en la dirección `s` en `idle`) y `tools` (T4) y salen todas en OK en el job `scene` de la PR;
    - la altura del cuerpo sin peinado sigue en 2 tiles ± 5 % (RF-7);
    - el límite de píxeles puros de capa (5), el contorno oscuro (0,17) y los bloques lisos (0,15) se verifican sobre una muestra de 4 capas en 1 animación cada una **en local con los artefactos de una ejecución previa si existen**; si falla algo, se corrige antes de T6;
    - pytest completo verde, cobertura 100 %.
  - Nota (26 dic 2026): hecho en lo que se puede sin Blender. `ci/player_checks.py` añade `hair_checks` (por peinado y silueta: `hair_<id>_fit` —coronilla, nuca y cara libre sobre las cajas reales—, `hair_<id>_height` ≤ 2,25 con la hebra más larga, `hair_<id>_neck` —las piezas que siguen a la cabeza no se hunden más de 0,12 tiles bajo el techo del torso, medido en el sistema del hueso `body` en `idle`, `walk`, `sleep` y `celebrate`— y `hair_<id>_above_ground`, tumbado) y ya tenía `tool_<id>_grip` (T4); `model_measure.hair_neck_check` (HAIR_NECK_MAX 0,12, **estimado: se calibra con el primer CI**). La altura del cuerpo sin peinado sigue en `player_height` (2 ± 5 %). **No hecho en local:** la muestra de píxeles puros, contorno oscuro y bloques lisos de 4 capas, porque no existe arte exportado de pelo ni de herramientas con el que medirla (se mide en T6 con los artefactos del CI). 2322 tests, cobertura 100 %.
- [x] **T6. Primer push, muestra en el CI y aspectos de referencia 1 y 2.** RF-8, RF-9, RF-11, RF-15, RNF-3
  - Hecho cuando:
    - PR en borrador contra develop; una muestra pequeña en el CI: 4 capas de pelo (`short`, `bob`, `long`, `braid` en s1) y 2 herramientas (`hoe`, `watering-can`) con sus animaciones; sin errores de calidad ni de coherencia;
    - el plan de referencias construye ya los **aspectos `reference-1` y `reference-2`** (2 aspectos fijos elegidos con semilla 2010, con peinado y herramienta; hasta ahora solo era construible el aspecto por defecto) y la referencia del aspecto por defecto pasa con peinado y herramienta; diferencia media ≤ 2/255 y ≤ 1,25 % de píxeles a más de 24/255;
    - se anotan en `mediciones.md` los segundos por render del pelo y la herramienta y el tiempo de reloj previsto para T7; si T7 pasara de ≈ 5 h de reloj, se parte en trozos más pequeños antes de lanzarla.
- [x] **T7. Exportación completa: 16 capas de pelo, 8 de herramienta y las 3 referencias.** RF-5, RF-8, RF-9, RF-15, RNF-3, RNF-4
  - Hecho cuando:
    - el CI de la PR (una sola ejecución, ver la regla de trabajo) sale en verde con las 16 capas de pelo × 18 animaciones, las 8 herramientas con sus animaciones, la coherencia entre capas (RF-9), la calidad por capa (RF-8), el recuadro sin recorte y las 3 referencias (`reference-0/1/2`) de RF-15;
    - el índice (`player_art_index.json`) tiene las 52 capas y **ningún aviso** de fotogramas (18 animaciones × 8 direcciones por capa del cuerpo, rasgos, ropa y pelo; las herramientas, solo las suyas);
    - se anotan en `mediciones.md` los tiempos por trabajo, el reloj total y el tamaño de los atlas WebP de pelo y herramientas, y el total del catálogo (RNF-3).
- [x] **T8. Láminas y ronda 3 de arte: aprobación final del catálogo.** RF-12, RNF-6
  - Hecho cuando:
    - el paquete de revisión tiene la **lámina de peinados** (los 8 con los 6 colores de pelo sobre las 2 siluetas, con el conjunto 1), la lámina de conjuntos con el peinado 1 (ya existía), la lámina de tonos de piel, la lámina por capa de peinados y herramientas y los GIF del aspecto por defecto en todas las animaciones (direcciones s y ne);
    - se enseña al usuario, que aprueba o pide retoques (**ronda 3 de 3**); se anotan sus comentarios en `tasks.md`;
    - si pide retoques: se hacen y se repite T7 solo con las capas tocadas (RF-11); el brazo despegado del hombro con la mano alta (010e) se revisa aquí con ropa y pelo y, si se ve mal, se decide con él si se arregla o se acepta.
  - Nota (28 dic 2026): hecho. Paquete de revisión de la ejecución de T7 (láminas de peinados, conjuntos, tonos, siluetas, animaciones, por capa y 72 GIF del aspecto por defecto). El usuario APROBÓ el catálogo tal cual en la ronda 3 de 3 (sin retoques): el brazo despegado con la mano alta y el desfase de la herramienta en s2 (~5 px) se aceptan. Rondas de arte gastadas: 3 de 3.
- [x] **T9. Versionado del arte en `assets/player`.** RF-2, RF-3 (con la 010c), D-2
  - Hecho cuando:
    - **decisión (25 dic 2026, delegada en Claude):** el arte NO entra en Git (≈ 0,7 GB, irreversible en el historial). Se versionan solo `player_art_index.json` completo y `PROVENANCE.md`; los atlas se guardan como asset de una release de GitHub (`gh release`, sin acciones nuevas; no caduca como un artefacto del CI) y `tool/sync_player_art.sh` los descarga de ahí a `assets/player` (que queda en `.gitignore` salvo el índice y la procedencia). Antes de crear la release se pregunta al usuario por el nombre y la visibilidad; reversible: si se prefiere Git LFS, se cambia aquí;
    - el índice completo sale de la ejecución aprobada de T8 y su `PROVENANCE.md` cita ejecución, commit y versión de Blender;
    - un test de Dart (`flutter test`) carga el índice real y valida el catálogo con **RF-3 estricto**: las 52 capas existen, cada animación tiene sus 8 direcciones y los ficheros citados existen en disco;
    - `ci.yml` sigue exigiendo el índice en el APK de prod y comprueba que los atlas de la ropa y el pelo están en el APK (un archivo de cada tipo, sin sabores); el APK de prod se construye en local una vez y se anota su tamaño;
    - `flutter analyze` sin avisos y `flutter test` en verde.
  - Nota (28 dic 2026): hecho. DECISIÓN DEL USUARIO: el repositorio es **público**, así que no se sube el arte a ninguna release ni a LFS «todavía»; en Git solo van `player_art_index.json` (52 capas) y `PROVENANCE.md`, y `.gitignore` ignora el resto de `assets/player/` (6.366 atlas WebP + 52 JSON ≈ 703 MB). Copia del arte aprobado: `assets/player/` en el Mac del usuario (ignorada) y `~/querencia-art-backup/player-2026-12-28/`; los artefactos del CI caducan el 4 ene 2027. Se decide el almacenamiento (paquetes de activos o release) en otra spec. Test de Dart `test/features/player/data/player_art_real_test.dart`: el catálogo es válido contra el índice real (RF-3 estricto, sin modo piloto), las 52 capas y sus 8 direcciones, y —si los atlas están en la carpeta— cada JSON y atlas existe y sus fotogramas coinciden con el índice (se salta en el CI con el motivo escrito; comprobado que falla si falta un atlas). DESVIACIÓN: `ci.yml` no puede exigir atlas de ropa y pelo en el APK (no están en Git); en su lugar exige que el índice del APK de prod liste las 52 capas (`jq '.models | length'`). APK de prod construido en local con los atlas: **726,6 MB** (6.366 atlas, 52 capas en el índice, ningún sprite de prueba; sin el arte, ≈ 55 MB): no cabe en una tienda tal cual, hace falta el reparto en paquetes de activos. `flutter analyze` sin avisos, 3090 tests Flutter en verde, cobertura dominio 96,9 % y global 96,6 %.
- [x] **T10. Cierre.** RNF-3, RNF-6
  - Hecho cuando:
    - `pytest` completo en `tools/blender` (cobertura 100 %), `flutter analyze` y `flutter test` sin avisos;
    - `LEEME.md` documenta cómo se añade un peinado y una herramienta, el coste medido y la excepción de RNF-3; `specs/jugador/plan.md` §12 anota la 010g hecha, con las mediciones finales; `specs/jugador/spec.md` queda con RNF-3 cerrado;
    - reviewer APROBADO, PR contra develop con `check` en verde, comentario en QUER-45 (sigue En curso hasta la 010c; QUER-182 y QUER-183 pasan a Listo si el usuario lo aprueba) y línea en `MEMORY.md`.
  - Nota (29 dic 2026): hecho. pytest completo 2351 tests, cobertura 100 %; `flutter analyze` sin avisos; 3090 tests Flutter en verde (dominio 96,9 %, global 96,6 %). LEEME con «cómo se añade un peinado / una herramienta», coste medido y excepción de RNF-3 (merge 360 min, review 150); plan §12 con la 010g hecha; spec con RF-15 con pelo y RNF-3 cerrado. Reviewer: 1.ª pasada CAMBIOS PEDIDOS (RF-15 sin los límites con pelo en la spec y fracciones de píxeles lejos sin anotar), 2.ª pasada APROBADO. Pendiente aceptado: `merge` y `review` completos nunca han corrido a la vez en verde en el CI de GitHub (se verificaron en local con el mismo código y los mismos artefactos; los workflows de sprites no son obligatorios).

## Decisiones (tomadas por Claude por delegación, 25 dic 2026)
Se mantienen abajo como registro; la 2 queda resuelta con la opción (c) más release de GitHub, la 3 con (a) y la 4 con «partir en trozos».

### Planteamiento original
1. **El diseño de arriba** (8 peinados y 8 herramientas: forma, tamaño, colores).
2. **Cómo se versiona el arte (T9).** El catálogo completo ocupa ≈ 0,65-0,75 GB de WebP sin pérdida (la ropa y los cuerpos ya son ≈ 0,58 GB). Subirlo al repositorio lo agranda para siempre y GitHub avisa por encima de 1 GB. Opciones:
   - (a) **Versionar tal cual en Git** (lo que decía el plan D-2); simple, pero el repo pasa de ≈ 110 MB a ≈ 0,8 GB y cada re-exportación futura suma otros ≈ 0,7 GB al historial.
   - (b) **Git LFS** para `assets/player` (necesita configurar LFS en el repo y en el CI; sin dependencias de Dart, pero sí una acción o un paso nuevo de `git lfs`).
   - (c) **No versionar el arte**: el CI lo trae en cada build (como hoy con `sync_player_art.sh`) y se decide el reparto en paquetes de activos en su spec; el APK de prod necesitaría el arte igual, así que el build de release lo descargaría de una ejecución aprobada.
   - Recomiendo (c) para la 010g (versionar solo el índice y la procedencia) **si la spec de paquetes de activos va a ser la siguiente**; si no, (b). El APK ya excede los 200 MB de Google Play con este arte (≈ 0,73 GiB), así que el reparto en paquetes es necesario antes de publicar de todos modos.
3. **El riesgo del brazo** (010e): con la mano alta el brazo se despega del hombro. Opciones: (a) mirarlo en la ronda 3 y arreglarlo solo si se ve mal (recomendada: arreglarlo cambia cuerpo y ropa ya aprobados y obliga a reexportar 28 capas); (b) arreglarlo ya, como T0, con giro desde el hombro.
4. **Peor caso de tiempo:** si el pelo (hebras en 3 de las capas más grandes) triplica el coste por render, T7 pasa de ≈ 5 h de reloj; la regla es partir en trozos, no subir límites. Confírmame que no hay problema si sale más.
