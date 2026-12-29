# Spec 010 — Personaje jugador por capas y sus animaciones
Estado: aprobada (12 dic 2026)

Jira: épica QUER-5 «Jugador, herramientas, energía e inventario». Historia QUER-45 «Personaje por capas y animaciones», con las subtareas QUER-182 «Modelado y capas», QUER-183 «Animaciones» y QUER-184 «Composición de capas». Sprint 3 · H2 Tiempo y jugador.

GDD:
- **§6:** personalización inicial. «12 conjuntos» son trajes completos, corregido el 12 dic 2026.
- **§13:** dirección de arte, tamaño del jugador, direcciones, 12 fps, sombras, atlas y memoria, y animaciones del jugador.
- **§14:** lista de assets.

Dependencias:
- **spec 006:** exportación de sprites;
- **spec 007:** comprobaciones de calidad, láminas y revisión de arte;
- **spec 008:** arte en los mapas de prueba, jugador de prueba de 2 tiles, medición y sombra en el suelo;
- **spec 009:** la luz y los efectos tiñen también al jugador.

Carpeta fijada por el usuario: specs/jugador/ (no sigue la convención NNN-nombre).

Revisada el 12 dic 2026 tras la clarificación: las respuestas del dueño del producto están en los RF; el cómo, en «Decisiones para el plan»; lo que quedó sin resolver, en «Riesgos anotados».

## Contexto y objetivo
El jugador es la figura que más se ve en pantalla y la que el jugador hace suya. El GDD pide personalizarlo por capas, con 2 siluetas, 6 tonos de piel, 8 peinados con 6 colores de pelo y 12 conjuntos de ropa, y animarlo en 8 direcciones. Hoy el juego solo tiene un jugador de prueba de una pieza (spec 008) con reposo, caminar y correr.

Esta spec produce todo el catálogo del jugador, con el arte definitivo y por capas, y hace que el juego combine las capas en tiempo real.
- La piel y el pelo se producen una vez en grises. El juego los colorea con el color elegido y conserva su sombreado.
- Las herramientas son una capa más, en su nivel básico.
- Se producen 18 de las 19 animaciones del GDD. «Montar» queda para la spec del caballo.

Todavía no hay pantalla Crear personaje (QUER-46), herramientas de juego (QUER-47) ni energía (QUER-48). Por eso:
- el aspecto se elige con un selector del menú de depuración y no se guarda;
- reposo, caminar y correr siguen al movimiento, como hoy;
- las demás animaciones se ven con un visor del menú de depuración, en las láminas y en los GIF de revisión.

El arte del jugador es definitivo y va en los dos sabores. Solo el selector y el visor son de desarrollo.

Resultado visible (sabor dev): en el mapa grande el jugador es el definitivo. Desde el menú de depuración se cambian su silueta, piel, peinado, color de pelo y conjunto, y se reproduce cualquiera de sus animaciones en cualquiera de las 8 direcciones.

## Usuarios
- **El jugador** (indirecto en esta versión): más adelante elegirá su aspecto en Crear personaje y lo verá en todo el juego.
- **El equipo de arte y desarrollo:**
  - produce las capas;
  - comprueba en las láminas y en el mapa grande que las combinaciones encajan;
  - ajusta colores y duraciones en los datos de diseño.
- **El dueño del producto:**
  - revisa el arte (máximo 3 rondas);
  - mide los tiempos y el rendimiento en su móvil.
- **Las features siguientes**, que piden al jugador una animación y una dirección sin conocer sus capas:
  - Crear personaje (QUER-46);
  - Herramientas y acciones (QUER-47);
  - Energía (QUER-48);
  - el caballo.

## Historias de usuario
- HU-1. Como jugador, quiero elegir silueta, tono de piel, peinado, color de pelo y conjunto entre todas las opciones del GDD, para que el personaje se parezca a mí o a quien yo quiera. (QUER-45; la pantalla llega con QUER-46)
- HU-2. Como jugador, quiero que mi personaje se mueva con naturalidad en las 8 direcciones y haga cada tarea del campo con su gesto y su herramienta, para sentir que trabajo la granja. (QUER-45)
- HU-3. Como artista, quiero producir y revisar cada pieza (cuerpo, rasgos, ropa, pelo, herramienta) por separado, para corregir una sin volver a producir las demás. (QUER-182, QUER-183)
- HU-4. Como desarrollador, quiero pedir al jugador una animación y una dirección y que el juego componga las capas solo, para que las acciones futuras no dependan del arte. (QUER-184)
- HU-5. Como equipo, quiero ver cualquier aspecto y cualquier animación en el mapa grande desde el menú de depuración, para revisar el catálogo sin pantallas de juego. (QUER-45)

## Definiciones
- **Silueta:** una de las 2 complexiones del cuerpo. Las dos miden 2 tiles de alto (GDD §13).
- **Capa:** cada pieza del jugador que se dibuja por separado. Hay cinco tipos:

  | Capa | Una por… | ¿Se tiñe? |
  |---|---|---|
  | Cuerpo | silueta | Sí, con el tono de piel |
  | Rasgos (ojos y boca) | silueta | No |
  | Ropa | conjunto y silueta | No |
  | Pelo (incluye cejas y pestañas) | peinado y silueta | Sí, con el color de pelo |
  | Herramienta | herramienta (común a las dos siluetas) | No |

  No hay vello visible. En total son 52 capas: 2 cuerpos, 2 rasgos, 24 de ropa, 16 de pelo y 8 herramientas.
- **Conjunto:** un traje completo. No son prendas sueltas combinables.
- **Aspecto:** silueta + tono de piel + peinado + color de pelo + conjunto.
- **Aspecto por defecto:** silueta 1, conjunto 1, peinado 1, tono de piel 3 y color de pelo 3. Es el del jugador mientras no haya personaje creado (hasta QUER-46).
- **Rampa de color:** de 3 a 5 colores que convierten la luminosidad del gris de una capa en un color. Sirve para aclarar y para oscurecer (canas, rubio claro, piel clara) y conserva el sombreado. Cada tono de piel y cada color de pelo es una rampa.
- **Composición neutra:** las capas superpuestas sin teñir, en sus grises.
- **Render de referencia:** el jugador completo producido de una sola vez (todas sus capas juntas, en grises) para un aspecto, un clip, una dirección y un fotograma.
- **Clip:** una animación en una dirección. Los clips en bucle se repiten mientras dure el estado; los de una vez se reproducen hasta el final y vuelven a reposo.
- **Animaciones de esta spec:** las 19 del GDD §13 menos «montar», que llega con la spec del caballo. Son 18 en total.

  | Grupo | Animaciones | Tipo |
  |---|---|---|
  | Movimiento | reposo, caminar, correr, caminar sin energía | En bucle |
  | Tareas | cavar, sembrar, regar, cosechar, recoger, ordeñar, esquilar, cepillar, acariciar, cocinar | De una vez |
  | Comer | comer | De una vez |
  | Dormir | dormir | En bucle |
  | Gestos | gesto de hablar, celebrar | De una vez |

- **Herramienta de cada animación:**

  | Animación | Herramienta |
  |---|---|
  | cavar | azadón; también la pala, con los mismos gestos |
  | regar | regadera |
  | cosechar | hoz |
  | ordeñar | cubo |
  | esquilar | tijeras |
  | cepillar | cepillo |
  | recoger | cesta |
  | todas las demás | ninguna |

  La herramienta va en la mano derecha.

## Requisitos funcionales

### Catálogo y datos de diseño
- RF-1. EL SISTEMA ofrecerá todo el catálogo del GDD: 2 siluetas, 6 tonos de piel, 8 peinados, 6 colores de pelo y 12 conjuntos. Cualquier peinado y cualquier conjunto se podrán combinar con cualquier silueta, tono de piel y color de pelo.
- RF-2. EL SISTEMA leerá el catálogo desde los datos de diseño:
  - las siluetas, peinados, conjuntos y herramientas;
  - la rampa de cada tono de piel y de cada color de pelo;
  - el aspecto por defecto;
  - por cada animación: su duración, si es en bucle y su herramienta.
- RF-3. EL SISTEMA validará esos datos al cargarlos, con la misma validación en los dos sabores:
  - identificadores únicos;
  - el número de elementos que fija el GDD;
  - rampas de 3 a 5 colores válidos;
  - herramientas citadas que existen;
  - aspecto por defecto existente;
  - duraciones de las animaciones de una vez entre 0,6 y 1,2 s;
  - arte presente para cada capa y animación que lo necesita, comprobado contra el índice del arte que genera la producción (sin leer el arte de todas las capas al arrancar).

  Un catálogo inválido o vacío es un error de configuración que nombra el archivo, el campo y el motivo, nunca una pantalla en blanco.
- RF-4. EL SISTEMA leerá la velocidad de «caminar sin energía» de las reglas de los controles: 0,6 × la de caminar, es decir, 0,96 tiles/s.

### Arte por capas
- RF-5. EL SISTEMA dispondrá, para cada capa, de sus animaciones en las 8 direcciones, sin espejar ninguna, a 12 fotogramas por segundo.
  - El cuerpo, los rasgos, la ropa y el pelo tienen las 18 animaciones.
  - Cada herramienta tiene solo las animaciones que la usan.
- RF-6. EL SISTEMA producirá en grises la piel del cuerpo y todo el pelo. Los rasgos, la ropa y las herramientas se producirán con su color final.
- RF-7. Las capas cumplirán estas medidas:
  - **Altura (bloquea):** de la coronilla a la suela, sin peinado, en reposo, dirección s y primer fotograma, mide 2 tiles ± 5 % en las dos siluetas.
  - **Proporción de 7 cabezas (solo se informa):** está pendiente de validar con dirección (GDD §13).
- RF-8. Cada capa pasará las comprobaciones de calidad de la spec 007 (bloquean):
  - margen con el borde;
  - píxeles puros;
  - bloques lisos;
  - contorno oscuro;
  - salto al cerrar el bucle en las animaciones en bucle;
  - pivote en el centro.
- RF-9. EL SISTEMA comprobará la coherencia entre capas (bloquea). Todas las capas de una misma animación y dirección tendrán:
  - el mismo número de fotogramas;
  - la misma duración;
  - el mismo pivote;
  - el mismo lienzo, común a todas las capas.
- RF-10. EL SISTEMA no producirá sombra en los sprites del jugador: usará la sombra en el suelo de la spec 008.
- RF-11. CUANDO cambie una sola capa, EL SISTEMA volverá a producir solo esa capa. Después volverá a pasar la coherencia (RF-9) y la comparación con la referencia (RF-15) de las muestras que la usan.
- RF-12. EL SISTEMA dejará para la revisión de arte:
  - **GIF:** el aspecto por defecto en todas las animaciones, en las direcciones s y ne.
  - **Lámina de peinados:** cada peinado con cada color de pelo, sobre las dos siluetas, con el conjunto 1.
  - **Lámina de conjuntos:** cada conjunto sobre las dos siluetas, con el peinado 1.
  - **Lámina de tonos de piel:** cada tono sobre las dos siluetas.
  - **Láminas por capa:** todas sus animaciones en las 8 direcciones.

### Composición
- RF-13. EL SISTEMA dibujará las capas del jugador en el orden de cada fotograma y dirección que da la producción del arte, según la profundidad real de cada pieza. Así la herramienta o el pelo pueden pasar por delante y por detrás del cuerpo a mitad de un gesto.
- RF-14. EL SISTEMA aplicará a cada capa que se tiñe su rampa: la del tono de piel al cuerpo y la del color de pelo al pelo. Los rasgos, la ropa y las herramientas no se tiñen.
- RF-15. La composición neutra coincidirá con el render de referencia (bloquea). Se mide solo donde el alfa es mayor que 0:
  - **Diferencia media:** como mucho 2/255.
  - **Píxeles muy distintos:** como mucho el 1,25 % con diferencia mayor de 24/255 (era 1 %; subido el 24 dic 2026 en la 010f, T8: el borde suavizado de la ropa sobre la piel se compone distinto que en el render de una pieza y `summer` daba 1,07 %).
  - **Con pelo (010g, T7, aprobado por el dueño del producto el 28 dic 2026):** el pelo son miles de hebras con quitaruido y no da el mismo ruido solo que junto al cuerpo (en los píxeles de pelo la diferencia media es de 9/255 y en la ropa de 0,6), así que un aspecto con peinado tiene como mucho 3,6/255 de media y el 2,3 % de píxeles a más de 24/255; con pelo largo o trenza, que además se mete en el volumen de la ropa gruesa, 5,5/255 y el 5,3 %. Medidos con las 18 animaciones y un 20 % de margen (ver `specs/010g-jugador-peinados-herramientas/mediciones.md`). Los conjuntos sin pelo mantienen 2/255 y el 1,25 %.
  - **Muestra:** el aspecto por defecto y 2 aspectos fijos elegidos con semilla, en todas las animaciones y en las direcciones s y ne.
- RF-16. MIENTRAS se reproduce una animación, EL SISTEMA mostrará en todas las capas el mismo fotograma, sin desfase.
- RF-17. EL SISTEMA dibujará todas las capas en una sola posición, redondeada una vez al píxel físico (regla de la spec 008).
  - El jugador es una sola unidad de profundidad frente a animales y objetos: sus capas se dibujan seguidas.
  - Que una herramienta tape a un animal que está delante del jugador se acepta, como en cualquier sprite.
  - La luz y los efectos de la spec 009 se aplican encima de todo.
- RF-18. EL SISTEMA solo pedirá al jugador una animación y una dirección a través de un caso de uso. Quien la pida no conoce las capas. En una animación de una vez, el caso de uso informa de cuándo termina.
- RF-19. MIENTRAS el jugador se mueve o está quieto, EL SISTEMA elegirá la animación y la dirección:
  - reposo, caminar o correr, como en la spec 008;
  - caminar sin energía en vez de caminar cuando está activo el interruptor de depuración «sin energía» (RF-24). Hasta QUER-48 no hay otra fuente de energía.

  Además, el jugador se dibujará con la sombra en el suelo, el contorno y el orden de profundidad de la spec 008.
- RF-20. EL SISTEMA hará coincidir el paso de las piernas con la velocidad de cada animación de movimiento, con una tolerancia de ± 10 % (spec 007): caminar 1,6 tiles/s, correr 3,5 tiles/s y caminar sin energía 0,96 tiles/s.

### Carga y errores
- RF-21. CUANDO se abra un mapa con el jugador, EL SISTEMA cargará en la pantalla de carga las animaciones de movimiento del aspecto actual (reposo, correr y caminar, o caminar sin energía si está activo el interruptor) en las 8 direcciones. Las demás animaciones se cargarán al pedirlas, solo en la dirección pedida, y el caso de uso de RF-18 informará de cuándo empiezan. (Cambio del 12 dic 2026: cargar las 18 animaciones no cabe en el presupuesto de RNF-1; ver el plan.)
- RF-22. SI falta, no se puede leer o no se puede decodificar el arte de una capa del aspecto que se abre, ENTONCES EL SISTEMA registrará el error nombrando la capa y mostrará el error del mapa (spec 008), sin cerrarse.
- RF-23. SI falla la carga de un aspecto nuevo elegido en el selector, ENTONCES EL SISTEMA mantendrá el aspecto anterior, mostrará un aviso que no bloquea y registrará el error nombrando la capa.

### Herramientas de desarrollo (solo dev)
- RF-24. DONDE el sabor sea dev, EL SISTEMA ofrecerá en el menú de depuración:
  - un selector de silueta, tono de piel, peinado, color de pelo y conjunto para el jugador del mapa grande; los tonos se muestran con su muestra de color;
  - un visor que reproduce cualquiera de las 18 animaciones en cualquiera de las 8 direcciones;
  - el interruptor «sin energía».
- RF-25. CUANDO se confirme un aspecto en el selector, EL SISTEMA mostrará el aspecto nuevo sin salir del mapa en menos de 2 segundos.
  - Se mide en el móvil del dueño del producto, en modo de perfil, desde la confirmación hasta el primer fotograma con el aspecto nuevo.
  - En el emulador solo se informa.
- RF-26. DONDE el sabor sea dev, el visor funcionará así:
  - una animación de una vez se reproduce cada vez que se pide con su botón;
  - al terminar, el jugador vuelve a reposo en la misma dirección;
  - mover al jugador (joystick o tocar para ir) devuelve el control normal de RF-19.
- RF-27. EL SISTEMA no guardará el aspecto elegido en el selector: al abrir el juego, el jugador tendrá el aspecto por defecto.
- RF-28. DONDE el sabor sea prod, EL SISTEMA no mostrará el selector, el visor ni el interruptor. El catálogo y el arte del jugador sí estarán en prod; los sprites de prueba no.
- RF-29. Todos los textos visibles nuevos estarán en español y en inglés, con botones de 14 caracteres como máximo:
  - los tonos de piel se llamarán «Tono 1» a «Tono 6», sin referencias étnicas ni a comida;
  - los peinados, colores de pelo, conjuntos, herramientas, animaciones y etiquetas del selector y del visor tendrán su nombre.

## Requisitos no funcionales
- RNF-1. **Memoria.**
  - **Presupuesto:** las texturas del jugador cargadas no superarán 64 MB, incluida una animación pedida por demanda y lo que se esté preparando para ella. Se estiman como ancho × alto × 4 de cada atlas y caben en los 256 MB por zona de la spec 008.
  - **Cambio de aspecto (solo dev):** mientras se prepara un aspecto nuevo convive con el anterior (RF-23). Ese pico se mide y se informa, pero no es criterio.
  - **Liberación:** tras 3 cambios de aspecto seguidos y 2 s de espera, el contador de texturas vuelve a ± 10 % del valor inicial.
- RNF-2. **Rendimiento.**
  - **Dónde y cómo:** protocolo de la spec 008 en el móvil del dueño del producto, en modo de perfil, con pasadas alternas y sin mover la cámara (lección de la spec 009).
  - **Criterio:** con 30 animales, el p95 del tiempo de fotograma con el jugador por capas no sube más de 2 ms respecto del jugador de prueba de una pieza. Ese jugador de prueba se conserva solo en dev para esta medición.
  - **Valor absoluto:** frente a 16,6 ms se informa, pero no es criterio.
- RNF-3. **Coste de la producción del arte.**
  - Cada trabajo de producción dura como mucho 60 minutos. Excepción (24 dic 2026, decisión del dueño del producto en la 010f, T8; ajustada en la 010g, T7): los trabajos que juntan y comprimen las capas (`merge`, límite 360 minutos: con las 52 capas tardó 86 minutos en el CI) y que las revisan (`review`, límite 150) pueden pasar de 60 minutos, porque no renderizan. Cerrado en la 010g: ningún trabajo de render del catálogo pasó de 39 minutos.
  - El catálogo se reparte en trabajos en paralelo por capa.
  - Si el tiempo total del catálogo no cabe en 60 minutos de reloj, se informa y decide el dueño del producto.
- RNF-4. **Determinismo.** Producir dos veces una capa sin cambios da los mismos píxeles y los mismos datos (spec 006).
- RNF-5. **Testeabilidad.**
  - La elección de animación, la consulta del orden de capas y la elección de la rampa de cada capa se prueban sin dispositivo y con el tiempo inyectado.
  - Los tests comprueban que cada capa recibe la rampa que le toca.
  - Que el teñido «se vea natural» no lo verifica un test: lo juzga el dueño del producto en la revisión de arte (RNF-6).
- RNF-6. **Calidad de arte.** El dueño del producto revisa el arte en un máximo de 3 rondas, a partir de las láminas y GIF de RF-12 y del mapa grande. Aprueba también el teñido de piel y pelo en las 6 rampas de cada uno.
- RNF-7. **Sin dependencias nuevas.**

## Casos límite
- **El pelo largo pasa por delante y por detrás del cuerpo** al girar la cabeza o en un gesto: lo resuelve el orden por fotograma (RF-13) y lo comprueba RF-15.
- **La ropa tapa la piel o el pelo:** lo tapado no se ve, aunque la piel y el pelo estén teñidos.
- **Pelo canoso o rubio muy claro y piel muy clara u oscura:** la rampa aclara y oscurece, sin manchas planas y sin halo de otro color en los bordes.
- **Cambiar de aspecto a mitad de una animación:** la animación sigue en el mismo fotograma con las capas nuevas.
- **Pedir una animación que no está cargada:** el jugador sigue con la animación actual hasta que la nueva está lista y entonces empieza en su primer fotograma; el caso de uso avisa al empezar. Si su carga falla, se registra el error nombrando la capa y el jugador sigue como estaba.
- **Cambiar de animación a mitad de otra:** la nueva empieza en su primer fotograma. Si el movimiento interrumpe una animación de una vez, no queda ninguna capa de herramienta en pantalla.
- **Animaciones sin herramienta:** no se dibuja ninguna. En las que la llevan, se ve del primer fotograma al último.
- **Cavar con pala:** el mismo gesto que con el azadón, con la pala en la mano. Qué acción la usa lo decide QUER-47.
- **Una herramienta larga (azadón, hoz) se sale del margen del lienzo en alguna dirección:** la comprobación de margen falla y bloquea (ver Decisiones para el plan).
- **Segundo plano a mitad de una animación:** todas las capas se pausan juntas y siguen juntas al volver.
- **Un dato de diseño cita una capa o animación sin arte:** error de configuración (RF-3), no una capa vacía.
- **Catálogo vacío:** error de configuración, no un jugador invisible.

## Fuera de alcance
- La pantalla Crear personaje, el nombre del jugador y guardar el aspecto en la partida (QUER-46).
- Cambiar de conjunto durante el juego: llegará con su pantalla.
- Disparar las animaciones de tarea, comer, dormir y gestos desde acciones del juego (QUER-47, QUER-48 y las specs de cada sistema).
- La energía real; aquí solo hay el interruptor de depuración (QUER-48).
- Los niveles reforzado y maestro de las herramientas y su aspecto (QUER-47).
- «Montar» (paso y trote), el caballo y el ajuste del jinete a la silla: van en la spec del caballo.
- Espejar direcciones.
- Sombreros, gafas y accesorios fuera de los 12 conjuntos.
- Retratos 2D.
- Texturas comprimidas.

## Criterios de finalización
- Todos los RF tienen un test o una comprobación manual en el emulador, en horizontal y con el sabor dev.
- El catálogo completo se produce con todas las comprobaciones que bloquean en verde: RF-7, RF-8, RF-9, RF-15 y RF-20.
- Las láminas y GIF de RF-12 están disponibles para la revisión.
- El dueño del producto aprueba el arte y el teñido (máximo 3 rondas).
- La memoria (RNF-1), los tiempos (RF-25) y el rendimiento (RNF-2) se miden y constan en la validación.
- En el sabor prod hay arte y catálogo del jugador, pero no el selector, el visor, el interruptor ni los sprites de prueba.
- `flutter analyze` sin avisos, `flutter test` en verde y la cobertura mínima de la constitución cumplida. Los tests de la herramienta de exportación también pasan.
- En Jira: QUER-45 y sus subtareas QUER-182, 183 y 184 pasan a Listo con el enlace a la PR.

## Decisiones para el plan (resueltas el 12 dic 2026 por el dueño del producto)
- **Producción:** el arte se produce con la herramienta de la spec 006, en Blender, en el CI.
  - Un trabajo por capa, en una matriz en paralelo, con un límite de 60 minutos cada uno.
  - El orden de capas de cada fotograma y dirección se exporta desde Blender según la profundidad real.
- **Lienzo:** común de 1024 para todas las capas. Si una herramienta se sale del margen, el CI falla y el plan sube el lienzo de todas las capas a la vez.
- **Teñido:** mapa de degradado aplicado con un fragment shader de Flutter, sin dependencias nuevas. Las rampas van en los datos de diseño (luminancia → color).
- **Datos:**
  - la velocidad sin energía va en `controls_rules.json`;
  - el catálogo va en un JSON de datos de diseño con su esquema;
  - las duraciones de las animaciones de una vez las propone el plan en una tabla, a 12 fps, entre 0,6 y 1,2 s por animación. El dueño del producto la aprueba en el plan y después pasa a los datos.
- **Capas de la arquitectura:**
  - en domain: la elección de animación, la consulta del orden de capas y qué rampa toca a cada capa;
  - en lib/game: solo dibujar y aplicar el shader;
  - en data: la carga del catálogo, con un caso de uso que devuelve Either. Tests de éxito, error y vacío (catálogo vacío → Failure).
- **Prod:** la comprobación de prod del CI solo excluye los sprites de prueba. El arte del jugador definitivo entra en prod.
- **Aviso al fallar un aspecto (RF-23):** texto en ARB y registro con AppLogger.
- **Comprobaciones bloqueantes** del CI: altura, calidad, coherencia, referencia y zancada.

## Riesgos anotados (sin resolver)
- **Memoria (RNF-1).** 52 capas a 1024 en 8 direcciones y 18 animaciones. Del aspecto cargado, el cuerpo, los rasgos, la ropa y el pelo tienen las 18 animaciones y las herramientas solo las suyas. El jugador de prueba de la 008 ocupaba unos 7 MiB con 3 animaciones de una sola pieza. Un aspecto con 4 capas completas y 18 animaciones podría superar los 64 MB. Si pasa, el plan debe proponer cómo reducirlo sin texturas comprimidas (que están fuera de alcance) o volver a preguntar. **Resuelto en el plan (12 dic 2026):** cargar las 18 animaciones no cabe. Se combinan las capas de cada clip en un atlas al cargar y solo el movimiento queda siempre cargado (RF-21 cambiado), con ≈ 44 MiB estimados; un piloto lo mide antes del catálogo.
- **Tiempo de CI (RNF-3).** El jugador de prueba tardó 64 minutos con 3 animaciones a 1024. Hay que repartir mucho para que cada trabajo dure 60 minutos o menos, y el total del catálogo puede llevar horas.
- **Teñido natural.** Puede que las rampas no den un pelo creíble en todos los colores. Se juzga en la revisión de arte, con un máximo de 3 rondas.
- **Velocidad sin energía.** Si QUER-48 la cambia, hay que volver a producir «caminar sin energía» en todas las capas. El dueño del producto lo acepta.
- **Proporción de 7 cabezas.** Está pendiente de validar con dirección. Si se confirma otra, habría que rehacer las capas.
- **Nombres de peinados, colores de pelo, conjuntos y herramientas.** Aprobados con el plan el 12 dic 2026.
- **Tamaño de la app y del repositorio** (añadido el 12 dic 2026). El catálogo completo serían unos 1,3 GB de PNG, y el arte del jugador va en prod (Google Play admite 200 MB en la descarga base). El arte solo se versiona tras la aprobación final; el formato de entrega se decide con las cifras del piloto del plan.
