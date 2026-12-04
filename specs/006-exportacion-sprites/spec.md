# Spec 006 — Exportación de sprites
Estado: implementada

## Contexto y objetivo
Jira: historia QUER-32 («Automatizar exportación a hojas de sprites», épica QUER-2 «Pipeline de arte 3D a sprites») y sus subtareas QUER-147 (script de render por lotes), QUER-148 (empaquetado de atlas) y QUER-149 (convención de nombres documentada). Los tres criterios de aceptación de QUER-32 (8 direcciones × animaciones a 12 fps; atlas de 2048 × 2048 como máximo con su JSON; nombres de archivo con convención fija) están cubiertos por RF-1 a RF-32.

El GDD (sección 13) fija el arte como modelos 3D renderizados fuera del juego a sprites 2D: cámara isométrica fija, 8 direcciones para jugador, perro, animales de granja y vecinos, 4 para la fauna, 12 fotogramas por segundo, luz neutra, sombra como sprite aparte y atlas de 2048 × 2048 como máximo. La escena plantilla de render (QUER-31) renderiza un objeto con su sombra, pero no exporta modelos reales, animaciones ni atlas.

El objetivo es que el equipo de arte, con una sola orden, convierta un modelo 3D animado en los atlas y el JSON que el juego cargará más adelante, con una convención de nombres fija que no dependa de quién exporte. Es una herramienta del equipo de arte, fuera de la app (constitución, principio 7); esta spec no toca la app. Por qué: sin ella cada artista empaquetaría a mano, con nombres, direcciones y márgenes distintos, y el juego no podría confiar en el formato ni respetar el tope de memoria de texturas (GDD, secciones 13 y 15).

## Usuarios
- Artista 3D del equipo: prepara el modelo y sus animaciones, y revisa los PNG y el JSON que la exportación deja como artefactos del CI. Nadie del equipo tiene Blender en local.
- Desarrollador del juego: consumirá más adelante los atlas y el JSON (fuera de esta spec); necesita un formato estable y predecible.

## Historias de usuario
- HU-1. Como artista 3D, quiero describir un modelo en un manifiesto y exportarlo con una sola orden para obtener todas sus animaciones en todas sus direcciones sin pasos a mano.
- HU-2. Como artista 3D, quiero que las animaciones salgan a 12 fotogramas por segundo, como pide el GDD, para que el movimiento sea el mismo en todos los modelos.
- HU-3. Como artista 3D, quiero que los fotogramas se empaqueten recortados en atlas de 2048 × 2048 como máximo, con el menor número de atlas posible, para no superar el presupuesto de memoria de texturas.
- HU-4. Como desarrollador, quiero nombres y un JSON con estructura fija para cargar cualquier modelo sin casos especiales.
- HU-5. Como artista 3D, quiero que los errores se detecten antes de renderizar siempre que sea posible, y que una exportación fallida o interrumpida no deje salida a medias, para no perder horas de render ni mezclar resultados nuevos y antiguos.
- HU-6. Como artista 3D del jugador, quiero exportar cada peinado o prenda como un modelo propio con el mismo esqueleto y las mismas animaciones, para que el juego los componga.

## Definiciones
- **Modelo**: el ser vivo u objeto animado que se exporta (un perro de una raza y edad, un animal de una especie y etapa, el jugador, un peinado, una prenda…). Cada exportación procesa un modelo.
- **Tipo de modelo**: jugador, perro, animal de granja, vecino o fauna. Determina cuántas direcciones le corresponden según el GDD §13.
- **Manifiesto**: la descripción de un modelo que escribe el artista: dónde está su modelo 3D y qué objeto o colección es, su tipo, sus animaciones (nombre, acción de origen, fotograma inicial y final, y si es bucle), su tipo (jugador, perro, animal de granja, vecino o fauna), qué elemento animado lo mueve (el armazón; por defecto, el único que tenga), hacia qué eje mira su frente (−Y por defecto; admite ±X y ±Y), sus direcciones (8 o 4), el tamaño de su lienzo y si lleva sombra.
- **Animación**: una secuencia de movimiento con nombre propio (reposo, caminar…), definida en el manifiesto.
- **Dirección**: hacia dónde mira el modelo en la pantalla. Con 8: `s` (hacia la cámara, abajo en la pantalla), `sw`, `w`, `nw`, `n`, `ne`, `e` y `se`, en ese orden y en sentido horario visto desde arriba. Con 4: `sw`, `nw`, `ne` y `se` (las diagonales, que siguen los ejes del mapa isométrico). Son direcciones de pantalla, las mismas que la mirada del jugador de la spec 005.
- **Fotograma**: una imagen de un modelo, una animación, una dirección y un instante.
- **Pasada**: `body` (el modelo, sin suelo) o `shadow` (solo su sombra proyectada, con RGB negro y solo alfa, como en la escena plantilla). No se usa la palabra «capa»: en el GDD el jugador «por capas» (peinados, prendas) se compone en el juego, y aquí cada capa de esas es otro modelo (HU-6).
- **Lienzo**: el cuadro del fotograma antes del recorte. Mide 512 × 512 px por defecto (1024 × 1024 para caballo y vaca) y la escala (px por tile) es la de la escena plantilla en todos los casos.
- **Pivote**: la proyección en el lienzo del origen del modelo (el centro de su base). Se calcula, no se fija a un píxel. Se guarda en px, con decimales permitidos, con el origen de coordenadas arriba a la izquierda y positivo hacia abajo y hacia la derecha.
- **Recorte**: quitar el borde del fotograma cuyo alfa es 0 antes de empaquetarlo; el JSON guarda el desplazamiento que lo recoloca en el lienzo.
- **Atlas**: imagen que reúne fotogramas de una misma pasada de un modelo, con su JSON.
- **Animación en el sitio**: aquella en la que ni el origen del modelo ni la cabeza de sus huesos raíz se mueven (más de 0,01 tiles de desplazamiento respecto al primer fotograma ya es un error).
- **Contrato del modelo** (contrato del artista, documentado en la documentación de la escena plantilla): el origen del modelo está en el centro de su base, es decir, la caja envolvente del modelo tiene su base a z = 0 y centrada en x e y, con una tolerancia de 0,01 tiles; y el frente del modelo mira hacia el eje que declara el manifiesto. El frente no se puede detectar desde la geometría: la herramienta se fía de lo declarado y gira el modelo según ello para que cada dirección mire donde dice.
- **Configuración de la herramienta**: el lugar donde viven las cifras del GDD §13 (12 fps, tabla de direcciones por tipo de modelo, 2048 px de atlas máximo, lienzos, margen). No van en el código de la herramienta ni en los datos de la app.

## Requisitos funcionales
**Entrada**
- RF-1: CUANDO el artista lanza la orden de exportación con un manifiesto y una carpeta de salida, EL SISTEMA renderiza todas las animaciones del manifiesto en todas sus direcciones y genera los atlas y el JSON de ese modelo.
- RF-2: DONDE el artista no indica carpeta de salida, EL SISTEMA escribe en una carpeta por defecto, propia del modelo y ignorada por git.
- RF-3: ANTES de renderizar, EL SISTEMA valida: que el manifiesto está completo y es correcto; que el modelo y cada acción de origen existen; que los nombres cumplen la convención (RF-19); que los rangos de fotogramas son válidos (inicial ≤ final); que el lienzo es válido; que las direcciones son 8 o 4 y coinciden con las que la tabla de la configuración fija para el tipo del modelo; que ninguna animación supera los 999 fotogramas por dirección; que el frente declarado es uno de los cuatro valores admitidos (+X, −X, +Y y −Y; −Y por defecto); que el origen del modelo está en el centro de su base según la caja envolvente, con tolerancia de 0,01 tiles; y que cada animación se mantiene en el sitio (RF-3 solo cubre lo que se puede comprobar antes de renderizar).
- RF-4: SI alguna validación falla, ENTONCES EL SISTEMA aborta antes de renderizar, indica qué falló y dónde, y no escribe ni borra nada en la salida.
- RF-5: EL SISTEMA ignora las cámaras y las luces del archivo del artista, avisándolo, y usa solo las de la escena plantilla.

**Render**
- RF-6: EL SISTEMA calcula el número de fotogramas de cada animación como su duración en segundos × 12, redondeado al más cercano y con un mínimo de 1. La duración es la del rango inicial a final del manifiesto, ambos incluidos, a los fotogramas por segundo de origen.
- RF-7: EL SISTEMA toma para cada fotograma el instante más próximo de la acción. SI la acción tiene menos de 12 fps de origen, ENTONCES EL SISTEMA repite fotogramas. SI la animación es un bucle, ENTONCES el último fotograma no repite el primero.
- RF-8: EL SISTEMA renderiza cada dirección girando solo el modelo; la cámara, la luz y la escala son las de la escena plantilla y no cambian entre direcciones ni animaciones.
- RF-9: EL SISTEMA renderiza cada fotograma en la pasada `body` y, salvo que el manifiesto diga que no lleva sombra, en la pasada `shadow`, en el mismo lienzo y con el mismo pivote.
- RF-10: EL SISTEMA no modifica el archivo del modelo del artista.
- RF-11: EL SISTEMA usa una semilla y un número de muestras fijos en el render.
- RF-12: MIENTRAS renderiza, EL SISTEMA escribe una línea al terminar cada animación y dirección y, tras el primer fotograma, una estimación del tiempo total.
- RF-13: SI el cuerpo de un fotograma queda vacío (alfa 0 en todo el lienzo), ENTONCES EL SISTEMA aborta con el nombre del fotograma.
- RF-14: SI el cuerpo de un fotograma toca el borde del lienzo (recortado por el lienzo), ENTONCES EL SISTEMA aborta con el nombre del fotograma.
- RF-15: SI la sombra de un fotograma toca el borde del lienzo, ENTONCES EL SISTEMA avisa con el nombre del fotograma y sigue.
- RF-16: SI la sombra de un fotograma queda vacía, ENTONCES EL SISTEMA lo permite y lo marca en el JSON.
- RF-17: SI un fotograma recortado, con su margen, no cabe en un atlas de 2048 × 2048, ENTONCES EL SISTEMA aborta con el nombre del fotograma. SI tras empaquetar el modelo necesita más de 99 atlas en una pasada, ENTONCES EL SISTEMA aborta con el número de atlas necesarios, antes de escribir nada.

**Nombres y estructura**
- RF-18: EL SISTEMA guarda todo lo de un modelo en la carpeta de salida, que es la carpeta propia de ese modelo (por defecto lleva su identificador) y puede contener archivos ajenos a la herramienta.
- RF-19: EL SISTEMA exige que los identificadores de modelo y de animación estén en minúsculas, con solo `[a-z0-9-]` (letras ASCII, dígitos y guion) y un máximo de 48 caracteres. El guion bajo no se admite dentro de un identificador y solo hace de separador en los nombres compuestos.
- RF-20: EL SISTEMA nombra cada fotograma `<modelo>_<animacion>_<direccion>_<NNN>`, con NNN el índice del fotograma desde 000, y usa el mismo nombre en `body` y en `shadow`.
- RF-21: EL SISTEMA nombra cada imagen de atlas `<modelo>_<pasada>_<NN>`, con NN el número de atlas de esa pasada desde 00, y escribe un único JSON por modelo, llamado `<modelo>`.

**JSON**
- RF-22: EL SISTEMA escribe un único JSON por modelo, con versión de formato "1", unidades en px, los fotogramas por segundo (12), y por cada animación si es bucle, la lista de sus direcciones y sus fotogramas por dirección; y por cada fotograma, para el cuerpo y la sombra por separado: su atlas, su rectángulo en él, su desplazamiento de recorte, si la sombra está vacía y el pivote (tanto en coordenadas del lienzo original como del fotograma recortado).
- RF-23: EL SISTEMA escribe el JSON de forma determinista, con el orden de fotogramas fijo (animación, dirección, índice).

**Imagen y empaquetado**
- RF-24: EL SISTEMA recorta cada fotograma al rectángulo mínimo con alfa mayor que 0, el cuerpo y la sombra por separado.
- RF-25: EL SISTEMA genera imágenes PNG RGBA de 8 bits con alfa recto (no premultiplicado).
- RF-26: EL SISTEMA deja un margen de 2 px alrededor de cada fotograma, relleno con la extrusión de su borde para evitar líneas en los bordes, y no gira fotogramas.
- RF-27: EL SISTEMA empaqueta cada pasada con un algoritmo de ocupación de rectángulos que intenta colocar cada fotograma en los atlas ya abiertos antes de abrir uno nuevo, para usar el menor número posible de atlas por modelo y pasada. Una animación puede repartirse en varios atlas.
- RF-28: EL SISTEMA genera atlas de 2048 × 2048 px como máximo.

**Salida y fallos**
- RF-29: EL SISTEMA escribe primero en una carpeta temporal y solo al terminar la mueve a su destino; SI la exportación falla o se interrumpe (Ctrl+C, cierre del proceso o apagón), ENTONCES EL SISTEMA conserva intacta la salida anterior del modelo. Un apagón durante la confirmación final (unos milisegundos) puede dejar la carpeta en un estado intermedio que la siguiente ejecución repara sola antes de hacer nada más.
- RF-30: EL SISTEMA anota en la salida un registro de lo que ha escrito y, al terminar bien, sustituye solo eso, sin tocar los archivos ajenos de la carpeta.
- RF-31: MIENTRAS una exportación escribe en una carpeta, EL SISTEMA impide una segunda exportación sobre ella y avisa.
- RF-33: DONDE el artista indica una carpeta para los renders sin recortar, EL SISTEMA los guarda allí (cuerpo y sombra, tamaño del lienzo) sin cambiar la salida normal.
- RF-32: CUANDO la exportación termina, EL SISTEMA muestra el número de animaciones, direcciones, fotogramas y atlas por pasada, y el peso total en MB de los atlas del modelo.

## Requisitos no funcionales
- RNF-1: Determinismo. Con el mismo modelo, la misma escena, la misma máquina y la misma versión de Blender, dos exportaciones dan el mismo JSON. Entre máquinas no se exige.
- RNF-2: Aislamiento. La herramienta no cambia ni lee nada de la app, y la app no depende de ella. Copiar la salida a los recursos de la app es otro paso, fuera de esta spec.
- RNF-3: Los mensajes al artista están en español y dicen qué modelo, animación, fotograma o campo falla y qué hacer. Código y comentarios, en inglés.
- RNF-4: La exportación oficial corre sin interfaz gráfica, en Linux, en el CI, con Blender 5.3 descargado y verificado por su huella SHA-256; los PNG y el JSON quedan como artefactos del trabajo para revisarlos. macOS y Windows no son requisito.
- RNF-5: Dependencias. Para exportar en las máquinas de arte, la herramienta usa solo Python, `bpy` y `numpy`, que ya trae Blender: nada que instalar con pip. `pytest`, `numpy` y `pytest-cov` se instalan con pip solo en el CI (aprobado). El código de la herramienta solo usa APIs de numpy que existan en la 2.3.4 (la del CI y la que trae Blender 5.3); en local puede haber una versión más reciente solo por no haber Python 3.13. Cualquier otra dependencia necesita aprobación expresa.
- RNF-6: Pruebas. Toda la lógica que no necesita Blender (nombres, remuestreo, recorte, empaquetado, JSON, validación) tiene pruebas automáticas que se ejecutan en un trabajo propio de la integración continua, sin Blender, con una cobertura de al menos el 80 % de esos módulos. El render se prueba a mano con el modelo de prueba.
- RNF-7: Las cifras del GDD §13 viven en la configuración de la herramienta y se cambian sin tocar el código.

## Casos límite
- Una animación de un solo fotograma (rango inicial = final) produce un fotograma por dirección.
- Un manifiesto sin animaciones o con un rango invertido, o con un nombre repetido, es un error de validación.
- Un modelo con sombra desactivada en el manifiesto no genera pasada `shadow`. Es lo esperado en peinados y prendas del jugador.
- Un modelo cuyas animaciones desplazan el origen más de 0,01 tiles es un error de validación (no se admiten animaciones con desplazamiento).
- Un fotograma de cuerpo vacío o que toca el borde del lienzo se detecta después del render y aborta sin tocar la salida (RF-13, RF-14, RF-29): el artista no puede enterarse antes.
- Una carpeta de salida con archivos ajenos conserva esos archivos (RF-30).
- Si la herramienta se interrumpe y deja un bloqueo, una nueva exportación sobre esa carpeta avisa en lugar de sobrescribir.
- Si el disco se llena durante la escritura, se aplica RF-29.
- Una animación de más de 999 fotogramas por dirección es un error de validación (RF-3). Un modelo que necesita más de 99 atlas en una pasada se detecta tras empaquetar y aborta sin escribir nada (RF-17).
- Un modelo con 4 direcciones solo se renderiza en esas 4, y el JSON solo las incluye a ellas. Una lista de direcciones que no coincide con la tabla del tipo es un error de validación.
- Un modelo con un tipo desconocido para la configuración es un error de validación.
- Un frente declarado distinto de ±X o ±Y es un error de validación. Si el frente declarado no corresponde al modelo real, la herramienta no puede detectarlo: es responsabilidad del artista (contrato del modelo).
- Un modelo con una acción de menos de 12 fps repite fotogramas (RF-7); con más de 12, descarta los sobrantes.

## Fuera de alcance
- Cargar o dibujar los atlas en el juego y cualquier cambio en la app.
- Copiar la salida a los recursos de la app.
- Modelar, riggear o animar: la herramienta solo exporta lo que el artista ya preparó.
- Decidir qué animaciones tiene cada modelo (los listados del GDD); la herramienta valida los nombres, no la completitud.
- 1 dirección y objetos estáticos (edificios, tiles, cultivos, iconos).
- Componer en el juego las capas del jugador (peinados, prendas).
- Cambiar la cámara, la luz o la escala de la escena plantilla.
- Color por hora del día o estación, y variantes de pelaje o color.
- Reanudar un render interrumpido, render distribuido y previsualizar animaciones.
- Formatos de textura distintos de PNG, y medir la memoria de texturas por zona más allá del peso de los atlas.
- macOS y Windows (la exportación oficial corre en Linux, en el CI).
- Determinismo entre máquinas distintas o versiones distintas de Blender.

## Criterios de finalización
- Tests automáticos en verde en el trabajo propio de CI, sin Blender, con cobertura ≥ 80 % de los módulos de lógica pura (RNF-6).
- Existe un modelo de prueba, un cuadrúpedo sencillo con las animaciones `idle` y `walk`, generado por script, y su exportación, con 8 direcciones, genera los fotogramas esperados por RF-6, nombrados según RF-20 y RF-21, para cuerpo y sombra.
- Revisión por arte de la exportación del modelo de prueba (artefactos del trabajo de CI). Es la condición para dar la spec por implementada.
- Ningún atlas supera 2048 × 2048 y los rectángulos de fotogramas (con su margen) no se solapan (se comprueba leyendo el JSON).
- Al recolocar un fotograma con su desplazamiento sobre un lienzo vacío del tamaño del lienzo, coincide píxel a píxel con el render sin recortar del mismo fotograma.
- Un nombre inválido, una acción inexistente, direcciones que no coinciden con el tipo, un origen fuera del centro de la base o una animación que desplaza el origen abortan antes de renderizar sin tocar la salida.
- Una interrupción a mitad deja intacta la salida anterior.
- Dos exportaciones seguidas del modelo de prueba dan JSON idénticos.
- Con 4 direcciones, el JSON y los atlas solo contienen `sw`, `nw`, `ne` y `se`.
- Las decisiones de la herramienta (margen, nombres, direcciones, pivote) y el contrato del artista (origen en el centro de la base, frente declarado) quedan anotadas como convenciones del pipeline en la documentación de la escena plantilla (QUER-149).

## Dudas abiertas
Ninguna. Cerradas el 4 dic 2026: QUER-32 leída (criterios cubiertos); contrato del modelo (caja envolvente con tolerancia 0,01 tiles; frente declarado en el manifiesto); carpeta de salida opcional con valor por defecto; `pytest` y `numpy` aprobados solo en el CI.
