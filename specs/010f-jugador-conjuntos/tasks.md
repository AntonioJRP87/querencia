# Tareas 010f — Jugador por capas: los 12 conjuntos de ropa
Estado: aprobado (16 dic 2026; diseño aprobado, riesgo del brazo: opción a)

Hija de specs/jugador/ (spec y plan aprobados el 12 dic 2026; orden: 010d → 010e → **010f** → 010g → 010c). Los RF, RNF y D-n son los de la maestra y no se copian aquí.

**Qué cubre del plan:**
- apartado 3.1: los 12 conjuntos (`Outfit_<id>`) en las 2 siluetas = 24 capas de ropa, con las 18 animaciones y 8 direcciones;
- RF-5, RF-6 (la ropa lleva su color final y no se tiñe), RF-7, RF-8, RF-9, RF-11, RF-12 (lámina y GIF de conjuntos), RF-13 (profundidad por fotograma), RF-15 y RNF-3, RNF-4, RNF-6.

**Qué NO cubre:** peinados y herramientas (010g), las referencias `reference-1/2` con peinado (010g), versionado del arte en `assets/player` (010g), el juego (010c).

**Rama:** feat/010f-jugador-conjuntos (desde develop). **Jira:** QUER-45 sigue En curso (182-184 sin mover).

**Punto de partida:** hoy solo existe `workwear` en la silueta 1 (`outfits/workwear.py`, 10 piezas rígidas ajustadas al cuerpo con `_over`, asignadas a huesos con `OUTFIT_BONES`). `build.py` solo construye ropa si la silueta es la 1 y `layout.py` tiene una única colección `Outfit_workwear` en constantes. Los 12 ids y su orden están en `assets/data/player_catalog.json` (workwear, garden, herding, rain, winter, summer, market, festive, woodland, apron, overalls, knitwear).

**Límites:**
- Sin dependencias ni acciones nuevas. No toca `lib/` ni `core/`. No cambia `player_catalog.json` (ids y nombres ya aprobados).
- El arte NO se versiona (D-2): se versionará en la 010g. Las rondas usan artefactos del CI y las láminas/GIF de RF-12.
- **Rondas de arte (RNF-6):** máximo 3 entre 010e, 010f y 010g; se gastó 1 en la 010e. La 010f usa la **ronda 2** (T9). Si hace falta retocar, el retoque sale de lo que quede para la 010g (la ronda 3 es la aprobación final del catálogo).
- Las piezas son rígidas y siguen a un hueso (como el cuerpo, sin pesos mezclados). Una prenda larga (abrigo, chubasquero, delantal) se parte en piezas por hueso (tronco, y una por pierna) para que no atraviese las piernas al caminar; no hay simulación de tela.
- Los colores de la ropa son valores lineales finales (nunca negro ni blanco puro), con variante `CLOTH_ALT` para dar contraste a las manchas (el quitaruido aplana el grano fino y falla `flat_blocks`).
- Nadie tiene Blender en local: lo que dependa de Blender se comprueba en el CI de la PR (jobs `scene` y de exportación). Cada push a la PR relanza y cancela el CI en curso: no empujar durante una exportación larga.
- Si un conjunto saca el dibujo del recuadro, el export falla con `render.box_clipped`: se sube `render.box_margin_px` o se recorta la prenda.

**Diseño propuesto de los conjuntos** (a aprobar con las tareas; el aspecto es decisión del dueño del producto). Todas sobre el mismo cuerpo, cada una con paleta propia y legible a la escala del juego:

| Id | Prendas | Paleta |
|---|---|---|
| workwear | camisa de manga corta, pantalón, botas (ya hecho; se añade s2) | azul, pardo |
| garden | camisa de manga larga, peto, botas bajas | verde, tela vaquera |
| herding | camisa, chaleco de lana grueso, pantalón, botas | crudo, pardo, rojo apagado |
| rain | chubasquero con capucha caída, pantalón, botas de goma | amarillo, verde botella |
| winter | abrigo largo, bufanda, botas | granate, gris |
| summer | camiseta, pantalón corto, sandalias | blanco roto, celeste, arena |
| market | camisa remangada, chaleco, pantalón, zapatos | burdeos, beis |
| festive | camisa, chaqueta corta, pantalón, zapatos | azul noche, dorado (trigo) |
| woodland | chaqueta encerada larga hasta el muslo, pantalón, botas | verde oliva, ocre |
| apron | camiseta, delantal largo con peto, botas | crema, azul claro |
| overalls | camiseta, mono de peto con tirantes, botas | mostaza, vaquero |
| knitwear | jersey de punto grueso con cuello alto, pantalón, botas | terracota, gris |

**Coste previsto (RNF-3):** 24 capas × 1840 renders = 44.160 renders. La ropa pesa menos que el pelo pero más que los rasgos: con 1,2-2 s por render son ≈ 15-25 h de ejecutor en trozos de ≤ 50 min (la 010e midió 2 h 43 min para 4 capas ligeras). Se mide en T6 antes de lanzar todo.

- [x] **T1. Un generador de ropa por silueta y por conjunto.** RF-5, RF-6, RF-7
  - Hecho cuando:
    - `layout.py` guarda los números de ropa por silueta y por conjunto (`OUTFITS = {id: Outfit(collection, parts, bones)}` con una función que ajusta las piezas a `body_of(silueta)`: la silueta 2 es más esbelta y la ropa la sigue con el mismo margen); `OUTFIT_COLLECTION` y las constantes de workwear pasan a salir de ese registro sin cambiar su geometría en la silueta 1 (test con la huella de las piezas actuales);
    - `build.py` construye en cada silueta las colecciones `Outfit_<id>` de los conjuntos registrados (hoy workwear en s1 y s2), cada una con su armazón y sus piezas asignadas a huesos; `outfits/__init__.py` expone `build(id, scene, armature, silhouette)` y `outfits/workwear.py` pasa a ser datos más una función común;
    - `ci/player_checks.py` comprueba que las colecciones `Outfit_<id>` de cada silueta existen y llevan las mismas piezas con los mismos nombres en s1 y s2;
    - tests de pytest: workwear idéntico en s1, mismos nombres de pieza en las dos siluetas, anchos de s2 menores que los de s1, colores sin negro ni blanco puro, todas las piezas asignadas a un hueso existente, ninguna por debajo del suelo.
  - Nota (16 dic 2026): hecho en local (pytest; las comprobaciones de Blender, en el CI de la PR). `outfits/cloth.py` (puro: `Cloth.over`, `Outfit`, `collection_name`, `MARGIN`), `outfits/workwear.py` pasa a ser solo datos (`make(cloth)`, colores y `ALT`) y `outfits/scene.py` construye cualquier conjunto en Blender (`build`, `build_all`). `layout.py`: `OUTFIT_MODULES` (registro por id; T2-T4 añaden los demás), `cloth_of(silueta)` (cuerpo en bruto y su desplazamiento por silueta), `outfit_of(id, silueta)`; `CLOTH_ALT` se rellena con la paleta de cada conjunto; `OUTFIT_PARTS`/`OUTFIT_BONES`/`OUTFIT_COLLECTION` siguen como la silueta 1 de workwear (la huella dorada de s1 no cambió). `build.py` construye los conjuntos del registro en las dos siluetas (peinado y herramienta del piloto siguen solo en s1). `ci/player_checks.py`: nueva comprobación `outfits` (colección con exactamente las piezas de `layout.outfit_of`) y `layer_collections` incluye los conjuntos de las dos siluetas. Un cambio en `cloth.py`, `scene.py` o `layout.py` cuenta como común: exporta todas las capas.
- [x] **T2. Piezas comunes y primer lote: garden, apron, overalls, summer.** RF-5, RF-6, RF-7
  - Hecho cuando:
    - `outfits/pieces.py` (números puros, sin Blender) define las prendas reutilizables sobre el cuerpo: manga corta y larga, pantalón largo y corto, peto con tirantes, delantal partido (torso + una pieza por pierna), botas altas y bajas, sandalias; cada una devuelve piezas con su hueso;
    - `garden`, `apron`, `overalls` y `summer` usan esas piezas con su paleta de la tabla y su variante `CLOTH_ALT`;
    - tests de pytest por conjunto: piezas y huesos válidos, paleta dentro de rango, ninguna pieza sobresale del cuerpo más de `CLOTH_MARGIN` × 6 (prenda pegada) salvo las que lo declaran, las dos siluetas tienen las mismas piezas;
    - los conjuntos se registran en `layers.py` (lista de capas) y en la colección de `build.py`.
  - Nota (16 dic 2026): hecho en local (1968 tests pytest). `outfits/pieces.py` (puro): `Group`, `assemble` (nombres únicos), `shirt` (manga corta o larga hasta la muñeca), `trousers`, `shorts` (hasta la rodilla), `boots`, `sandals` (suela y tira), `bib` (peto con tirantes y bolsillo opcional) y `apron` (peto y cintura en el tronco, un panel por pierna, abierto por detrás); `Cloth` gana `custom` y `section` (tramo de un cilindro) y `Outfit.loose` (piezas que pueden separarse del cuerpo). Conjuntos: `garden` (camisa verde de manga larga, peto vaquero claro, botas pardas), `apron` (camiseta crema, delantal azul claro, pantalón pardo oscuro —añadido: la tabla no lo decía y sin él se vería la piel entre el delantal y las botas— y botas grises), `overalls` (camiseta mostaza, mono vaquero oscuro con bolsillo, botas pardas) y `summer` (camiseta blanca rota, pantalón corto celeste, sandalias arena). Registrados en `OUTFIT_MODULES` en el orden del catálogo. Tests: cada pieza cerca del cuerpo (6 × margen; las `loose` hasta 0,15), nada bajo el suelo, paletas sin choques de tono oscuro, todos los conjuntos distintos, paneles del delantal por pierna y delante, pantalón corto sin espinillas. `scene.py` (Blender) se comprueba en el CI de la PR.
- [x] **T3. Segundo lote con volumen: rain, winter, woodland, knitwear.** RF-5, RF-6, RF-7
  - Hecho cuando:
    - `rain` (chubasquero con capucha caída sobre los hombros y botas de goma), `winter` (abrigo largo con bufanda), `woodland` (chaqueta hasta el muslo) y `knitwear` (jersey de cuello alto) existen en las dos siluetas;
    - las faldas del abrigo, del chubasquero y de la chaqueta se parten por hueso (tronco y una pieza por pierna) y la bufanda y la capucha siguen al hueso `head` o `body` sin cruzar la cara (test: ninguna pieza entra en la caja de los rasgos);
    - tests de pytest como en T2 más: la pieza de pierna no sobrepasa el pie ni se cruza con la de la otra pierna al caminar (huella de zancada máxima de `gait.py`), y el volumen total de cada prenda cabe en el recuadro de render con el margen de la configuración.
  - Nota (16 dic 2026): hecho en local (2029 tests pytest). Piezas nuevas en `pieces.py`: `coat` (tronco, caderas, mangas largas y falda partida por pierna hasta medio muslo, rodilla o pantorrilla; margen 0,03), `hood` (masa sobre los hombros detrás del cuello), `scarf` (cuello que sigue a `head` y un extremo sobre el pecho), `pockets`, `knit` (jersey con cuello alto que sigue a `head`) y `boots(shaft=)` (caña de bota alta). Conjuntos: `rain` (chubasquero amarillo hasta medio muslo con capucha caída, pantalón azul oscuro, botas altas verdes), `winter` (abrigo granate hasta la pantorrilla, bufanda gris, pantalón y botas oscuros), `woodland` (chaqueta olivo hasta medio muslo con bolsillos ocres, pantalón y botas pardos), `knitwear` (jersey terracota de cuello alto, pantalón gris, botas oscuras). Tests: ninguna pieza toca la caja de los rasgos, el volumen total queda a ≤ 0,2 tiles del cuerpo (≈ 32 px, dentro del margen de 64 px del recuadro), las piezas de pierna no cruzan la línea media más de 0,02 (la falda del abrigo sale a 0,015-0,018) y el abrigo termina ≥ 0,1 sobre la bota. El recuadro real (`render.box_clipped`) se comprueba en T5/T6 en el CI.
- [x] **T4. Tercer lote: herding, market, festive.** RF-5, RF-6, RF-7
  - Hecho cuando:
    - `herding` (chaleco de lana grueso), `market` (camisa remangada y chaleco) y `festive` (chaqueta corta con detalle dorado «trigo» #D9B24A de la guía) existen en las dos siluetas, con los mismos tests de T2/T3;
    - la lista de capas de `layers.py` da los 24 ids `outfit-<id>-<silueta>` y coincide con el catálogo (test: ninguna capa de más ni de menos).
  - Nota (16 dic 2026): hecho en local (2076 tests pytest; cobertura 100 % de `outfits/` salvo `scene.py`, que necesita Blender). Piezas nuevas: `vest` (chaleco sin mangas: tronco y bajo sobre las caderas), `jacket` (chaqueta corta con mangas largas, raya delantera y bandas en los puños de otro color), `shoes` (zapato bajo), y `shirt` gana `rolled` (manga hasta el codo con un remanga más gruesa) y `collar` (cuello que sigue a `head`). Conjuntos: `herding` (camisa cruda de manga larga, chaleco de lana rojo apagado de margen 0,034, pantalón y botas pardos), `market` (camisa beis remangada, chaleco burdeos, pantalón beis oscuro, zapatos oscuros) y `festive` (camisa crema con cuello, chaqueta azul noche con raya y puños dorados «trigo» #D9B24A —test: el dorado lineal da (217,178,74) ± 2—, pantalón y zapatos oscuros). Los 12 conjuntos están en `OUTFIT_MODULES` en el orden del catálogo; test: el registro y `player_catalog.json` coinciden y salen exactamente las 24 capas `outfit-<id>-<silueta>` del índice. Los mismos tests de cara, volumen y piernas de T3 cubren los 3 nuevos.
- [x] **T5. Comprobaciones de escena y de recuadro con ropa suelta.** RF-7, RF-8, RF-9
  - Hecho cuando:
    - `ci/player_checks.py` mide para cada conjunto y silueta, con el cuerpo en reposo: el conjunto no deja ver piel donde debe taparla (la caja de las piezas cubre torso y caderas), la altura sin pelo sigue en 2 tiles ± 5 % (la ropa no cambia la silueta), ninguna pieza queda bajo el suelo fuera de `sleep` y `same_materials` OK entre siluetas;
    - `ci/box_checks.py` añade los casos de ropa suelta o voluminosa (`winter`, `rain`, `woodland`, `apron` en s1 y s2) en `walk`, `run`, `sleep` y `celebrate`, y falla si el recuadro corta algo; se anota el margen medido;
    - tests de pytest de lo que no depende de Blender (las tablas de casos, los umbrales y los mensajes).
  - Nota (16 dic 2026): hecho en local (2109 tests pytest, cobertura 100 %); la parte de Blender se verá en el CI de la PR. `model_measure`: `box_of`, `outfit_coverage_check` (alguna pieza envuelve el torso y alguna la cadera en X e Y y cubre ≥ 80 % de su altura), `outfit_height_check` (cuerpo + ropa sin pelo, 2 tiles ± 5 % con `quality.player_height_tiles`) y `outfit_floor_check` (tolerancia de `FLOOR_TOLERANCE`). `ci/player_checks.py`: `outfit_checks` da por conjunto `outfit_<id>_coverage`, `outfit_<id>_height` y `outfit_<id>_above_ground` (cajas evaluadas de cada pieza con el armazón, cada 4 fotogramas de todas las animaciones salvo `sleep`; 36 líneas por silueta); los mismos cálculos se prueban en pytest sobre los números reales de los 12 conjuntos en las 2 siluetas. `same_materials` y `same_geometry` ya incluyen los conjuntos (están en `layer_collections`); lo de «entre siluetas» queda cubierto por el test de pytest de mismas piezas, colores y huesos de T1. `ci/box_cases.py` (puro) guarda la tabla de `box_checks`: los casos antiguos más `winter`, `rain`, `woodland` y `apron` en s1 y s2 con `walk`, `run`, `sleep` y `celebrate` (96 renders más, en 3 direcciones); `box_checks.py` la importa. Job `scene` pasa de 20 a 30 min por esos renders. El margen medido (derrame / 64 px y % del lienzo) saldrá en el CI y se anota aquí.
  - Nota CI (16 dic 2026; PR #45, job `scene` en verde en 2 min 27 s, ejecución 49773813349): dos arreglos que pytest no veía. (1) Los nombres de objeto de Blender son globales: el 2.º conjunto encontraba `ShirtTorso` ocupado; ahora `Outfit.in_scene()` pone a cada pieza `<id>_<pieza>` (los números y la huella de s1 no cambian). (2) El pie rígido del propio cuerpo baja 0,039 tiles del suelo al balancear la pierna (`workwear` dio −0,039 igual que los demás); `outfit_floor_check` compara con el punto más bajo del cuerpo en los mismos fotogramas (tolerancia 0,02): resultado −0,0009 en todos y −0,019 en `summer` (las sandalias, casi en el límite: si se ensanchan o alargan, fallará). Resultado: `outfits` 12/12, cobertura 2/2 y altura 2 (límite 2,1) en los 12 conjuntos y las 2 siluetas; recuadro: 115 casos OK con derrame 0 de 64 px y la caja ocupa ≤ 14,2 % del lienzo (media 10,4 %); borde frente a completo: diferencia media ≤ 0,007/255 y tiempo 12-28 %.
- [x] **T6. Muestra en el CI y medición del coste.** RF-8, RF-9, RF-11, RNF-3, RNF-4
  - Hecho cuando:
    - en el CI de la PR se exportan 4 conjuntos de muestra (`winter`, `rain`, `apron` y `festive` en s1 y s2: 8 capas) con `idle, walk, sleep, dig, celebrate` (workflow con entradas `layers` y `animations`, sin cambiar el filtro por defecto todavía);
    - en verde: coherencia entre capas (RF-9), calidad por capa (RF-8: píxeles puros ≤ 5, contorno y bloques lisos con los límites de capa), sin `render.box_clipped`;
    - se anotan en `specs/010f-jugador-conjuntos/mediciones.md` segundos por render y por trabajo de cada capa y el tamaño de sus atlas, y se recalcula el coste de las 24 capas completas; si supera ≈ 30 h de ejecutor se propone al usuario cómo bajarlo antes de seguir.
  - Nota (23 dic 2026; PR #45, ejecución 49796553075 en verde): las 8 capas de ropa de la muestra pasan RF-8 y RF-9 y no hay `render.box_clipped`. Hicieron falta 3 rondas de colores y grano (quitaruido: ver `mediciones.md`); `festive` fue la última (chaqueta `(0.05, 0.09, 0.27)` y pantalón `(0.08, 0.08, 0.14)`). Sin tocar límites. Coste medido: ≈ 26 h de ejecutor para las 24 capas (peor caso ≈ 33 h), bajo el umbral de 30 h.
- [x] **T7. Referencia RF-15 de la ropa.** RF-12, RF-13, RF-15
  - Hecho cuando:
    - `player_reference` admite muestras de conjunto (`outfit-<id>-<silueta>`): cuerpo, rasgos y ese conjunto, sin pelo ni herramienta, comparados con su render de referencia; la muestra del aspecto por defecto (`reference-0`) sigue igual;
    - en el CI de la PR, las muestras de los 4 conjuntos de T6 en las 2 siluetas dan diferencia media ≤ 2/255 y ≤ 1 % de píxeles por encima de 24/255, en `idle`, `walk`, `sleep` y `celebrate` (direcciones s y ne);
    - tests de pytest del plan de muestras (nombres, trozos, coste previsto) y del texto del resumen.
  - Nota (23 dic 2026; PR #45, ejecución 51380681874 en verde): muestras `reference-outfit-<conjunto>-<silueta>` (`player_review.outfit_samples`, `Sample.optional`: sin pelo ni herramienta, solo `idle, walk, sleep, celebrate` en `s` y `ne`; se saltan sin nota si no se exportan sus capas). Diferencia media medida (límite 2/255): rain 1,474 / 1,692, winter 1,251 / 1,400, festive 1,371 / 1,503, apron 1,241 / 1,307 (s1 / s2); las 8 OK, más la coherencia entre capas. Arreglo del camino: la caja de un aspecto completo con chaqueta queda descentrada 0,011-0,0125 en Y (límite 0,01) y el origen del modelo fallaba; campo nuevo `origin_check` del manifiesto (por defecto `true`; las referencias lo ponen a `false`: el pivote sigue siendo el origen del cuerpo). El job `merge` pasó de 16 a 33 min (12 capas + 8 referencias): su límite sube de 20 a 90 min; **para T8 (28 capas × 18 animaciones) hay que medirlo y probablemente subirlo o partirlo.** 2126 tests pytest, cobertura 100 %.
- [ ] **T8. Exportación completa: 24 capas × 18 animaciones.** RF-5, RF-8, RF-9, RF-15, RNF-3, RNF-4
  - Hecho cuando:
    - `DEFAULT_LAYERS` de `sprites-export-player.yml` añade `outfit-*-s1` y `outfit-*-s2` y el CI de la PR sale en verde con todas las capas, la coherencia entre capas (RF-9), la calidad por capa (RF-8), el recuadro sin recorte y las referencias de conjunto (T7) de los 12 conjuntos en las 2 siluetas;
    - sin avisos de fotogramas en el índice (`player_art_index.json`: 18 animaciones × 8 direcciones por capa);
    - se anotan en `mediciones.md` los tiempos por trabajo, el tiempo de reloj y el tamaño total de los atlas WebP de la ropa (y del catálogo hasta ahora).
- [ ] **T9. Láminas y ronda 2 de arte.** RF-12, RNF-6
  - Hecho cuando:
    - el paquete de revisión tiene la **lámina de conjuntos** (los 12 sobre las 2 siluetas, con el peinado 1 si existe, si no con la cabeza sin pelo), la lámina por capa de cada conjunto y los GIF de cada conjunto (aspecto por defecto con ese conjunto, direcciones s y ne, en caminar, correr, cavar y dormir);
    - se enseña al usuario, que aprueba o pide retoques (ronda 2 de 3); se anotan sus comentarios en `tasks.md`;
    - si pide retoques: se hacen, se repite T8 solo con los conjuntos tocados (RF-11) y se vuelve a enseñar; el retoque cuenta contra lo que queda para la 010g.
- [ ] **T10. Cierre.** RNF-3, RNF-6
  - Hecho cuando:
    - `pytest` completo en `tools/blender` (cobertura 100 %), `flutter analyze` y `flutter test` sin avisos (no se toca `lib/`: se comprueba con `git diff --name-only`);
    - `LEEME.md` documenta cómo se añade un conjunto, el orden de piezas partidas por hueso y el coste medido; `specs/jugador/plan.md` §12 anota la 010f hecha;
    - reviewer APROBADO, PR contra develop con CI en verde, comentario en QUER-45 y línea en `MEMORY.md`.

**Decisiones que necesito de ti antes de empezar:**
1. El diseño de la tabla de arriba (prendas y paletas).
2. El riesgo de la 010e: con la mano alta el brazo se despega del hombro y las mangas lo harían más visible. Opciones: (a) mirarlo en la ronda 2 y arreglarlo solo si se ve mal con ropa (recomendada: arreglarlo cambia el cuerpo ya aprobado y obliga a volver a exportar 4 capas); (b) arreglarlo ya, como T0, con giro desde el hombro.
