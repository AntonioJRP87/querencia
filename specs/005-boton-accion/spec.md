# Spec 005 — Botón de acción contextual y contorno del objetivo
Estado: aprobada

Jira: QUER-37 (161 detección de objetivo, 162 widget del botón, 163 resaltado del objetivo). GDD: sección 12 («Acción contextual» y «Objetivo de la acción») y sección 19.5 (botón de acción y «Objeto seleccionado»). Referencia visual: docs/pantallas/05-hud.png.
Dependencias: spec 004 integrada en develop (controles, cámara, perro de prueba y el hueco del botón de acción), con el cambio del 4 dic 2026 sobre RF-5, RF-18 y RF-40 (el hueco es interfaz y pulsar el botón no es un gesto de movimiento). El código de ese cambio (clasificador de toques y juego de controles) va en el plan de esta spec.

## Contexto y objetivo
En el juego, el jugador hace casi todo con un único botón grande en la esquina que deja libre el joystick: el botón dice qué va a hacer («Entrar», «Recoger», «Acariciar»…) según lo que tiene delante, y un contorno dorado sobre ese objeto le muestra sobre qué lo hará. Así se entiende la acción sin menús.

Esta spec es el prototipo de esa pieza dentro del mapa grande de prueba (sabor dev), con los objetos de prueba. Ocupa el hueco que la spec 004 dejó libre. Todavía no hay herramientas, huerto, animales ni energía, así que **pulsar el botón no cambia el mundo**: solo da una confirmación visual y deja constancia en el registro. Lo que se valida aquí es que el objetivo correcto se detecta, el botón cambia de texto e icono y el contorno rodea lo que el botón va a afectar.

Para poder probar «Recoger» se añade al mapa grande un objeto silvestre de prueba (una seta). «Recoger» es para objetos, no para el suelo (GDD 19.5).

Resultado visible: en dev, en el mapa grande, el jugador de prueba se acerca a la casa y el botón dice «Entrar» con la casa rodeada de dorado; junto a la seta dice «Recoger»; con el perro delante y a alcance dice «Acariciar»; sin nada delante se ve al 50 % con «Usar».

## Usuarios
- El equipo de desarrollo y diseño, que prueba la detección y el aspecto antes de que existan las acciones reales.
- El jugador (indirecto): lo que se construye aquí es la base del botón definitivo.

## Historias de usuario
- HU-1. Como jugador, quiero que el juego detecte lo que tengo delante para saber qué puedo hacer sin abrir menús.
- HU-2. Como jugador, quiero que el botón de acción cambie de texto e icono según lo que tengo delante para saber qué va a pasar si lo pulso.
- HU-3. Como jugador, quiero ver un contorno dorado alrededor del objeto afectado para estar seguro de sobre qué voy a actuar.
- HU-4. Como desarrollador, quiero poder ajustar los alcances, el ángulo, el margen y los textos sin tocar el código para afinar la sensación con jugadores reales.

## Definiciones
- **Jugador de prueba, perro de prueba, objetos de prueba (casa, árbol), mapa grande, lado del joystick, hueco del botón de acción y gesto de movimiento:** los de la spec 004.
- **Seta:** objeto silvestre de prueba añadido al mapa grande, sin colisión, que da la acción «Recoger».
- **Huella de un objeto:** lo que ocupa en el suelo. Es su polígono de colisión; si no tiene (el perro de prueba y la seta), un círculo de 0,5 tiles de radio alrededor de su base.
- **Punto más cercano:** el punto de la huella más cercano a la base del jugador de prueba. Si la base del jugador está dentro de la huella, la distancia es 0 y ese objeto es un objetivo válido sea cual sea la dirección de mirada.
- **Dirección de mirada:** la dirección del último desplazamiento real del jugador de prueba (no la pedida), con el joystick o con una ruta. No cambia si el jugador no avanza (choca con un muro, o el joystick está por debajo del 10 % de inclinación). Al abrir el mapa grande se reinicia siempre a «abajo en la pantalla».
- **Alcance:** distancia máxima, en tiles, entre la base del jugador de prueba y el punto más cercano de la huella. Valores iniciales: 1,5 tiles y 2 tiles para animales y perro. El límite es inclusivo (distancia ≤ alcance).
- **Cono de mirada:** sector centrado en la dirección de mirada, de 90° de abertura total. Un objeto está dentro si el punto más cercano forma con la dirección de mirada un ángulo de 45° o menos a cada lado (inclusivo). Distancia y cono usan el mismo punto.
- **Delante:** dentro del alcance y del cono.
- **Objetivo:** el objeto con acción que está delante y, si hay varios, el de menor distancia al punto más cercano. Se consideran empatados los que difieren menos de 0,05 tiles; entre ellos gana el que está más abajo en la pantalla. El jugador de prueba nunca es su propio objetivo.
- **Acción del botón:** lo que el botón ofrece para el objetivo. En esta versión: casa → «Entrar»; seta → «Recoger»; perro de prueba → «Acariciar»; sin objetivo → «Usar». El árbol de prueba no tiene acción: no cuenta como objetivo.
- **Margen de cambio:** 0,25 tiles. El objetivo actual se mantiene mientras siga delante, salvo que otro objeto esté más cerca por más de ese margen.
- **Intervalo mínimo de cambio:** 150 ms. El objetivo no cambia (de un objeto a otro, a ninguno o desde ninguno) más de una vez cada 150 ms.
- **Cambio real:** cambia el objeto que es el objetivo.
- **Contorno del objetivo:** línea de 2 dp, dorada de la paleta de la guía de estilo (docs/guia-estilo.pdf), al 100 % de opacidad, alrededor del sprite entero del objetivo.
- **Botón de acción:** círculo de 88 dp con icono y el texto debajo, centrado en el hueco de 96 × 96 dp. Su área táctil es el hueco completo, bordes incluidos.
- **Estado «Usar»:** el del botón cuando no hay objetivo: al 50 % de opacidad, con el icono de la herramienta activa y el texto «Usar». Como todavía no hay herramientas, el icono es uno provisional y genérico, marcado como provisional. Se puede pulsar.
- **Pulsar el botón:** apoyar el dedo dentro del hueco (el botón se hunde, 80 ms) y levantarlo dentro del hueco; la acción se ejecuta al levantar.

## Requisitos funcionales
### Detección del objetivo (QUER-161)
- RF-1. MIENTRAS el jugador de prueba está en el mapa grande, EL SISTEMA calcula el objetivo según los alcances, el cono, la dirección de mirada y las huellas, y lo recalcula en el siguiente fotograma tras actualizarse la posición del jugador de prueba, la del perro de prueba o la dirección de mirada.
- RF-2. CUANDO hay varios objetos delante, EL SISTEMA elige el de menor distancia al punto más cercano, salvo lo que mantenga RF-3; los que difieren menos de 0,05 tiles se consideran empatados y gana el más bajo en la pantalla.
- RF-3. MIENTRAS el objetivo actual sigue delante, EL SISTEMA lo mantiene, salvo que otro objeto esté más cerca por más del margen de cambio. EL SISTEMA no cambia de objetivo más de una vez cada 150 ms.
- RF-4. SI no hay ningún objeto con acción delante (incluido el caso de que el único objeto delante sea un árbol de prueba), ENTONCES EL SISTEMA considera que no hay objetivo.
- RF-5. EL SISTEMA actualiza el botón y el contorno en el mismo fotograma en que cambia el objetivo, de modo que nunca se vea un contorno sin el botón que le corresponde ni al revés.
- RF-6. CUANDO el jugador de prueba se detiene o no avanza (muro, joystick por debajo del 10 %), EL SISTEMA mantiene la dirección de mirada que tenía.
- RF-7. CUANDO una ruta de «tocar para ir» termina sobre un objeto, EL SISTEMA gira al jugador de prueba hacia él, de modo que, si está a alcance y tiene acción, es el objetivo.
- RF-8. CUANDO se abre el mapa grande, EL SISTEMA reinicia la dirección de mirada a «abajo en la pantalla» y no conserva ningún objetivo de una sesión anterior.
- RF-9. CUANDO una ruta se cancela a medias o termina sin tramo, EL SISTEMA deja la dirección de mirada del último desplazamiento real.
- RF-10. EL SISTEMA toma el alcance de cada objeto, la abertura del cono, el margen, el intervalo mínimo y la acción de cada tipo de objeto de los datos de diseño.

### Botón de acción (QUER-162)
- RF-11. DONDE el sabor sea dev, EL SISTEMA muestra el botón de acción dentro del mapa grande, en el hueco de 96 × 96 dp de la esquina inferior del lado contrario al joystick.
- RF-12. CUANDO se cambia el lado del joystick, EL SISTEMA pasa el botón al hueco del lado contrario.
- RF-13. CUANDO hay objetivo, EL SISTEMA muestra el botón a plena opacidad con el icono y el texto de la acción de ese objetivo.
- RF-14. CUANDO no hay objetivo, EL SISTEMA muestra el botón en estado «Usar».
- RF-15. CUANDO el objetivo cambia, EL SISTEMA cambia el icono y el texto del botón sin dejar un estado intermedio visible.
- RF-16. CUANDO el jugador apoya el dedo en el hueco, EL SISTEMA hunde el botón durante 80 ms. CUANDO levanta el dedo dentro del hueco, EL SISTEMA ejecuta la acción: parpadea 150 ms el contorno del objetivo que se veía al pulsar y registra en el log, en nivel debug, `action=<id> target=<objectId|none>`. Una pulsación mantenida ejecuta una sola acción, al soltar, sin repetir.
- RF-17. EL SISTEMA no cambia el mundo con la acción, no cancela la ruta ni el movimiento en curso y no mueve al jugador (pulsar el botón no es un gesto de movimiento).
- RF-18. CUANDO el jugador pulsa el botón en estado «Usar», EL SISTEMA da la misma confirmación visual del botón, sin contorno que parpadee, y registra `action=<id de Usar> target=none`. El estado gris de acción imposible es de otra spec y será distinto de «Usar».
- RF-19. MIENTRAS un dedo está en el joystick, EL SISTEMA permite que otro dedo pulse el botón; un toque sobre el hueco nunca es «tocar para ir» ni inicio del joystick (RF-5 y RF-40 de la spec 004).
- RF-20. SI dos dedos están en el botón, ENTONCES EL SISTEMA cuenta solo el primero. SI un dedo entra en el hueco deslizando desde fuera, ENTONCES no pulsa. SI un dedo empieza en el botón y sale del hueco, ENTONCES se descarta, sin acción, y el botón deja de estar hundido.
- RF-21. EL SISTEMA muestra los textos del botón en español e inglés desde los archivos de traducción, con un máximo de 14 caracteres cada uno, y los actualiza al momento si cambia el idioma.
- RF-22. SI cambia el tamaño de la pantalla o se pasa de una orientación horizontal a la otra, ENTONCES EL SISTEMA mantiene el botón dentro de la zona segura (32 dp en los lados, 8 dp arriba y abajo), sin solaparse con el joystick, conserva el objetivo y cancela una pulsación en curso sin registrarla.

### Contorno del objetivo (QUER-163)
- RF-23. MIENTRAS hay objetivo, EL SISTEMA dibuja el contorno dorado alrededor del sprite entero de ese objeto (casa, seta o perro de prueba), y solo de ese. Si el objetivo queda tapado por el botón o el borde de la pantalla, el contorno se dibuja igual.
- RF-24. CUANDO no hay objetivo o cambia, EL SISTEMA retira el contorno anterior en ese mismo fotograma; nunca hay más de un contorno.
- RF-25. EL SISTEMA dibuja el contorno con la misma regla de profundidad que el objeto, y lo hace seguir al perro de prueba cuando éste se mueve.
- RF-26. SI el objetivo desaparece del mapa o se recarga el mapa, ENTONCES EL SISTEMA retira el contorno y deja el botón en «Usar».

### Mapa, entorno y datos
- RF-27. DONDE el sabor sea dev, EL SISTEMA incluye en el mapa grande una seta de prueba en un lugar accesible, a la vista del inicio del jugador o cerca de la casa, sin colisión.
- RF-28. DONDE el sabor sea prod, EL SISTEMA no incluye el botón de acción, el contorno ni la seta (están en el mapa grande, que es solo dev).
- RF-29. CUANDO la app pasa a segundo plano, EL SISTEMA no deja el botón pulsado y, al volver, recalcula el objetivo.
- RF-30. SI los datos de diseño no son válidos (algún alcance ≤ 0, abertura del cono fuera de 1–360°, margen < 0, una acción sin texto o con más de 14 caracteres), ENTONCES EL SISTEMA muestra en dev la pantalla de error del mapa (RF-39 de la spec 004), con el motivo de cada problema, y un test del CI falla con datos así.

## Requisitos no funcionales
- RNF-1. Todos los textos visibles están en español e inglés, con las mismas claves.
- RNF-2. Los 60 fps del mapa grande se mantienen con el botón y el contorno activos.
- RNF-3. El botón mide al menos 48 × 48 dp de zona táctil (el hueco es de 96 × 96 dp).
- RNF-4. El contorno y el botón respetan la guía de estilo (papel, marrón y dorado de la paleta).

## Casos límite
- El jugador de prueba junto a la casa y al árbol a la vez: solo la casa puede ser objetivo; el árbol no cuenta.
- Casa y seta con distancias que difieren menos de 0,05 tiles dentro del cono: gana la más baja en la pantalla.
- Distancia exacta igual al alcance, o ángulo exacto de 45°: el objeto está delante.
- El perro de prueba se acerca al límite del alcance (2 tiles): al estar a ≤ 2 tiles de su huella y en el cono, es objetivo; si sale, el objetivo se mantiene mientras siga delante y cambia a lo sumo cada 150 ms.
- El perro de prueba está justo detrás del jugador: no es objetivo hasta que quede dentro del cono.
- El jugador cambia de dirección sin avanzar (empuja contra un muro o el joystick está por debajo del 10 %): la dirección de mirada no cambia.
- El jugador de prueba empieza la sesión sin haberse movido: mira hacia abajo en la pantalla y puede haber objetivo si hay algo delante en el punto de inicio.
- El jugador dentro de la huella de un objeto (distancia 0): ese objeto es objetivo válido.
- El objeto está dentro del alcance pero detrás de un muro: se considera delante igualmente; esta spec no mide visibilidad.
- Objeto grande (la casa): la distancia es al punto más cercano de su huella y el contorno rodea el sprite entero.
- El jugador pulsa el botón y el objetivo cambia justo después de apoyar: se ejecuta la acción del objetivo que se veía al pulsar.
- Dos pulsaciones muy seguidas: dos acciones y dos registros; el contorno no acumula parpadeos.
- El dedo del joystick se levanta mientras otro dedo mantiene pulsado el botón: el botón sigue pulsado hasta que se levanta ese dedo.
- Un toque corto en el hueco: es una pulsación del botón, nunca «tocar para ir» (RF-40 de la spec 004). Lo mismo si el botón está en estado «Usar».
- El joystick a la derecha: el botón queda abajo a la izquierda y nada más ocupa el lado del joystick.
- Giro de pantalla (paso de una orientación horizontal a la otra) o cambio de tamaño con el botón pulsado: se conserva el objetivo y se cancela la pulsación sin registro.
- El mapa grande se abre y se cierra varias veces: no quedan botones, contornos ni objetivos de la sesión anterior, y la mirada vuelve a «abajo».
- Mapa sin ningún objeto con acción (vacío): el botón queda en «Usar» y no hay contorno.
- Datos inválidos (error): ver RF-30; el juego no arranca con el botón a medias.
- Cambio de idioma con la pantalla abierta: los textos del botón se actualizan al momento.
- Ruta cancelada a medias o sin tramo: la mirada se queda en el último desplazamiento real (RF-9).

## Fuera de alcance
- Las acciones reales (cavar, sembrar, regar, cosechar, ordeñar, esquilar, cepillar, llenar, limpiar, segar, hablar, montar, dormir, cocinar, comprar) y las filas del GDD que no son «Entrar», «Recoger», «Acariciar» y «Usar»: llegarán con sus entidades (huerto, animales, vecinos, caballo, cama, cocina, tienda).
- El estado gris y los avisos de acción imposible («La regadera está vacía…», «No tienes energía suficiente.»): no hay herramientas ni energía todavía.
- La barra de herramientas, las herramientas y sus iconos definitivos; los iconos de esta spec son provisionales.
- Entrar de verdad en un edificio, recoger de verdad la seta, cambiar de zona o abrir pantallas al pulsar.
- Las burbujas sobre los animales, las fichas al tocar un animal o al perro, el menú rápido del perro, las recompensas que vuelan a la mochila y las notas del perro.
- El resto del HUD (bandas superiores, energía, monedas, botones de menú).
- Sonido, vibración y animaciones definitivas del botón; el aspecto final del contorno lo decide arte.
- Visibilidad o línea de vista: la detección no tiene en cuenta muros ni obstáculos entre medias.
- El botón en el mapa de 12 × 12 de la spec 003 y en prod.
- Pulsación larga con significado propio (menús, repetición).

## Criterios de finalización
- Cada RF tiene su comprobación: lo que se pueda, con tests automáticos (detección y elección del objetivo con los casos de borde: alcance exacto, ángulo exacto, empate de 0,05, margen de 0,25, intervalo de 150 ms, distancia 0; datos inválidos, vacío y éxito); el resto, comprobación manual en el emulador en horizontal con el sabor dev.
- En el emulador en horizontal, con el mapa grande: acercándose a la casa el botón dice «Entrar» y la casa tiene contorno dorado; junto a la seta, «Recoger»; sin nada delante, «Usar» al 50 % y sin contorno; junto al árbol, «Usar».
- Acercándose al perro de prueba (que se mueve solo cuando el jugador está a más de 3 tiles) se puede conseguir «Acariciar» con el contorno en el perro.
- Con el joystick a la derecha el botón está a la izquierda; con un dedo en el joystick otro dedo pulsa el botón; pulsarlo no cambia el mundo ni detiene el movimiento; los toques en el hueco no mueven al jugador.
- Medido en modo profile en el emulador: 60 fps con el botón y el contorno activos.
- En prod no hay botón, contorno ni seta.
- `flutter analyze` sin avisos, `flutter test` en verde y cobertura dentro de los mínimos (80 % domain, 60 % global).
- Jira: QUER-37 y sus subtareas (161-163) pasan a Listo tras mergear la PR.

## Dudas abiertas
Resueltas por el usuario (4 dic 2026) tras la clarificación: los valores, la huella y la medida de la distancia, los límites inclusivos, el empate, el margen y el intervalo, la mirada, la ejecución al levantar, el log, el aspecto, el área táctil, el perro (alcance de 2 tiles), la seta y los casos límite anteriores. El GDD (sección 12) recoge ya el objetivo de la acción. La spec 004 se ha ajustado (RF-5, RF-18 y RF-40) y los toques en el hueco se ignoran ya, aunque el botón todavía no exista.

Interpretaciones aplicadas al redactar, a vigilar en el plan y las pruebas:
- «Mientras siga a alcance» del GDD se ha leído como «mientras siga delante» (alcance y cono).
- El intervalo mínimo de 150 ms se aplica a cualquier cambio del objetivo, también a quedarse sin objetivo o a pasar a tener uno.
- Los requisitos RNF-3 y RNF-5 de la versión anterior (el tiempo viene del fotograma; detección probable sin pantalla) son de implementación y pasan al plan.

Ninguna duda abierta pendiente.
