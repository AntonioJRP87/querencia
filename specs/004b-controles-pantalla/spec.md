# Spec 004b — Controles y cámara: juego y pantalla
Estado: implementada

Parte de la spec 004 (dividida en 004a y 004b el 3 dic 2026). Los números de RF, HU y RNF son los de la spec maestra (specs/004-controles-camara/spec.md), que sigue siendo la referencia.
Sincronizada el 4 dic 2026 con el cambio de la maestra (spec 005): hueco del botón de acción como interfaz. Las tareas no se reabren: el cambio de código va en el plan de la 005.
Jira: QUER-35 (156, 157, 158) y QUER-36 (159, 160), en pantalla. GDD: secciones 5, 8, 12 y 19.5.
Dependencias: requiere 004a integrada en develop (reglas, mapas escalonados, casos de uso y servicios).

## Contexto y objetivo
Segunda de dos partes. Construye con la lógica de 004a el mapa grande de prueba (escalonado, 48 columnas por 36 filas), el juego con el joystick, «tocar para ir», la marca de destino, el jugador y el perro de prueba y la cámara que los sigue; el Bloc y la pantalla (con su interruptor del lado del joystick y el error del mapa), la carga de reglas y mapa, y todo el cableado solo para el sabor dev.

Resultado visible: en dev, un botón en la pantalla de prueba abre el mapa grande. El jugador de prueba se mueve con el joystick que aparece bajo el pulgar o tocando el suelo; la cámara lo sigue con retraso y se detiene en los bordes; el perro de prueba lo sigue a 2-3 tiles. En prod no hay nada de esto.

## Usuarios
Los de la spec maestra: equipo de desarrollo y diseño, y el jugador (indirecto).

## Definiciones
- **Mapa grande de prueba:** mapa de 48 columnas por 36 filas de tiles, rectangular en pantalla, con arte provisional y obstáculos, solo del sabor dev. Es distinto del mapa de prueba de 12 × 12 de la spec 003, que no se toca. No es una zona del juego.
- **Jugador de prueba:** el objeto de prueba de la spec 003 haciendo de jugador. Provisional: se sustituirá por el jugador real.
- **Perro de prueba:** segundo objeto de prueba, distinto del jugador de prueba, que hace de perro. Provisional: se sustituirá por el perro real.
- **Inclinación del joystick:** distancia del mando al centro de la base, de 0 % (en reposo) a 100 % (en el borde de la base).
- **Caminar y correr:** los dos estados de movimiento del jugador. Correr es más rápido que caminar.
- **Ruta de «tocar para ir»:** camino que el jugador recorre solo hasta el punto tocado.
- **Zona central:** rectángulo centrado en la pantalla que ocupa el 50 % del ancho y el 50 % del alto del lienzo.
- **Mantener o arrastrar:** el dedo lleva apoyado 200 ms o más, o se ha alejado más de 8 dp del punto donde se apoyó. Es lo que hace aparecer el joystick.
- **Toque corto:** el dedo se levanta antes de 200 ms sin haberse alejado más de 8 dp (en línea recta) del punto donde se apoyó. Con exactamente 200 ms ya es mantener; con exactamente 8 dp sigue siendo un toque corto (mantener o arrastrar es más de 8 dp).
- **Zona transitable:** parte del mapa grande por donde pueden moverse el jugador de prueba y el perro de prueba.
- **Borde no transitable:** franja decorativa (árboles o maleza de prueba) que rodea la zona transitable y que no se puede pisar. Se dibuja, pero nadie entra en ella.
- **Rectángulo de cámara:** el rectángulo, alineado con la pantalla, dentro del cual puede estar lo que muestra la cámara. Está entero dentro de la parte dibujada del mapa (zona transitable más borde), de modo que nunca muestra vacío, y contiene toda la zona transitable.
- **Lado del joystick:** izquierda (por defecto) o derecha. El joystick aparece en la mitad inferior de ese lado.
- **Hueco del botón de acción:** zona de 96 × 96 dp en la esquina inferior del lado contrario al joystick, reservada para el botón de acción de la spec 005. Es interfaz, no suelo: lo que se toca dentro del hueco entero (no solo dentro del círculo del botón) no cuenta como un toque en el suelo.
- **Gesto de movimiento:** el que mueve al jugador de prueba: manejar el joystick o «tocar para ir». Pulsar un botón de la interfaz, como el de acción, no lo es.

## Requisitos funcionales
### Lado del joystick

- RF-11. DONDE el sabor sea dev, EL SISTEMA ofrece un interruptor provisional para colocar el joystick a la izquierda o a la derecha. La opción definitiva irá en Ajustes, en una spec posterior.

### Tocar para ir (QUER-157)

- RF-41. CUANDO empieza una ruta de «tocar para ir», EL SISTEMA muestra una marca en el punto de destino que va a alcanzar el jugador de prueba (el punto libre ya resuelto según RF-19 y RF-20, no el punto exacto tocado si era imposible).
- RF-42. CUANDO el jugador de prueba llega al destino, o la ruta se cancela o se sustituye, EL SISTEMA retira la marca; si la ruta se sustituye, la nueva marca aparece en el nuevo destino. Nunca hay más de una marca a la vez, y no hay marca sin ruta en curso (tampoco si no existe camino, RF-21).

### Objetos de prueba (QUER-156 a 160)

- RF-31. DONDE el sabor sea dev, EL SISTEMA ofrece abrir el mapa grande de prueba desde la pantalla de prueba, además del mapa de 12 × 12 que ya existe.
- RF-33. DONDE el sabor sea dev, EL SISTEMA muestra el jugador de prueba y el perro de prueba, ambos con una marca visible que los identifica como provisionales, distinta entre sí, y diferente del aspecto de los objetos definitivos.
- RF-36. EL SISTEMA ordena en pantalla al jugador de prueba y al perro de prueba con los objetos del mapa con la misma regla de profundidad de la spec 003: lo más cercano a la cámara se dibuja delante.
- RF-37. DONDE el sabor sea dev, EL SISTEMA deja en el mapa de 12 × 12 el arrastre con el dedo como hasta ahora; en el mapa grande el objeto de prueba solo se mueve con el joystick y «tocar para ir».
- RF-38. DONDE el sabor sea prod, EL SISTEMA no incluye el mapa grande, ni los objetos de prueba, ni el interruptor del lado del joystick, ni el acceso desde la pantalla de prueba.

### Mapa no válido

- RF-39. SI el mapa grande de prueba no es válido, ENTONCES EL SISTEMA se comporta como con el mapa de 12 × 12: en dev, pantalla de error con el archivo, la capa y el motivo de cada problema.

También se verifican en pantalla, con su lógica ya hecha en 004a: RF-1 a RF-10, RF-12 a RF-30, RF-32, RF-34, RF-35 y RF-40. Sus textos están en la spec maestra y en 004a.

## Requisitos no funcionales
- RNF-1. Rendimiento: 60 fps con el mapa grande, el joystick y la cámara en movimiento, medido en modo profile en el emulador.
- RNF-2. Carga: el mapa grande se abre en menos de 2 segundos (objetivo de carga de zona del GDD, sección 15).
- RNF-3. Respuesta: el joystick aparece en la imagen siguiente a cumplirse mantener o arrastrar, y el jugador empieza a moverse en esa misma imagen. La marca de destino aparece en la imagen siguiente a empezar la ruta.
- RNF-5. Textos: los textos visibles nuevos (interruptor del lado, botón para abrir el mapa grande, etc.) están en español e inglés con las mismas claves, caben con el texto al 150 % y los de las herramientas de dev no tienen límite de longitud.
- RNF-6. Solo horizontal, con la zona segura y los tamaños táctiles de la sección 19.0 del GDD.
- RNF-7. Sustituibilidad: sustituir los objetos de prueba por el jugador y el perro reales no exige cambiar el joystick, «tocar para ir» ni la cámara.

## Casos límite
Los de la spec maestra (specs/004-controles-camara/spec.md, sección «Casos límite»); cada uno se comprueba en la parte donde está su lógica o su pantalla.

## Fuera de alcance
Lo de la spec maestra, y además lo que es de la otra parte.

## Criterios de finalización
- Los de la spec maestra, sección «Criterios de finalización» (todos ellos, en el emulador en horizontal con el sabor dev).
- Cada RF de esta parte con su test (Bloc, widget y juego) y lo que no se pueda testear, como comprobación manual.
- `flutter analyze` sin avisos, `flutter test` en verde y cobertura dentro de los mínimos.
- En prod no hay mapa grande, ni objetos de prueba, ni interruptor, ni acceso (test del grafo de `main_prod`).
- Al terminar: QUER-35 y QUER-36 y sus subtareas (156-160) pasan a Listo con el enlace a las PR de 004a y 004b, y la spec maestra 004 pasa a `Estado: implementada`.

## Dudas abiertas
Ninguna.
