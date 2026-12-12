# Querencia: documento de diseño del juego (móvil)

Dec 1, 2026 · @Antonio Jesús

**Todo lo de este documento forma parte de la versión 1.0**: el jugador puede hacer de todo desde el primer lanzamiento. Lo que queda para después está en la sección 3.

## 1. Decisiones cerradas

Estas decisiones no se vuelven a discutir en diseño. Las marcadas como "propuesta" las he tomado yo para evitar dudas y se pueden cambiar (ver sección 18).

| Tema | Decisión |
| --- | --- |
| Alcance | Todo lo de este documento va en la versión 1.0 |
| Plataformas | Android e iOS a la vez, solo en horizontal (no hay modo vertical), un jugador, funciona sin conexión |
| Estilo visual | 2D con aspecto 3D, semirrealista pintado: modelos 3D renderizados a sprites con cámara isométrica fija |
| Tiempo | Hora y calendario reales del dispositivo. Las estaciones siguen el calendario real |
| Animales | 5 especies: gallina, oveja, vaca, cerdo y caballo |
| Perro | 6 razas. Se elige un cachorro al empezar |
| Muerte | Completa, con modo suave opcional |
| Historia | Sandbox con hilo suave (cartas) más historia principal guiada de 5 capítulos |
| Pueblo | 8 vecinos con nombre, horario y mini-historias |
| Monetización | Sin decidir. El diseño no la presupone (sección 18) |
| Idiomas | Español e inglés desde el primer día |
| Nombre y moneda | El juego se llama Querencia. La moneda, provisionalmente, "monedas" |
| Perro y muerte (propuesta) | El perro solo muere de vejez, nunca por descuido ni depredadores, tampoco en modo normal |
| Animales y carne (propuesta) | No existe el sacrificio ni la carne. Los animales sobrantes se dan en adopción |

## 2. Visión y pilares

**Título:** Querencia. Es la palabra española para el lugar donde uno se siente en casa y al que siempre vuelve, como el jugador a su cabaña, sus animales y su perro. Subtítulo para tiendas: "Querencia: vida en el campo" en español y "Querencia: A Country Life" en inglés.

Un simulador de vida rural en 2D con aspecto 3D para móvil. El jugador hereda una cabaña en el campo, cuida un huerto y unos animales que viven su vida completa, y lo hace siempre acompañado de su perro. El mundo funciona con la hora y las estaciones reales.

**Fantasía del jugador:** "Tengo mi cabaña en el campo, mis animales me conocen y mi perro me sigue a todas partes. Cada vez que entro pasa algo pequeño que me importa."

### Pilares de diseño

1. **Todo ser vivo tiene una vida.** Los animales y el perro nacen, crecen, envejecen y mueren. El cariño por ellos es el centro emocional.
2. **El perro es el corazón.** Compañero constante, con personalidad y utilidad real en casi todas las actividades.
3. **El tiempo es el real.** La hora, el día de la semana y la estación son los del jugador. El mundo sigue cambiando aunque no abra el juego.
4. **Sesiones cortas, mundo vivo.** En 5 a 10 minutos se hace algo satisfactorio.
5. **Calma y calidez.** Sin presión ni castigos duros. Un descuido se arregla, no destruye la partida.

### Referencias de sensación (no para copiar)

| Juego | Qué tomamos de él |
| --- | --- |
| Stardew Valley | Rutina diaria, estaciones y cariño por los vecinos |
| Harvest Moon | Cuidado de ganado y vínculo con los animales |
| Animal Crossing | Reloj y calendario reales, tono relajado, sesiones cortas |
| Los Sims | Necesidades, personalidad y pequeñas historias emergentes |
| Red Dead Redemption 2 | Cercanía con el caballo y detalle de la vida en el campo (solo ambiente) |

## 3. Alcance de la versión 1.0 y lo que queda para después

**Regla para el equipo:** si algo no está descrito en este documento, no se diseña para la 1.0.

### Entra en la 1.0

- Jugador personalizable con 8 herramientas, 4 habilidades y energía.
- Perro de 6 razas con ciclo de vida completo, 8 trucos y vínculo.
- 5 especies de animales con ciclo de vida, cría, enfermedad, adopción y despedida.
- Huerto con 16 cultivos, invernadero, recolección y cocina con 20 recetas.
- Hora y calendario reales, 4 estaciones y clima.
- Pueblo con 6 lugares públicos, 8 vecinos, 4 festivales y mercado dominical.
- Historia de 5 capítulos, 12 cartas escondidas y 30 logros.
- Mejoras fijas de la cabaña y de los alojamientos (3 niveles cada uno).
- Modo suave, modo vacaciones, notificaciones opcionales y accesibilidad.

### Después de la 1.0 (no diseñar ahora)

- Caza y pesca.
- Modo social: visitar granjas de otros jugadores, regalos e intercambios.
- Reformar, pintar y decorar libremente la cabaña.
- Más especies (cabra, conejo y otras), más razas de perro, más cultivos y más vecinos.
- Y una lista larga de ideas que se irá añadiendo.

### Ganchos técnicos que sí se prevén en la 1.0

Para que lo posterior no obligue a rehacer nada, el código y los datos de la 1.0 deben cumplir esto:

- Cada jugador, animal y objeto tiene un identificador único y estable (necesario para lo social).
- Los datos de un animal (especie, rasgos, aspecto, edad, nombre) se pueden exportar e importar.
- La cabaña se dibuja por capas (paredes, tejado, puertas, suelo) para poder pintarlas después.
- El inventario y los menús admiten categorías nuevas de herramientas y objetos sin cambiar el diseño.
- Los textos, los cultivos, las recetas y los animales viven en archivos de datos, no en el código.

## 4. Bucles de juego

| Escala | Qué hace el jugador | Qué recibe |
| --- | --- | --- |
| Minuto a minuto | Se mueve, riega, da de comer, acaricia al perro, recoge | Respuesta inmediata: animación, sonido, objeto en el inventario |
| Cada día (varias visitas cortas) | Mañana: huevos, leche, riego y comida. Tarde: pueblo y vecinos. Noche: cocinar y pasear con el perro | Producción diaria, dinero y vínculo con animales y perro |
| Cada semana | Mercado grande del domingo, misiones de vecinos, mejoras | Mejores precios, historia y recetas |
| Cada estación (unos 3 meses) | Cultivos de temporada, festival, crías nuevas | Cosechas nuevas y evento especial |
| Largo plazo | Criar generaciones de animales, cuidar al perro hasta el final, completar la historia | Legado, relaciones con los vecinos y cartas del pasado |

**Por qué vuelve el jugador:** los animales y las plantas necesitan atención cada día, siempre hay un motivo pequeño para entrar y el perro tiene algo que enseñar.

## 5. Mundo y tiempo real

### Zonas del mapa

Tile isométrico de 128 × 64 px (ver sección 13). Cada zona se carga por separado con una transición de menos de 2 segundos.

| Zona | Tamaño (tiles) | Qué hay |
| --- | --- | --- |
| Granja y cabaña | 48 × 36 | Cabaña, huerto, gallinero, establo, corral de ovejas, pocilga, cuadra, almacén, invernadero, caseta del perro, pozo, barreño para bañar al perro y jardín de recuerdos |
| Pradera | 96 × 64 | Pasto, flores, hierbas, fauna, trufas y rutas de paseo |
| Bosque y río | 64 × 64 | Setas, bayas, fauna y zonas tranquilas (el río es solo paisaje en la 1.0) |
| Pueblo | 64 × 48 | Tiendas, plaza, casas de los vecinos |

De la cabaña al pueblo hay unos 2 minutos a pie y 1 minuto a caballo.

### Reloj y calendario

- **Hora del juego = hora local del dispositivo.** Un día de juego dura 24 horas reales.
- **Estaciones = calendario real.** Hemisferio norte: primavera del 20 mar al 20 jun, verano del 21 jun al 22 sep, otoño del 23 sep al 20 dic e invierno del 21 dic al 19 mar. En el hemisferio sur se invierten. En modo Automático, el hemisferio se deduce de la región (país) configurada en el dispositivo: sur si el país está en la lista de países del hemisferio sur de los datos; norte en cualquier otro caso, también sin región. Se recalcula en cada apertura y se puede cambiar en Ajustes (Automático, Norte, Sur). Un cambio de hemisferio nunca altera el clima de un día ya resuelto.
- **Amanecer y atardecer** fijos por estación (no dependen de la latitud). La hora de la tabla es la **mitad** de la transición de luz:

| Estación | Amanece | Atardece |
| --- | --- | --- |
| Primavera | 07:30 | 20:30 |
| Verano | 06:45 | 21:30 |
| Otoño | 08:00 | 19:30 |
| Invierno | 08:30 | 18:15 |

Las transiciones de luz duran 1 hora de reloj de juego (de 30 minutos antes a 30 minutos después de la hora de la tabla) y nunca cruzan la medianoche. La luz del mundo es el color de la fase (noche, amanecer, día, atardecer) por su intensidad y por el factor del clima; los cambios de clima y de estación funden la luz en 10 minutos de reloj de juego. De noche aparecen el búo y las luciérnagas, y el perro duerme en su cama.

### Clima

Soleado, nublado, lluvia, tormenta, nieve y niebla.

- **Día de clima:** de 06:00 a 06:00 hora local. Antes de las 06:00 sigue el clima del día anterior. Su estación es la que haya a sus 06:00. En los días de cambio de hora, empieza a las 06:00 locales (si esa hora no existe, en la primera hora válida posterior; si se repite, la primera vez), así que puede durar 23 o 25 horas.
- **Clima de la mañana:** se decide a las 06:00 con probabilidades por estación (en datos). La nieve solo sale en días de clima de invierno. Valores iniciales, ajustables en los datos (cada fila suma 1):

| Estación | Soleado | Nublado | Lluvia | Tormenta | Nieve | Niebla |
| --- | --- | --- | --- | --- | --- | --- |
| Primavera | 0,40 | 0,25 | 0,20 | 0,05 | 0 | 0,10 |
| Verano | 0,60 | 0,15 | 0,08 | 0,12 | 0 | 0,05 |
| Otoño | 0,30 | 0,25 | 0,25 | 0,05 | 0 | 0,15 |
| Invierno | 0,25 | 0,25 | 0,15 | 0 | 0,20 | 0,15 |

- **Clima de la tarde:** con una probabilidad por estación (en datos; 0,3 al inicio) el clima cambia una vez, a un minuto al azar entre las 10:00 y las 20:00, a otro clima de la estación distinto del de la mañana, elegido con sus probabilidades renormalizadas. Si no queda otro clima posible, no cambia.
- **Siempre el mismo:** cada partida tiene una semilla propia; el clima de un día depende solo de la semilla y de la fecha, y una vez mostrado o usado (también al calcular una ausencia) queda guardado y no se recalcula nunca.
- **Luz según el clima:** el clima multiplica la intensidad de la luz, de día y de noche: soleado 1,0; nublado 0,85; niebla 0,85; nieve 0,9; lluvia 0,75; tormenta 0,65.
- **Tormenta:** lluvia fuerte con destellos de luz cada 8 a 25 segundos, de 150 ms y +40 % de brillo (nunca más de 3 por segundo).
- **Consecuencias:** la lluvia (lluvia o tormenta) riega el huerto. La tormenta asusta a animales y perro.

### Pasto y heno

De primavera a otoño los animales comen pasto gratis en la pradera y en sus corrales. En invierno el pasto desaparece y hay que darles heno, que se compra o se cultiva.

### Reglas de ausencia

El mundo sigue en tiempo real aunque el jugador no entre. Para no castigar, estas son las reglas:

| Tiempo con el comedero y el bebedero vacíos | Estado del animal | Efecto |
| --- | --- | --- |
| 0 a 24 h | Bien | Producción normal |
| 24 a 48 h | Hambriento | Producción a la mitad y ánimo bajo |
| 48 a 96 h | Enfermo | No produce. Necesita veterinario o medicina |
| Más de 96 h | En peligro | Modo normal: puede morir. Modo suave: sigue enfermo, no muere |

- **Comederos y bebederos** mejoran por nivel: el nivel 1 aguanta 1 día, el 2 aguanta 2 días y el 3 aguanta 3 días de comida y agua. La cuenta de la tabla empieza cuando se vacían.
- **El perro nunca muere por descuido.** Si se descuida, queda triste y enfermo hasta que el jugador vuelve.
- **Plantas:** sin riego, a los 2 días se marchitan (rinden menos) y a los 4 días se pierden. En modo suave solo se marchitan y se recuperan al regar. La lluvia cuenta como riego.
- **Modo vacaciones:** en Ajustes, congela necesidades, crecimiento y edad de todo durante un máximo de 14 días seguidos y una vez cada 30 días.
- **Resumen "Mientras no estabas":** al volver tras más de 6 horas se muestra lo ocurrido (producción, crías, enfermos, clima, cartas).
- **Notificaciones:** opcionales, máximo 2 al día, solo para necesidades urgentes, en silencio entre las 22:00 y las 08:00.

## 6. Personaje jugador

- **Personalización inicial** por capas: 2 siluetas, 6 tonos de piel, 8 peinados con 6 colores y 12 conjuntos de ropa (trajes completos, no prendas combinables). Se puede cambiar de conjunto cuando se quiera.
- **Acciones básicas:** mover, hablar, recoger, cavar, sembrar, regar, cosechar, alimentar, ordeñar, esquilar, cepillar, acariciar, cocinar, comprar, vender, montar y dar regalos.
- **8 herramientas:** azadón, regadera, pala, hoz, cubo, cepillo, tijeras de esquilar y cesta de recolección. Cada una tiene 3 niveles (básico, reforzado y maestro) que reducen el gasto de energía y amplían el área de efecto.
- **Velocidad:** el jugador camina a 1,6 tiles/s y corre a 3,5 tiles/s (con el jugador de 2 tiles, unos 1,4 m/s y 3 m/s). El perro, cuando se ha quedado a más de 3 tiles, vuelve junto al jugador a 4 tiles/s, algo más rápido que el jugador corriendo. Con la energía agotada el jugador camina más despacio (ver Energía).
- **Energía:** barra de 100 puntos. Cavar, regar y las tareas físicas gastan energía. Se recupera sola a 1 punto cada 2 minutos, comiendo (cada receta da un valor) y durmiendo en la cama (restaura el 50 % al instante, una vez cada 8 horas). Quedarse sin energía no es un castigo: el jugador camina más despacio hasta descansar.
- **Hambre del jugador:** no existe. Solo la energía, para no sobrecargar la simulación.
- **Inventario:** 24 huecos iniciales, ampliables hasta 48 con mochilas que se compran en el pueblo. El almacén de la granja tiene 200 huecos.
- **Cuaderno:** registro de misiones, cartas encontradas, catálogo de cultivos, animales y recetas.

## 7. Animales de granja y ciclo de vida

Cada animal es único: tiene nombre, aspecto (4 variantes de color por especie), 2 rasgos de personalidad, edad, necesidades y cariño hacia el jugador.

### Especies de la 1.0

Todas las edades se miden en días reales. Son valores iniciales que se ajustan en los archivos de datos tras las pruebas.

| Especie | Cría / joven / adulta / vieja (días) | Vida total (días) | Qué da | Alojamiento | Plazas (inicial a máximo) |
| --- | --- | --- | --- | --- | --- |
| Gallina | 3 / 7 / 60 / 20 | 90 | 1 huevo al día | Gallinero | 6 a 12 |
| Oveja | 7 / 14 / 120 / 40 | 181 | Lana cada 4 días (se esquila) | Corral | 4 a 8 |
| Vaca | 10 / 20 / 180 / 60 | 270 | 1 leche al día (se ordeña) | Establo | 2 a 6 |
| Cerdo | 7 / 14 / 120 / 40 | 181 | 1 trufa cada 3 días (la busca en la pradera) | Pocilga | 2 a 4 |
| Caballo | 14 / 30 / 270 / 90 | 404 | Nada: se cuida y se monta para ir más rápido | Cuadra | 1 a 2 |

Los alojamientos tienen 3 niveles. Cada nivel sube las plazas, mejora los comederos (ver sección 5) y añade comodidades. El gallinero de nivel 2 cierra su puerta solo al atardecer.

### Etapas de la vida

1. **Nacimiento:** de un huevo o del parto de la madre. Hereda el color de uno de los padres y un rasgo de cada uno.
2. **Cría:** necesita más cuidados, no produce y es la más cariñosa.
3. **Joven:** crece y muestra carácter. No produce todavía. Se dibuja como el adulto a escala del 85 %.
4. **Adulto:** produce y puede criar.
5. **Viejo:** produce la mitad, se mueve más despacio y necesita más cuidados.
6. **Muerte:** ver más abajo. En los 3 últimos días el animal se ve cansado y la tarjeta muestra un aviso suave.

### Necesidades y cariño

- **Necesidades:** hambre, agua, limpieza (el alojamiento se limpia una vez al día), ánimo y salud. Los umbrales están en la sección 5.
- **Cariño (0 a 10):** sube 1 punto por día si el jugador lo acaricia o lo cepilla. Con 3 o más el animal puede criar, con 6 o más produce calidad buena y con 9 o más, excelente. Si pasan 7 días sin contacto baja 1 punto.
- **Rasgos (cada animal tiene 2):** tímido (tarda más en coger cariño), glotón (come el doble), curioso (explora la pradera), tranquilo (no le afectan las tormentas), travieso (a veces se escapa del corral y hay que buscarlo), cariñoso (el cariño sube el doble), orgulloso (acepta caricias solo del jugador) y dormilón (duerme más y se mueve menos).

### Salud

Un animal enferma si lleva más de 48 h sin comida o agua, si su alojamiento lleva más de 2 días sin limpiar, si pasa frío en invierno sin refugio o tras una tormenta si es asustadizo. Se cura con medicina del veterinario (cura en 1 día) o llevándolo a la clínica.

### Reproducción

- **Condiciones:** dos adultos de la misma especie, cariño de 3 o más, plaza libre en el alojamiento y 14 días desde la última cría.
- **Gestación o incubación:** gallina 2 días (deja un huevo en el nido), oveja 7, cerdo 7, vaca 10 y caballo 14 días.
- **Camada:** una cría (dos en el cerdo).
- **Compra:** el mercado vende crías de cada especie.
- **Adopción:** si sobran animales, se pueden dar en adopción a un vecino en la plaza. No vuelven. Una semana después llega una carta de agradecimiento.
- **No se venden ni se sacrifican.** No existe la carne en la 1.0.

### Depredadores

El zorro aparece de noche. Si el gallinero queda abierto, ataca con un 30 % de probabilidad por noche. Un perro adulto con vínculo de 5 o más lo espanta siempre. En modo suave el zorro no ataca.

### Muerte y despedida

- **Causas:** vejez (siempre), enfermedad sin atender y depredadores (solo en modo normal).
- **Escena:** breve (unos 20 segundos). El animal se tumba, el jugador lo acaricia y desaparece suavemente, con música propia.
- **Recuerdo:** una lápida en el jardín de recuerdos con nombre, especie y fechas. Se puede visitar y dejar flores.
- **Modo suave:** ningún animal muere por enfermedad ni por depredadores. La vejez se mantiene porque forma parte del ciclo de vida.

## 8. El perro compañero

El perro es el personaje más importante después del jugador. Siempre está presente y hace cosas útiles.

### Inicio

Al llegar al pueblo, el jugador elige a un cachorro de una camada. Escoge **raza y pelaje** y le pone nombre. Los **2 rasgos** de personalidad se asignan al azar y se descubren en los primeros días.

- **6 razas:** border collie, labrador, beagle, pastor alemán, corgi y mestizo.
- **3 pelajes por raza** (18 aspectos en total).
- **8 rasgos posibles:** juguetón, leal, perezoso, valiente, curioso, tranquilo, glotón y protector.
- Solo hay un perro vivo a la vez.

### Etapas de la vida

| Etapa | Duración (días reales) | Cómo es |
| --- | --- | --- |
| Cachorro | 21 | Muy juguetón, necesita cuidados constantes y aprende rápido |
| Joven | 45 | Mucha energía. Se dibuja como el adulto a escala del 85 % |
| Adulto | 240 | Pleno de facultades |
| Mayor | 120 | Más lento y tranquilo. Es el que más quiere al jugador |

Total: 426 días. **Solo muere de vejez**, en cualquier modo de juego.

### Necesidades

Hambre, agua, paseo (al menos 5 minutos al día), juego, cariño y aseo (baño cada 7 días y cepillado). Si se descuida, queda triste y enfermo hasta que el jugador vuelve, pero nunca muere.

### Vínculo y trucos

El vínculo va de 1 a 10 y sube 1 punto cada 5 días aproximadamente si hay cuidados diarios.

| Vínculo | Desbloquea |
| --- | --- |
| 1 | Seguir al jugador y acudir cuando se le llama |
| 2 | Sentarse |
| 3 | Tumbarse y dar la pata |
| 4 | Rodar |
| 5 | Avisar de depredadores y espantar al zorro |
| 6 | Traer objetos (pequeños encargos) |
| 7 | Buscar: encuentra objetos enterrados en la pradera |
| 8 | Pastorear: lleva ovejas y vacas al corral al atardecer |
| 9 y 10 | Sin trucos nuevos. Al llegar a 10: logro de vínculo máximo y collar especial |

### Comportamiento

- **Sigue al jugador** a 2 o 3 tiles de distancia y se tumba cuando el jugador se detiene.
- **Acciones propias:** olfatear, escarbar, perseguir mariposas, beber del río, saludar a los vecinos y al perro de la niña del pueblo.
- **Clima:** con la lluvia se sacude, con la tormenta se esconde bajo el banco de la cabaña, con la nieve salta y juega.
- **Noche:** duerme en su cama dentro de la cabaña o en la caseta.
- **Control:** una pulsación larga sobre el perro abre un menú rápido con Ven, Quédate, Busca, Pastorea y Juega.

### Despedida y relevo

- En los 7 últimos días se ve cansado y pasa más tiempo tumbado.
- **La despedida** es una escena más larga que la de los animales (unos 60 segundos), con música propia. Su collar queda en el jardín de recuerdos junto a una lápida especial.
- **Relevo:** 7 días después se puede adoptar un cachorro nuevo. Hereda uno de los rasgos del anterior y puede llevar su collar. Visita la lápida del perro anterior una vez al día.

**Nota para diseño:** la sensación de que el perro está vivo depende de sus animaciones y su sonido. Es el personaje con más animaciones del juego (sección 14).

## 9. Huerto, recolección y cocina

### Huerto

- **Parcelas:** 12 al empezar. El huerto mejora a 24 (nivel 2) y 48 (nivel 3). El invernadero (se construye en el taller) añade 12 parcelas que funcionan todo el año.
- **Proceso:** cavar, sembrar, regar cada día y cosechar cuando está madura. La lluvia cuenta como riego.
- **Etapas visibles:** semilla, brote, crecimiento, madura y marchita.
- **Rebrote:** la fresa, el tomate y la uva siguen dando fruto tras la primera cosecha.
- **Calidad:** normal, buena o excelente. Sube con el riego diario sin fallos, el abono y el nivel de la habilidad de cultivo.
- **Abono:** sale de limpiar los alojamientos de los animales.
- **Estación:** cada cultivo solo crece en su estación, salvo los del invernadero.

### Cultivos de la 1.0 (16)

Días reales hasta madurar. Precios en monedas (valores iniciales).

| Cultivo | Estación | Días | Rebrota | Venta | Semilla |
| --- | --- | --- | --- | --- | --- |
| Zanahoria | Primavera | 4 | No | 40 | 15 |
| Lechuga | Primavera | 3 | No | 30 | 10 |
| Patata | Primavera | 6 | No | 60 | 20 |
| Fresa | Primavera | 8 | Cada 3 días | 45 | 60 |
| Tomate | Verano | 7 | Cada 3 días | 40 | 50 |
| Maíz | Verano | 9 | No | 90 | 30 |
| Calabacín | Verano | 6 | No | 55 | 20 |
| Sandía | Verano | 12 | No | 180 | 60 |
| Calabaza | Otoño | 10 | No | 150 | 50 |
| Trigo | Otoño | 7 | No | 35 | 10 |
| Remolacha | Otoño | 5 | No | 50 | 15 |
| Uva | Otoño | 14 | Cada 4 días | 70 | 90 |
| Espinaca | Invernadero | 4 | No | 45 | 15 |
| Col | Invernadero | 6 | No | 65 | 20 |
| Ajo | Invernadero | 8 | No | 80 | 25 |
| Champiñón | Invernadero | 5 | No | 70 | 30 |

El trigo y el maíz también sirven para hacer pienso. El heno se corta con la hoz en la pradera y se guarda: 1 fardo alimenta a 3 animales durante 1 día.

### Recolección silvestre (12 objetos)

| Estación | Objetos |
| --- | --- |
| Primavera | Flores silvestres, hierbas aromáticas, espárragos |
| Verano | Bayas, menta, girasoles |
| Otoño | Setas, castañas, manzanas silvestres |
| Invierno | Piñas, raíces, acebo |

Se recogen con la cesta en la pradera y el bosque. Reaparecen cada mañana.

### Cocina

- **Cocina de la cabaña:** 20 recetas que se desbloquean con la habilidad de cocina, la historia y los vecinos.
- **Tiempo de cocinado:** entre 1 y 10 minutos reales. El plato queda listo aunque el jugador salga del juego.
- **Efectos:** da energía (de 20 a 80 puntos), sirve como regalo para los vecinos o como ingrediente.
- **Pienso:** trigo y maíz se mezclan para hacer pienso (1 pienso = comida de 1 día para 3 animales).

| Tipo | Recetas |
| --- | --- |
| Básicas (6) | Ensalada, tortilla, pan, sopa de verduras, puré de patata, tostada con mermelada |
| Con leche (4) | Queso, mantequilla, yogur, natillas |
| Con fruta (4) | Mermelada de fresa, tarta de fresa, compota de uva, macedonia |
| De temporada (6) | Sopa de calabaza, maíz asado, pisto, tarta de calabaza, setas al ajillo, crema de espinacas |

## 10. Pueblo, vecinos y economía

### Lugares y horarios (hora local)

| Lugar | Horario | Función |
| --- | --- | --- |
| Tienda general | 08:00 a 20:00 | Semillas, herramientas, mochilas, heno, medicinas básicas y regalos baratos |
| Mercado | 09:00 a 18:00 (domingo grande de 09:00 a 21:00) | Vender cosechas y productos, comprar crías. El domingo los precios suben un 15 % y hay vendedores extra |
| Veterinario | 09:00 a 19:00, de lunes a sábado | Curar animales y perro, medicinas, revisiones |
| Panadería | 07:00 a 14:00 | Pan y comida preparada |
| Taller | 09:00 a 18:00 | Mejoras de alojamientos, huerto, invernadero y cabaña. Las obras duran de 1 a 3 días reales y avanzan aunque el jugador no juegue |
| Plaza | Siempre abierta | Adopciones, festivales y tablón de misiones |

Los materiales de construcción (madera, piedra, clavos) solo se compran en el taller. No hay minería ni tala en la 1.0.

### Los 8 vecinos

Carácter, voz, gustos y disgustos de cada vecino: fichas en «Querencia · Tono y personajes» (QUER-360). Cada vecino tiene un horario diario fijo (casa, trabajo, plaza, casa).

| Vecino | Edad | Dónde trabaja | Horario | Papel en el juego |
| --- | --- | --- | --- | --- |
| Anselmo Peña, tendero | 58 | Tienda general | Tienda 08:00–20:00, plaza 20:00–21:30 | Vende lo básico y cuenta rumores del pueblo |
| Inés Calvo, veterinaria | 41 | Clínica | Clínica 09:00–19:00 (lunes a sábado), plaza 19:00–20:00; el domingo pasea junto al río | Cura y enseña sobre el cuidado de animales |
| Concha Villar, panadera | 63 | Panadería | Panadería 07:00–14:00, plaza 14:30–16:00 | Recetas de pan y de dulces |
| Tomás Ibarra, carpintero | 49 | Taller | Taller 09:00–18:00, plaza 18:00–19:00 | Construye las mejoras |
| Bruno Salinas, mercader | 38 | Mercado | Mercado 09:00–18:00, plaza 18:00–20:00 | Compra los productos y trae crías |
| Pilar Quintana, alcaldesa | 54 | Plaza | Plaza 09:00–13:00, despacho 13:00–17:00, plaza 17:00–19:00 | Da las misiones principales y organiza los festivales |
| Don Eusebio Arce, vecino anciano | 82 | Su casa | Porche por la mañana, plaza 12:00–13:00, paseo 18:00–18:30 | Conoció a Reme Aldana. Da la primera pista en el capítulo 2 |
| Marta Cano, niña con su cachorro | 9 | Plaza y su casa | Plaza 16:00–19:30 entre semana; fines de semana desde las 10:00 | Dio al jugador el cachorro. Su perro juega con el del jugador |

- **Amistad (5 niveles):** sube 1 punto por conversación diaria, 3 por un regalo que le gusta y más por misiones. Cada vecino tiene 3 gustos y 2 disgustos. Solo se puede regalar 1 vez al día a cada uno.
- **Mini-historias:** 3 por vecino (en los niveles 2, 3 y 5), 24 en total.

### Festivales

Uno por estación, el primer sábado tras el inicio de la estación, de 17:00 a 20:00 hora local.

| Estación | Festival | Actividad |
| --- | --- | --- |
| Primavera | Feria de las flores | Concurso de cultivos: se presenta la mejor cosecha |
| Verano | Fiesta del agua | Concurso de perros: pruebas sencillas según el vínculo |
| Otoño | Fiesta de la cosecha | Concurso de cocina: se presenta una receta |
| Invierno | Noche de las luces | Cena en la plaza y regalos a los vecinos |

### Economía

- **Moneda:** monedas (nombre provisional). El jugador empieza con 500.
- **Objetivo de equilibrio:** una granja inicial (6 gallinas y 12 parcelas) debe dar entre 150 y 250 monedas al día. La primera mejora de un alojamiento debe poder pagarse en 7 a 10 días.
- **Gastos:** semillas, heno, pienso, medicina, crías, mejoras y herramientas.

| Artículo | Venta | Compra |
| --- | --- | --- |
| Huevo | 12 |  |
| Leche | 30 |  |
| Lana | 60 |  |
| Trufa | 150 |  |
| Cría de gallina |  | 120 |
| Cría de oveja |  | 400 |
| Cría de vaca |  | 900 |
| Cría de cerdo |  | 500 |
| Cría de caballo |  | 2500 |
| Fardo de heno |  | 20 |
| Medicina |  | 80 |
| Mejora de alojamiento, nivel 2 |  | 1500 |
| Mejora de alojamiento, nivel 3 |  | 6000 |

Todos son valores iniciales y viven en archivos de datos.

## 11. Historia y progresión

**Premisa:** el jugador hereda una cabaña y una pradera de Reme Aldana, una persona de la familia a la que apenas conoció. El tono es cálido y tranquilo. La historia nunca bloquea el cuidado de la granja y ninguna misión tiene límite de tiempo.

### Hilo suave: las cartas

Hay 12 cartas escondidas (3 por estación) en objetos de la cabaña, la pradera y el bosque. Se guardan en el cuaderno y cuentan quién era la persona que dejó la cabaña y por qué.

### Historia principal: 5 capítulos

Cada capítulo tiene entre 3 y 6 misiones. Jugando a diario toda la historia dura entre 2 y 4 semanas reales. Tras el capítulo 5 el juego sigue como sandbox.

| Capítulo | Se desbloquea | Qué pasa | Termina cuando |
| --- | --- | --- | --- |
| 1. La llegada | Al empezar | Abrir la cabaña, elegir cachorro, primer huerto y primeras gallinas | Se vende la primera cosecha |
| 2. Echar raíces | Capítulo 1 | Conocer a los 8 vecinos y ampliar la granja. El vecino anciano da la primera pista | 4 vecinos en amistad nivel 2 |
| 3. El pueblo te necesita | Capítulo 2 y una oveja o vaca adulta | El festival de la estación está en riesgo por falta de productos y el jugador reúne cosechas, huevos y lana | Se entrega el pedido |
| 4. Una mala temporada | Capítulo 3 y una cría nacida en la granja | Una tormenta destruye parte de los cercados y hay que proteger a los animales con ayuda del perro y los vecinos | Se reparan los cercados |
| 5. La herencia | Capítulo 4 y vínculo del perro de 5 o más | Se revela por qué la cabaña es del jugador, con las cartas y un último encuentro con el vecino anciano | Epílogo con ilustración final |

El equipo de narrativa escribe diálogos y misiones concretas a partir de este esqueleto.

### Habilidades

4 habilidades con niveles de 1 a 10: **cultivo**, **ganadería**, **cocina** y **adiestramiento**. Suben con el uso. Los niveles 3, 6 y 9 desbloquean recetas, mejoras de herramientas y capacidades nuevas.

### Mejoras de la cabaña

3 niveles fijos y sin decoración libre en la 1.0: cabaña vieja (inicio), cabaña reparada (cocina y almacén dentro) y cabaña confortable (dormitorio extra). La obra dura de 1 a 3 días reales.

### Colección y logros

- **Cuaderno de colección:** 16 cultivos, 20 aspectos de animales (5 especies por 4 colores), 6 razas de perro, 20 recetas, 12 cartas y 12 objetos de recolección.
- **30 logros** en 5 grupos: granja (8), animales (8), perro (6), pueblo (4) e historia (4).
- **Generaciones:** criar varias generaciones de animales y de perros forma parte del largo plazo.

## 12. Interfaz, controles y ajustes

### Controles táctiles (solo horizontal)

- **Movimiento:** joystick virtual flotante abajo a la izquierda, o tocar un punto del mapa para ir hasta allí.
- **Acción contextual:** un botón grande abajo a la derecha que cambia según lo que hay delante (regar, recoger, hablar, acariciar, ordeñar). Evita tener muchos botones.
- **Objetivo de la acción:** es lo que hay delante del jugador dentro de un alcance de 1,5 tiles (2 tiles para animales y perro) y de un cono de 90° en la dirección en la que mira, medido hasta el punto más cercano de lo que ocupa en el suelo. Si hay varios, gana el más cercano. Para evitar parpadeos, el objetivo actual se mantiene mientras siga a alcance, salvo que otro esté más cerca por más de 0,25 tiles, y nunca cambia más de una vez cada 150 ms. Al llegar con «tocar para ir» sobre un objeto, el jugador se gira hacia él. Todos los valores se ajustan en los datos de diseño.
- **Herramienta activa:** barra rápida con 8 huecos, centrada abajo entre el joystick y el botón de acción. Los menús emergentes (como el del perro) nunca la tapan.
- **HUD mínimo:** banda superior con hora, día, estación y clima, monedas y energía.
- **Menús:** se abren como paneles laterales desde la derecha y ocupan como máximo la mitad de la pantalla, para que el mundo siga a la vista.
- **Tarjeta de animal:** al tocar un animal muestra nombre, edad, etapa, estado, cariño y rasgos.
- **Perro:** una pulsación larga abre el menú rápido (Ven, Quédate, Busca, Pastorea, Juega).
- **Tamaño táctil:** todo lo pulsable mide al menos 48 px de lado.
- **Visibilidad:** el jugador y el perro están siempre a la vista, cerca del centro de la pantalla. Ningún menú ni botón los tapa.

### Pantallas de la 1.0 (21, detalladas en la sección 19)

Cada pantalla, con sus textos, botones, estados y medidas, está definida en la sección 19.

### Ajustes

| Ajuste | Opciones |
| --- | --- |
| Idioma | Español, inglés |
| Hemisferio | Automático, norte, sur |
| Modo de juego | Normal o suave |
| Modo vacaciones | Activar (máximo 14 días, una vez cada 30 días) |
| Notificaciones | Activadas o no, y horario de silencio |
| Sonido | Volumen de música, ambiente y efectos |
| Vibración | Activada o no |
| Accesibilidad | Texto en 100, 125 o 150 %, 3 modos para daltonismo, subtítulos y reducir movimiento |
| Copia de seguridad | Con Google Play Juegos o iCloud |

### Los primeros 10 minutos

1. **0:00** Personalización del jugador y nombre.
2. **0:30** Llegada al pueblo. La niña muestra la camada y el jugador elige raza, pelaje y nombre del cachorro.
3. **2:00** Camino a la cabaña con el cachorro siguiendo al jugador. Tutorial de movimiento.
4. **3:00** Dentro de la cabaña, primera carta del hilo suave y presentación del cuaderno.
5. **4:00** En el huerto: cavar, sembrar y regar con el botón contextual.
6. **6:00** Acariciar y llamar al perro. Primer vínculo.
7. **7:00** El mercader regala 2 gallinas. Primer cuidado de animales.
8. **9:00** Cierre del tutorial con un mensaje: "Vuelve mañana, tus plantas te esperan", y se activa la opción de notificaciones.

## 13. Arte, animación y audio

### Dirección de arte: 2D con aspecto 3D

Modelos 3D de estilo semirrealista pintado que se renderizan fuera del juego a sprites. En el juego todo es 2D. Proporciones naturales (nada de cabezas grandes ni formas de juguete), texturas creíbles de madera, piedra, tierra, pelo y lana, colores naturales y luz cálida. Debe parecer un cuadro de la vida en el campo, no una caricatura. Nada de formas planas de color liso.

| Aspecto | Decisión |
| --- | --- |
| Cámara | Isométrica (vista en diagonal) con elevación de 30° y giro de 45°, ortográfica, fija y sin giro. Escena plantilla en Blender (QUER-31). Todo el mundo (casas, huerto, animales) se ve desde el mismo ángulo |
| Tile lógico | Rombo isométrico de 128 × 64 px. Los sprites se renderizan al doble (256 × 128 px por tile) |
| Tamaño del jugador | Aproximadamente 1 tile de ancho y 2 de alto. Adulto de 7 cabezas y cabeza del perro de 0,35 ± 0,05 de la longitud del tronco (el adulto de 7 cabezas es una propuesta de la guía de estilo, pendiente de validar con dirección). Escala de los animales respecto al jugador: perro, altura a la cruz ≈ 30 %; gallina de pie, cresta incluida, ≈ 25 % (tolerancia ± 5 puntos). Encuadre en horizontal 16:9 con unos 12 × 12 tiles visibles |
| Direcciones | 8 para jugador, perro, animales de granja y vecinos. 4 para la fauna |
| Velocidad de animación | 12 fotogramas por segundo |
| Iluminación | Los sprites se renderizan con luz neutra. El color de la hora del día y de la estación se aplica en el juego como capa |
| Sombras | Sombra suave simple como sprite aparte bajo cada ser vivo y objeto |
| Estaciones | Cada una tiene su propia paleta de suelo, árboles y plantas |
| Retratos de vecinos | Ilustración 2D semirrealista pintada con 6 expresiones |
| Interfaz | 2D plana y suave, coherente con el estilo |
| Atlas de texturas | Máximo 2048 × 2048. Memoria de texturas por zona de 256 MB o menos |

### Animaciones

**Jugador (8 direcciones, 19 animaciones):** reposo, caminar, correr, cavar, sembrar, regar, cosechar, recoger, ordeñar, esquilar, cepillar, acariciar, comer, cocinar, dormir, montar (paso y trote), gesto de hablar, celebrar y caminar sin energía.

**Perro (8 direcciones, 24 animaciones por raza y edad):** de pie, sentado, tumbado, dormido; caminar, trotar y correr; olfatear, escarbar, comer y beber; contento, triste, asustado y curioso; ladrar; ser acariciado; dar la pata; rodar; traer un objeto; pastorear; enfermo; sacudirse; baño; despedida.

**Animales de granja (8 direcciones, 10 animaciones por especie y etapa):** reposo, caminar, comer, beber, dormir, ser acariciado, producir (huevo, leche, lana o trufa según la especie), enfermo, asustado y despedida. El caballo añade trote y galope.

**Vecinos (8 direcciones):** reposo, caminar, hablar (3 gestos), trabajo propio y sentarse.

**Fauna ambiental:** conejo, ardilla, 3 pájaros, mariposa, luciérnaga, zorro y búo.

### Audio

- **Música (16 temas):** 8 de juego (cada estación de día y de noche), menú, 2 despedidas (animal y perro), 4 festivales y créditos.
- **Ambientes (12):** viento, pájaros de mañana, grillos de noche, lluvia ligera, lluvia fuerte, tormenta, nieve, río, pueblo de día, pueblo de noche, interior de la cabaña y bosque.
- **Efectos:** unos 120 (pasos por superficie, herramientas, cultivos, interfaz, voces de cada animal, ladridos y gruñidos del perro).
- **Voz:** sin voces dobladas. Los diálogos son texto con un sonido breve distinto para cada personaje.

## 14. Lista de assets para diseño

Cantidades de la 1.0. Los números de renders finales salen de multiplicar por direcciones, edades y variantes.

| Categoría | Qué hace falta | Cantidad |
| --- | --- | --- |
| Jugador | Modelo 3D por capas con 19 animaciones y 8 direcciones | 2 siluetas, 8 peinados (6 colores) y 12 conjuntos |
| Perro | Modelos y texturas de 6 razas con 24 animaciones y 8 direcciones | 6 razas × 3 pelajes × 3 edades (cachorro, adulto y mayor) = 54 |
| Animales de granja | 5 especies con 10 animaciones y 8 direcciones | 5 × 3 etapas (cría, adulta y vieja) × 4 colores = 60 |
| Vecinos | Modelo 3D y retratos | 8 modelos y 48 retratos (6 expresiones) |
| Fauna | Sprites con 4 direcciones | 9 criaturas |
| Cultivos | 5 estados cada uno (semilla, brote, crecimiento, madura y marchita) | 16 cultivos = 80 sprites |
| Vegetación | Árboles, arbustos, flores y hierba por estación | 4 estaciones × 12 elementos |
| Tilesets | Hierba, tierra, camino, agua, piedra y nieve | 4 sets (uno por estación) |
| Edificios | Cabaña (3 niveles), 5 alojamientos y almacén (3 niveles cada uno), invernadero, caseta del perro, 6 edificios del pueblo y 8 casas de vecinos | Unos 45 |
| Objetos del mapa | Cercas, comederos, bebederos, nidos, bancos, farolas, carteles, mesas de festival | Unos 50 |
| Iconos de objetos | Cultivos, semillas, productos, recetas, herramientas (3 niveles), materiales, regalos, cartas y ropa | Unos 250 |
| Interfaz | 21 pantallas (sección 19), HUD, botones e iconos | 21 pantallas y unos 60 elementos |
| Ilustraciones | Una por capítulo, final, dos lápidas, portada y pantalla de carga | 10 |
| Efectos visuales | Lluvia, nieve, niebla, rayos, riego, cosecha, cariño, polvo y luciérnagas | 15 |
| Audio | Música, ambientes y efectos | 16 + 12 + unos 120 |
| Textos | Español e inglés: 5 capítulos, 24 mini-historias, 12 cartas y diálogos diarios | Por definir con narrativa |

## 15. Notas técnicas

- **Motor:** Flutter con Flame, un solo código para Android e iOS. Mapas con Tiled (`flame_tiled`) y audio con `flame_audio`. Versiones mínimas propuestas: Android 8 e iOS 15 (a confirmar por el equipo técnico).
- **Reloj:** un servicio de tiempo único usa la hora local del dispositivo y guarda la última vez que se jugó. Al abrir el juego se simula lo ocurrido por pasos de 15 minutos, hasta un máximo de 60 días en una sola apertura. Si el reloj retrocede, la simulación no retrocede.
- **Herramienta de tiempo acelerado (solo para el equipo):** permite avanzar el reloj ×1, ×60 y ×1440 y saltar días para probar ciclos de vida, estaciones y economía. Es imprescindible para diseño y pruebas.
- **Arquitectura:** cada ser vivo es una entidad con datos (edad, necesidades, vínculo) y comportamiento. La simulación del tiempo va separada del dibujo.
- **Simulación fuera de pantalla:** los seres vivos lejos de la cámara se actualizan por pasos grandes.
- **Datos:** animales, cultivos, recetas, precios, horarios, vecinos, misiones y textos viven en archivos JSON editables sin tocar código.
- **Guardado:** local y continuo (cada 30 segundos y al salir) en base de datos con versión de esquema. Copia de seguridad con Google Play Juegos o iCloud.
- **Notificaciones:** locales y programadas desde el dispositivo, sin servidor.
- **Textos:** claves de traducción en español e inglés. Sin texto dentro de las imágenes.
- **Rendimiento objetivo:** 60 fps en móviles de gama media, con hasta 30 animales, 8 vecinos y fauna en escena. Carga de zona en menos de 2 segundos.
- **Memoria y peso:** los atlas se cargan por zona. Del perro solo se carga el del jugador y el de la niña. Objetivo de instalación de 500 MB o menos. Si se supera, parte del contenido se descarga bajo demanda.

## 16. Hitos de producción

La versión 1.0 se construye en 5 hitos. Cada uno termina en una puerta de paso y no se empieza el siguiente sin cumplirla. No se fijan fechas hasta conocer el tamaño del equipo.

&#91;embedded content: hoja de ruta · 5 fases, 4 puertas de paso\]

El lanzamiento es único: tras superar la última puerta, la 1.0 sale en Android e iOS a la vez.

### Cuándo se escribe la narrativa

La narrativa empieza en el hito 1, a la vez que preproducción. Los vecinos condicionan el arte y las animaciones desde el principio, y el texto de los primeros minutos se necesita para la primera prueba.

| Hito | Narrativa entrega |
| --- | --- |
| 1. Preproducción | Tono del juego, nombres y personalidad de los 8 vecinos y de la persona que dejó la cabaña |
| 2. Núcleo | Texto de los primeros 10 minutos: la niña con la camada, la primera carta y el tutorial |
| 3. Vida | Capítulo 1 y diálogos básicos de los vecinos |
| 4. Mundo | Diálogos diarios de los 8 vecinos, sus gustos para regalos y el capítulo 2 |
| 5. Historia | Capítulos 3, 4 y 5, las 12 cartas y las 24 mini-historias |

La traducción al inglés empieza cuando el texto de cada bloque está cerrado. Todo el texto se congela antes de la prueba cerrada.

## 17. Riesgos

El mayor riesgo es el tamaño de la primera versión. El resto de riesgos son consecuencia de las decisiones tomadas.

| Riesgo | Por qué importa | Qué hacer |
| --- | --- | --- |
| Alcance muy grande | Todo el documento entra en la 1.0 | Hitos con puertas de paso, pruebas internas desde el hito 2 y un orden de recorte acordado de antemano (ver abajo) |
| Volumen de arte | 54 variantes de perro, 60 de animales y 8 direcciones | Pipeline de render automático desde el hito 1. Validar con un perro y una gallina antes de producir el resto |
| Peso y memoria | Los sprites prerenderizados ocupan mucho | Cargar por zona, compresión y descarga bajo demanda |
| El tiempo real castiga las ausencias | El jugador puede abandonar el juego | Reglas de ausencia, modo vacaciones, notificaciones opcionales y modo suave |
| Vidas y economía | Son difíciles de ajustar a ciegas | Datos en archivos, herramienta de tiempo acelerado y prueba cerrada |
| La muerte de animales | Es parte del pilar emocional, pero es sensible | Modo suave, escenas cuidadas y el perro solo muere de vejez |
| Controles táctiles | Un mal control arruina el juego | Prototipo del hito 1 probado con jugadores reales |
| Rendimiento | Muchos seres vivos a la vez | Simulación por pasos grandes fuera de pantalla |

**Orden de recorte si el calendario lo exige** (solo se aplica si hace falta y se decide en la puerta del hito 4): 1) montar a caballo, 2) concursos de los festivales, 3) recetas de 20 a 12, 4) trucos del perro de 8 a 6.

## 18. Pendiente de decidir

### Decisiones del negocio y del equipo

- [ ] **Monetización:** pago único, gratis con compras cosméticas o gratis con anuncios. Mientras no se decida, diseño aplica estas reglas: no se diseñan esperas pensadas para vender aceleraciones, todo el contenido de juego se consigue jugando y los objetos puramente estéticos (ropa y pelajes) llevan la marca "cosmético" en los datos.
- [ ] **Nombre de la moneda. Comprobar también que "Querencia" está libre en Google Play, App Store, OEPM y EUIPO.**
- [ ] **Tamaño del equipo y plazos.** Sin esto no hay fechas para los hitos.
- [ ] **Narrativa:** diálogos de los capítulos, 12 cartas y 24 mini-historias.
- [ ] **Ajuste de números:** duraciones de vida, precios y tiempos tras la prueba cerrada.

### Decisiones propuestas por mí (para confirmar o cambiar)

- [ ] El perro solo muere de vejez, en cualquier modo.
- [ ] No existe la carne y los animales no se venden: se dan en adopción.
- [ ] Las estaciones siguen el calendario real y el hemisferio se detecta solo.
- [ ] Modo vacaciones de hasta 14 días, una vez cada 30 días.
- [ ] El caballo se puede montar en la 1.0.
- [ ] Versiones mínimas: Android 8 e iOS 15.

## 19. Especificación de pantallas

Esta sección define las 21 pantallas de la versión 1.0 con todo lo que contiene cada una. Los textos entre comillas son los textos exactos de la interfaz en español. Lo que va entre llaves, como {nombre}, se sustituye por el dato real.

### 19.0 Reglas comunes a todas las pantallas

**Medidas**

- **Orientación:** solo horizontal. Lienzo de referencia de 800 × 360 dp (puntos de pantalla). La interfaz se adapta de 16:9 a 21:9 estirando el mundo, no los elementos.
- **Zona segura:** 32 dp libres a izquierda y derecha (cámaras y muescas) y 8 dp arriba y abajo. Ningún botón ni texto fuera de ella.
- **Tamaño táctil mínimo:** 48 × 48 dp, con 8 dp de separación entre botones.
- **Texto:** títulos 20 sp, cuerpo 14 sp, texto pequeño 12 sp como mínimo. Con el texto al 150 % de Ajustes nada debe cortarse: los textos largos pasan a dos líneas.
- **Tipografía:** una serif suave para títulos y una sans legible para el resto. Las elige el equipo de arte.

**Estilo de la interfaz**

Materiales del mundo rural, coherentes con el arte semirrealista: paneles con textura de papel o madera clara, bordes de cuero o cuerda finos, iconos pintados (no planos). Nada de colores lisos de juguete. La interfaz no debe competir con el mundo: tonos cálidos y apagados.

**Componentes que se repiten**

| Componente | Cómo es | Comportamiento |
| --- | --- | --- |
| Panel lateral | Entra desde la derecha y ocupa como máximo el 50 % del ancho | El mundo sigue visible a la izquierda, oscurecido al 40 %. El juego no se pausa |
| Pantalla completa | Ocupa todo. Fondo de papel con título arriba | El juego no se pausa (el tiempo es real) |
| Botón cerrar | Icono X arriba a la derecha, 48 dp | Cierra el panel o la pantalla. Tocar fuera del panel también cierra |
| Pestañas | Fila de pestañas bajo el título | La activa resaltada. Se cambia tocando o deslizando |
| Aviso breve | Cinta arriba en el centro, 3 segundos | Para confirmaciones: "+3 huevos", "Guardado" |
| Diálogo de confirmación | Caja centrada con título, texto y dos botones | Botón izquierdo "Cancelar", derecho la acción (por ejemplo "Vender"). Si la acción no se deshace, el botón va en rojo |
| Botón bloqueado | Icono de candado y el motivo debajo | Al tocarlo se explica qué falta: "Necesitas vínculo 7" |
| Indicador de novedad | Punto naranja de 8 dp en la esquina de un botón | Hay algo nuevo que ver dentro |
| Ficha de objeto | Ventanita sobre el objeto al mantenerlo pulsado | Nombre, calidad y descripción corta |
| Calidad | 1, 2 o 3 estrellas junto al icono | Normal, buena, excelente |
| Monedas | Icono de moneda y cifra con punto de miles | "1.240" |

**Longitud y vocabulario (documento de tono, QUER-359):** botón de 14 caracteres como máximo, aviso breve de 28 y globo de diálogo de 120. Todo debe caber con el texto al 150 %. No se usan «granjero», «XP», «niveles de», «misión urgente» ni «desbloquear» en diálogos.

**Sonido de interfaz:** cada pulsación tiene un sonido suave (madera o papel). Abrir y cerrar paneles tiene un sonido propio. Errores con un sonido grave y corto, nunca estridente.

**Pausa:** no existe una pantalla de pausa, porque el tiempo es real. Salir de la aplicación guarda la partida.

### Las 21 pantallas

| N.º | Pantalla | Tipo |
| --- | --- | --- |
| 1 | Carga | Pantalla completa |
| 2 | Menú principal | Pantalla completa |
| 3 | Crear personaje | Pantalla completa |
| 4 | Elegir cachorro | Pantalla completa (escena) |
| 5 | Juego (HUD) | Sobre el mundo |
| 6 | Menú rápido del perro | Sobre el mundo |
| 7 | Mochila y almacén | Panel lateral |
| 8 | Cuaderno | Pantalla completa |
| 9 | Mapa | Pantalla completa |
| 10 | Ficha de animal | Panel lateral |
| 11 | Ficha del perro | Panel lateral |
| 12 | Tienda y mercado | Panel lateral |
| 13 | Cocina | Panel lateral |
| 14 | Diálogo con vecino | Caja inferior sobre el mundo |
| 15 | Taller | Panel lateral |
| 16 | Plaza: tablón y adopción | Panel lateral |
| 17 | Festival | Pantalla completa |
| 18 | Despedida | Escena a pantalla completa |
| 19 | Mientras no estabas | Ventana centrada |
| 20 | Ajustes | Pantalla completa |
| 21 | Créditos | Pantalla completa |

### 19.1 Carga

**Cuándo aparece:** al abrir la aplicación y al cambiar de zona si tarda más de 1 segundo.

| Elemento | Posición | Contenido |
| --- | --- | --- |
| Fondo | Toda la pantalla | Ilustración pintada de la cabaña en la estación actual |
| Logotipo | Centro, arriba | Nombre del juego ("Querencia") |
| Barra de progreso | Abajo, centrada, 320 dp de ancho | Se llena de izquierda a derecha |
| Texto de estado | Bajo la barra | "Cargando…" |
| Consejo | Bajo el texto de estado | Un consejo al azar de una lista de 30. Ejemplo: "Los animales con más cariño dan productos de mejor calidad." |
| Versión | Esquina inferior derecha, 12 sp | "v1.0.0" |

Entre zonas no hay logotipo ni versión: solo fundido a negro de 0,3 s, consejo y barra.

### 19.2 Menú principal

**Cuándo aparece:** tras la carga inicial. **Fondo:** escena viva de la granja del jugador (o de una granja vacía si no hay partida) con la hora, la estación y el clima reales. El perro duerme o juega delante de la cabaña. Música del menú.

| Elemento | Posición | Texto | Acción |
| --- | --- | --- | --- |
| Logotipo | Izquierda, arriba | Nombre del juego | Ninguna |
| Botón principal | Izquierda, bajo el logo | "Continuar" y debajo, en pequeño: "{nombre de la granja} · Día {n} · {estación}" | Entra en la partida. Solo si hay partida |
| Botón | Debajo | "Nueva partida" | Si hay partida, pide confirmar (abajo). Si no, va a Crear personaje |
| Botón | Debajo | "Ajustes" | Abre Ajustes |
| Botón | Debajo | "Créditos" | Abre Créditos |
| Estado de la copia | Esquina inferior izquierda | Icono de nube y "Copia guardada hace {tiempo}" o "Sin copia en la nube" | Al tocar, abre Ajustes en la pestaña Cuenta |
| Versión | Esquina inferior derecha | "v1.0.0" | Ninguna |

Si no hay partida, "Nueva partida" es el botón principal y no aparece "Continuar". En la 1.0 hay **una sola partida** por dispositivo.

**Confirmación de nueva partida:** título "¿Empezar de nuevo?", texto "Perderás tu granja, tus animales y a {nombre del perro}. Esto no se puede deshacer.", botones "Cancelar" y "Borrar todo" (rojo). Al pulsar el rojo aparece un segundo paso: "Escribe BORRAR para confirmar" con un campo de texto.

### 19.3 Crear personaje

**Distribución:** a la izquierda (40 % del ancho), el personaje de cuerpo entero sobre un fondo de la cabaña, con flechas para girarlo en 8 direcciones. A la derecha (60 %), las opciones.

| Elemento | Contenido | Comportamiento |
| --- | --- | --- |
| Título | "Crea tu personaje" |  |
| Pestañas | "Cuerpo", "Pelo", "Ropa", "Nombres" |  |
| Cuerpo | 2 siluetas y 6 tonos de piel en círculos de 48 dp | Cambio inmediato en la vista previa |
| Pelo | 8 peinados en miniaturas y 6 colores en círculos | Ídem |
| Ropa | 12 conjuntos en miniaturas, en dos filas con desplazamiento | Ídem |
| Nombres | Campo "Tu nombre" (máximo 12 caracteres) y campo "Nombre de tu granja" (máximo 16). Bajo cada campo, contador "5/12" | Teclado del sistema. Se filtran palabras ofensivas con una lista |
| Botón | "Aleatorio" con icono de dado, abajo a la izquierda del panel | Elige cuerpo, pelo y ropa al azar. No toca los nombres |
| Botón | "Volver", abajo a la izquierda | Vuelve al menú principal |
| Botón principal | "Siguiente", abajo a la derecha | Desactivado hasta que los dos nombres tengan al menos 2 caracteres. Mensaje bajo el botón: "Ponle nombre a tu personaje y a tu granja" |

### 19.4 Elegir cachorro

**Escena:** la plaza del pueblo al atardecer. La niña está sentada junto a una cesta y alrededor juegan 6 cachorros, uno de cada raza. Los cachorros se mueven, olfatean y se acercan al jugador. Texto de la niña en caja de diálogo al entrar: "Mi perra tuvo cachorros y necesitan un hogar. ¿Cuál te llevas?"

**Al tocar un cachorro** se acerca, se sienta y se abre un panel a la derecha:

| Elemento | Contenido |
| --- | --- |
| Nombre de la raza | "Border collie", "Labrador", "Beagle", "Pastor alemán", "Corgi" o "Mestizo" |
| Descripción | Una línea por raza. Ejemplo: "Listo y trabajador. Aprende a pastorear antes que nadie." Es solo ambiente: todas las razas tienen las mismas capacidades |
| Pelaje | 3 círculos con los pelajes de la raza. Al tocar, el cachorro cambia de pelaje |
| Nombre | Campo "Nombre del cachorro" (máximo 12 caracteres) |
| Rasgos | "Su carácter lo irás descubriendo con el tiempo." |
| Botón | "Ver otro": cierra el panel |
| Botón principal | "Adoptar": desactivado sin nombre |

**Confirmación:** "¿Adoptar a {nombre}? Será tu compañero durante toda su vida." Botones "Pensarlo" y "Adoptar". Después, el cachorro salta a los brazos del jugador y empieza el tutorial (sección 12, primeros 10 minutos).

### 19.5 Juego (HUD)

Es la pantalla donde se pasa el 90 % del tiempo. **El mundo ocupa toda la pantalla** y la interfaz va en los bordes. El jugador y el perro están siempre en el centro y nada los tapa. La cámara isométrica sigue al jugador con un ligero retraso.

**Distribución (lienzo de 800 × 360 dp)**

| Zona | Tamaño | Qué hay |
| --- | --- | --- |
| Banda superior izquierda | 240 × 44 dp | Reloj, fecha, estación y clima |
| Banda superior centro | 160 × 44 dp | Energía |
| Banda superior derecha | 280 × 44 dp | Monedas y 4 botones de menú |
| Esquina inferior izquierda | 128 × 128 dp | Joystick |
| Centro inferior | 8 huecos de 48 dp más separación (unos 440 dp) | Barra de herramientas |
| Esquina inferior derecha | 96 × 96 dp | Botón de acción |
| Centro | El resto | Mundo, jugador y perro |

Las bandas superiores son semitransparentes sobre el mundo (fondo de papel al 85 %).

&#91;embedded content: esquema del HUD en horizontal · 800 × 360 dp\]

Es un esquema de posiciones, no de estilo: el aspecto final sigue la dirección de arte semirrealista de la sección 13.

**Banda superior izquierda: tiempo**

| Elemento | Formato | Ejemplo |
| --- | --- | --- |
| Hora | 24 h, sigue la hora del dispositivo | "16:34" |
| Fecha | Día de la semana abreviado y día del mes | "Mar 1 dic" |
| Estación | Icono pintado y nombre | Hoja ocre y "Otoño" |
| Clima | Icono | Sol, nubes, lluvia, tormenta, nieve o niebla |

Al tocar la banda se abre una ventanita con: "Día {n} de tu granja", "Amanece a las {hora} · Anochece a las {hora}", "Hoy: {clima}" y "Faltan {n} días para {próximo festival}".

**Banda superior centro: energía**

Icono de rayo, barra de 120 dp y cifra "72". Colores de la barra: verde de 100 a 41, ámbar de 40 a 16, rojo de 15 a 0. Con 0, la barra parpadea suave y aparece el aviso "Estás agotado. Come algo o descansa." Cuando se gasta energía, la parte gastada se vacía con una animación de 0,3 s.

**Banda superior derecha: monedas y menús**

| Elemento | Detalle |
| --- | --- |
| Monedas | Icono y cifra: "1.240". Al ganar o gastar, la cifra cuenta hasta el valor nuevo y aparece "+36" o "−50" flotando |
| Botón Mochila | Icono de mochila. Abre la pantalla 7. Punto de novedad si hay objetos nuevos |
| Botón Cuaderno | Icono de libro. Abre la pantalla 8. Punto si hay carta, misión o logro nuevo |
| Botón Mapa | Icono de mapa. Abre la pantalla 9 |
| Botón Ajustes | Icono de engranaje. Abre la pantalla 20 |

**Joystick (abajo a la izquierda)**

Círculo base de 112 dp y mando de 48 dp. Es flotante: aparece donde el pulgar toca dentro de la mitad izquierda inferior de la pantalla. Inclinación de menos del 50 %: caminar. Más del 50 %: correr (gasta 1 punto de energía por minuto). En reposo se ve con un 40 % de opacidad. Alternativa: tocar un punto del suelo hace que el jugador camine hasta allí por el camino más corto.

**Barra de herramientas (centro inferior)**

8 huecos de 48 dp. Cada hueco muestra el icono de la herramienta y su nivel con 1, 2 o 3 marcas. El hueco activo está elevado 6 dp con borde dorado. Orden fijo: azadón, regadera (con indicador de agua restante), pala, hoz, cubo, cepillo, tijeras de esquilar y cesta. Al mantener pulsado un hueco se ve su nombre y su gasto de energía. Si se pone un objeto de la mochila en un hueco (semillas, comida, regalo), lo sustituye mientras se usa y muestra la cantidad en la esquina.

**Botón de acción (abajo a la derecha)**

Círculo de 88 dp con icono y texto debajo. Cambia según lo que hay delante del jugador:

| Delante del jugador | Texto del botón |
| --- | --- |
| Tierra sin cavar con azadón | "Cavar" |
| Tierra cavada con semillas | "Sembrar" |
| Planta con regadera | "Regar" |
| Planta madura | "Cosechar" |
| Objeto silvestre, huevo o producto en el suelo | "Recoger" |
| Vaca adulta con cubo | "Ordeñar" |
| Oveja con lana y tijeras | "Esquilar" |
| Animal con cepillo | "Cepillar" |
| Animal o perro sin herramienta | "Acariciar" |
| Comedero o bebedero | "Llenar" |
| Alojamiento sucio con pala | "Limpiar" |
| Hierba alta con hoz | "Segar" |
| Vecino | "Hablar" |
| Puerta o edificio | "Entrar" |
| Caballo | "Montar" (y "Bajar" encima del caballo) |
| Cama | "Dormir" |
| Cocina | "Cocinar" |
| Mostrador de tienda | "Comprar" |
| Nada útil delante | El botón se ve al 50 % con el icono de la herramienta activa y "Usar" |

Si la acción no es posible, el botón sale en gris y al tocarlo se explica: "La regadera está vacía. Llénala en el pozo o el río." o "No tienes energía suficiente."

**En el mundo**

- **Objeto seleccionado:** contorno suave dorado alrededor de lo que el botón va a afectar.
- **Iconos sobre los animales:** solo si necesitan algo. Burbuja con gota (agua), espiga (comida), cruz (enfermo) o corazón (quiere cariño). Desaparece al atenderlo.
- **Al tocar un animal** se abre su ficha (pantalla 10). **Al tocar al perro**, su ficha (11). **Al mantenerlo pulsado**, el menú rápido (6).
- **Recompensas:** al recoger aparece el icono del objeto con "+1" que vuela hacia el botón Mochila.
- **Notas del perro:** el perro a veces ladra y aparece un icono sobre él: lupa (ha encontrado algo), zorro (aviso de depredador), corazón (quiere jugar).

### 19.6 Menú rápido del perro

**Cómo se abre:** manteniendo pulsado al perro 0,5 s (vibración corta). **Forma:** 5 botones redondos de 56 dp en semicírculo sobre el perro, sin tapar al jugador ni la barra de herramientas. Al soltar fuera, se cierra.

| Botón | Icono | Disponible | Qué hace |
| --- | --- | --- | --- |
| "Ven" | Mano llamando | Siempre | El perro corre hasta el jugador |
| "Quédate" | Mano abierta | Siempre | Se sienta y espera hasta que se le llama |
| "Juega" | Pelota | Siempre | Juego de lanzar la pelota: el jugador desliza el dedo para lanzar. Sube el juego y el cariño |
| "Busca" | Nariz | Vínculo 7 | Busca objetos enterrados en la zona y ladra donde hay algo |
| "Pastorea" | Oveja | Vínculo 8 | Lleva ovejas y vacas a su alojamiento |

Los bloqueados muestran el candado y debajo "Vínculo 7" o "Vínculo 8". Al tocarlos aparece: "{nombre} todavía no sabe hacer esto. Llega a vínculo 7 cuidándolo cada día."

Si el perro está dormido o enfermo, los botones salen en gris con el texto "{nombre} está durmiendo" o "{nombre} no se encuentra bien".

### 19.7 Mochila y almacén

**Cómo se abre:** botón Mochila del HUD. Si el jugador está junto al almacén de la granja, se abre en modo almacén. **Tipo:** panel lateral derecho.

**Modo mochila**

| Elemento | Contenido | Comportamiento |
| --- | --- | --- |
| Título | "Mochila" y contador "18/24" | El contador se pone ámbar con 2 huecos libres y rojo con 0 |
| Filtros | "Todo", "Cultivos", "Productos", "Comida", "Semillas", "Regalos", "Otros" | Filtran la cuadrícula |
| Cuadrícula | 6 columnas de huecos de 52 dp. 24 huecos al principio, hasta 48 | Cada hueco: icono, cantidad abajo a la derecha (máximo 99 por hueco), estrellas de calidad abajo a la izquierda, punto si es nuevo |
| Ficha del objeto | Parte inferior del panel al tocar un hueco | Icono grande, nombre, calidad ("Calidad buena"), descripción de una línea, "Se vende por {n}" y botones según el tipo |
| Botón | "Ordenar" | Agrupa por tipo y calidad |
| Botón | X | Cierra |

**Botones de la ficha según el objeto:** "A la barra" (semillas, comida, regalos: lo pone en el hueco activo), "Comer" (comida: muestra "+{n} energía"), "Tirar" (con confirmación: "¿Tirar {cantidad} {objeto}? Desaparecerán."). Las herramientas y las cartas no se pueden tirar.

**Mochila llena:** al recoger algo sin sitio aparece "Tu mochila está llena" y el objeto se queda en el suelo, brillando, durante 24 horas.

**Modo almacén:** el panel ocupa el 70 % del ancho y se divide en dos: a la izquierda "Mochila" y a la derecha "Almacén" con contador "85/200". Tocar un objeto lo pasa al otro lado (toda la pila). Arrastrar permite elegir cantidad con un selector "− / +". Botón "Guardar todo" (pasa al almacén todo menos herramientas y lo que hay en la barra).

### 19.8 Cuaderno

**Cómo se abre:** botón Cuaderno del HUD. **Aspecto:** cuaderno de piel abierto a pantalla completa, con pestañas de colores en el borde derecho.

| Pestaña | Contenido |
| --- | --- |
| "Misiones" | Arriba, la misión principal activa: "Capítulo {n}: {nombre}", objetivo actual y progreso ("Vende tu primera cosecha · 0/1"). Debajo, las misiones de vecinos activas (máximo 3) con retrato, objetivo, progreso y recompensa. Al final, "Completadas" plegada. Botón "Seguir" en cada misión: marca el objetivo en el mapa |
| "Cartas" | 12 sobres en cuadrícula de 4 × 3. Los encontrados muestran el sello y la estación. Los no encontrados, solo el contorno y "?". Al tocar uno encontrado se abre la carta a pantalla completa, escrita a mano. Contador "5/12" |
| "Colección" | Subpestañas: "Cultivos" (16), "Animales" (20), "Perros" (6), "Recetas" (20), "Recolección" (12). Cada elemento es una casilla con dibujo y nombre. Los no conseguidos salen en silueta con "???". Al tocar uno conseguido: dibujo, nombre, descripción y datos (estación, días, precio). Contador total por subpestaña |
| "Vecinos" | 8 fichas con retrato, nombre, oficio, amistad en 5 corazones, horario ("Tienda: 08:00 a 20:00"), gustos descubiertos (3 casillas, "?" si no se conocen) y disgustos (2 casillas). Las mini-historias vistas, en lista |
| "Logros" | 30 logros en 5 grupos (Granja, Animales, Perro, Pueblo, Historia). Cada uno: icono, nombre, condición y barra de progreso ("Cosecha 100 cultivos · 64/100"). Los conseguidos en color con fecha |
| "Recuerdos" | Lista de los animales y perros que han muerto: retrato, nombre, especie, fechas ("14 mar – 2 sep") y una frase automática ("Puso 162 huevos"). Botón "Ver lápida" que marca la lápida en el mapa |

Cada pestaña con novedades muestra el punto naranja. Al abrir el cuaderno se va a la última pestaña con novedad o, si no hay, a "Misiones".

### 19.9 Mapa

**Cómo se abre:** botón Mapa del HUD. **Aspecto:** mapa pintado a mano sobre papel, a pantalla completa, con las 4 zonas conectadas.

| Elemento | Detalle |
| --- | --- |
| Zonas | "Granja", "Pradera", "Bosque y río", "Pueblo", con su nombre escrito en el mapa |
| Jugador | Retrato redondo de 32 dp con flecha de dirección |
| Perro | Retrato redondo de 24 dp de su raza y pelaje |
| Caballo | Icono, si está fuera de la cuadra |
| Edificios del pueblo | Icono y nombre. Abiertos en color, cerrados en gris con "Cerrado · Abre a las {hora}" |
| Vecinos | Retrato pequeño donde están ahora, solo los que tienen amistad 3 o más |
| Misión seguida | Marca roja con el nombre del objetivo |
| Alertas de la granja | Icono de aviso sobre los alojamientos que necesitan algo |
| Leyenda | Botón "Leyenda" abajo a la izquierda que despliega el significado de los iconos |
| Zoom | Pellizcar para acercar y alejar. Arrastrar para mover |

No hay viaje rápido en la 1.0: el mapa solo sirve para orientarse.

### 19.10 Ficha de animal

**Cómo se abre:** tocando un animal de granja. **Tipo:** panel lateral derecho. El animal se queda quieto mirando al jugador mientras está abierta.

| Bloque | Contenido | Comportamiento |
| --- | --- | --- |
| Cabecera | Retrato pintado del animal (su color y su etapa), nombre en grande con icono de lápiz, especie y sexo ("Gallina · Hembra") | El lápiz permite cambiar el nombre (máximo 12 caracteres) |
| Edad | "Adulta · 34 días" y una línea de vida con 4 tramos (cría, joven, adulta, vieja) y una marca en el punto actual | Sin fechas de muerte ni cifras de días restantes |
| Necesidades | 5 barras con icono: "Hambre", "Agua", "Limpieza", "Ánimo", "Salud" | Verde, ámbar o rojo según el estado (sección 5) |
| Cariño | 10 corazones, llenos según el valor | Debajo, el siguiente beneficio: "Con 6 corazones dará productos de calidad buena" |
| Rasgos | 2 etiquetas, por ejemplo "Curiosa" y "Glotona" | Al tocar una se explica: "Come el doble que las demás." |
| Producción | "Próximo huevo: mañana por la mañana" o "Lana lista para esquilar" | Para crías y jóvenes: "Todavía es joven para producir" |
| Familia | "Madre: {nombre} · Padre: {nombre}" y número de crías | Solo si nació en la granja |
| Avisos | Franja de color arriba del panel si hay algo urgente | "Está enferma. Dale medicina o llévala al veterinario." (rojo), "Lleva un día sin comer." (ámbar), "Está muy mayor y se cansa pronto." (gris cálido) |
| Botones | "Acariciar", "Dar medicina" (solo si está enferma y hay medicina en la mochila), "Seguirme" (el animal sigue al jugador, para llevarlo a otro corral o a la plaza) | "Acariciar" se desactiva tras usarlo ese día: "Ya le has dado cariño hoy" |

Se puede pasar al siguiente animal del mismo alojamiento deslizando el panel a izquierda o derecha.

### 19.11 Ficha del perro

**Cómo se abre:** tocando al perro. **Tipo:** panel lateral derecho, más rico que el de los animales. El perro se sienta mirando al jugador y mueve la cola.

| Bloque | Contenido | Comportamiento |
| --- | --- | --- |
| Cabecera | Retrato del perro con su collar, nombre, raza y pelaje ("Border collie · Negro y blanco"), edad ("Joven · 32 días") y línea de vida en 4 tramos | El nombre no se cambia |
| Vínculo | Barra de 10 niveles con el número actual y el progreso al siguiente | Debajo: "Próximo: Buscar (vínculo 7)" |
| Necesidades | 6 barras: "Hambre", "Agua", "Paseo", "Juego", "Cariño", "Aseo" | Paseo muestra los minutos de hoy: "3 de 5 min". Aseo muestra "Baño en 4 días" |
| Carácter | 2 o 3 etiquetas de rasgos | Los no descubiertos salen como "?" con el texto "Lo descubrirás pronto" |
| Trucos | Lista de 8 trucos con icono: aprendidos en color, pendientes con candado y el vínculo necesario | Al tocar uno aprendido, el perro lo hace en el mundo |
| Estado | Franja de aviso como en los animales | "{nombre} está triste. Pasa un rato con él." o "{nombre} está enfermo. Llévalo al veterinario." |
| Botones | "Acariciar", "Dar de comer", "Bañar" (solo junto al barreño de la granja), "Cepillar" (si lleva el cepillo), "Entrenar" | Igual que en los animales, se desactivan cuando no se pueden usar y explican por qué |

**Entrenar:** una vez al día. Abre un mini juego de 20 segundos sobre el mundo: aparece un gesto (tocar, deslizar en una dirección o mantener) y el jugador lo repite. Cada acierto hace que el perro ejecute la orden y suma progreso de vínculo. Al terminar: "¡Buen chico!" o "¡Buena chica!" y "+{n} vínculo". Sin penalización por fallar.

**Perro mayor:** en la etapa de mayor, la cabecera añade el texto "Ya es mayor. Disfruta de cada paseo con él." En los 7 últimos días, la línea de vida no cambia ni muestra cuenta atrás: solo el perro se ve más cansado.

### 19.12 Tienda y mercado

**Cómo se abre:** botón de acción "Comprar" frente al mostrador de la tienda general, el mercado, el veterinario o la panadería. Es la misma pantalla con distinto catálogo. **Tipo:** panel lateral derecho. A la izquierda se sigue viendo al vendedor detrás del mostrador.

| Elemento | Contenido | Comportamiento |
| --- | --- | --- |
| Cabecera | Retrato del vendedor, nombre de la tienda y una frase del día ("Hoy han llegado semillas de calabaza.") | La frase cambia cada día |
| Monedas | "1.240" arriba a la derecha del panel | Se actualiza al comprar o vender |
| Pestañas | "Comprar" y "Vender" (solo el mercado tiene "Vender") |  |
| Categorías (Comprar) | Tienda: "Semillas", "Comida animal", "Herramientas", "Mochilas", "Regalos". Mercado: "Crías", "Productos". Veterinario: "Medicinas", "Cuidados". Panadería: "Pan y comida" | Iconos a la izquierda en columna |
| Fila de artículo | Icono, nombre, precio, existencias si son limitadas ("Quedan 5") y botón "Comprar" | Las semillas que no son de la estación no aparecen |
| Selector de cantidad | Al tocar un artículo: "−", cantidad, "+", botón "Máx." y total "Total: 150" |  |
| Botón | "Comprar {cantidad}" | Desactivado si no hay dinero: "Te faltan {n} monedas" o si no cabe: "No te cabe en la mochila" |

**Pestaña Vender (mercado):** la mochila en cuadrícula. Al tocar un objeto: nombre, calidad, "Precio: {n} por unidad", selector de cantidad y botón "Vender". Botón "Vender todo" (vende cultivos y productos animales, nunca semillas, comida cocinada ni regalos) con confirmación que muestra la lista y el total. Los domingos, etiqueta "Mercado del domingo · +15 %" en la cabecera.

**Comprar una cría:** al elegirla se pide nombre y se comprueba si hay plaza. Sin plaza: "No queda sitio en el {alojamiento}. Amplíalo en el taller." Al comprar: "{nombre} llegará a tu granja esta tarde."

**Tienda cerrada:** al acercarse fuera de horario, el botón de acción muestra "Cerrado" y al tocarlo: "Abre a las {hora}."

### 19.13 Cocina

**Cómo se abre:** botón de acción "Cocinar" frente a la cocina de la cabaña. **Tipo:** panel lateral derecho.

| Elemento | Contenido | Comportamiento |
| --- | --- | --- |
| Título | "Cocina" |  |
| Fogón | Arriba: lo que se está cocinando con su icono y "Listo en 04:32", o "Fogón libre" | Cuando termina: "¡Listo!" y botón "Recoger" |
| Lista de recetas | 20 recetas en cuadrícula. Aprendidas en color, no aprendidas en silueta con "???" | Las que se pueden hacer ahora salen primero con borde verde |
| Detalle de receta | Nombre, dibujo, ingredientes con lo que tienes y lo que necesitas ("Huevo 2/2", "Leche 0/1" en rojo), tiempo ("6 min"), energía que da ("+40 energía") y precio de venta |  |
| Cantidad | "−", cantidad, "+" (máximo lo que permitan los ingredientes) |  |
| Botón | "Cocinar" | Desactivado si faltan ingredientes ("Te falta: leche") o si el fogón está ocupado ("El fogón está ocupado") |

Hay un solo fogón. Con la cabaña en nivel 3 hay dos. Se puede salir del juego mientras se cocina.

### 19.14 Diálogo con vecino

**Cómo se abre:** botón de acción "Hablar". **Tipo:** caja en el tercio inferior de la pantalla, sobre el mundo. El HUD se oculta mientras dura. La cámara se acerca un poco al vecino.

| Elemento | Contenido | Comportamiento |
| --- | --- | --- |
| Retrato | Ilustración del vecino a la izquierda, sobresaliendo por encima de la caja | Cambia entre sus 6 expresiones según la frase |
| Nombre | Sobre la caja, junto al retrato, y 5 corazones de amistad |  |
| Texto | Hasta 3 líneas | Aparece letra a letra con el sonido propio del personaje. Tocar completa la frase; otro toque, pasa a la siguiente |
| Flecha | Abajo a la derecha, parpadeando | Indica que hay más texto |
| Respuestas | Hasta 3 botones encima de la caja, a la derecha | Solo cuando la conversación da a elegir |
| Botón | "Regalar" (icono de paquete) a la derecha de la caja | Abre la mochila filtrada por objetos regalables. Al regalar, el vecino reacciona: le encanta, le gusta, le da igual o no le gusta |
| Botón | "Saltar" arriba a la derecha | Cierra la conversación del día. No aparece en escenas de la historia |

Si ya se ha regalado ese día a ese vecino, "Regalar" se desactiva con "Mañana podrás darle otro regalo". Al subir la amistad aparece un corazón que se llena con un sonido.

### 19.15 Taller

**Cómo se abre:** hablando con el carpintero y eligiendo "Ver mejoras". **Tipo:** panel lateral derecho.

| Elemento | Contenido | Comportamiento |
| --- | --- | --- |
| Obra en curso | Arriba: "{mejora} · Termina {día} a las {hora}" con barra de progreso, o "Sin obras ahora" | Solo una obra a la vez |
| Categorías | "Cabaña", "Alojamientos", "Huerto", "Herramientas" |  |
| Ficha de mejora | Dibujo de antes y después, nombre ("Gallinero · Nivel 2"), beneficios en lista ("Plazas: 6 → 9", "Comedero para 2 días", "Puerta automática al atardecer"), coste en monedas y materiales ("1.500 monedas · Madera 20 · Clavos 10"), duración ("2 días") | Los materiales que faltan, en rojo, con un botón "Comprar resto" que los compra al momento |
| Requisitos | Si hace falta algo antes: "Necesitas la cabaña en nivel 2" | Ficha con candado |
| Botón | "Encargar" | Confirmación: "¿Encargar {mejora} por {coste}? Estará lista el {día} a las {hora}." |

Durante una obra, el edificio aparece con andamios en el mundo. Los animales siguen dentro y no pierden nada. Al terminar: aviso "¡{mejora} terminada!" y, si el jugador está fuera del juego, notificación.

### 19.16 Plaza: tablón y adopción

**Cómo se abre:** botón de acción "Mirar" frente al tablón de la plaza. **Tipo:** panel lateral derecho con dos pestañas.

**Pestaña "Encargos"**

Hasta 4 papeles clavados en el tablón, uno por encargo disponible. Cada papel muestra: retrato del vecino, petición ("Necesito 5 huevos para un bizcocho"), plazo si lo hay ("Antes del sábado"), recompensa ("120 monedas · +1 amistad") y botón "Aceptar". Máximo 3 aceptados a la vez: "Ya tienes 3 encargos. Termina uno antes." Se renuevan cada mañana a las 06:00.

**Pestaña "Adopción"**

Explicación arriba: "Si tienes más animales de los que puedes cuidar, un vecino puede darles un buen hogar." Lista de los animales de la granja agrupados por especie, con retrato, nombre, edad y cariño. Al elegir uno: botón "Entregar" y confirmación en dos pasos: "¿Dar a {nombre} en adopción? No volverá a la granja." y, si tiene 6 corazones o más, una segunda: "{nombre} te quiere mucho. ¿Seguro?". El perro no aparece en esta lista.

### 19.17 Festival

**Cómo se abre:** al llegar a la plaza durante el festival (primer sábado de cada estación, de 17:00 a 20:00 hora local). La plaza está decorada según la estación y todos los vecinos están allí. La alcaldesa explica el concurso en un diálogo y después se abre la pantalla.

| Elemento | Contenido |
| --- | --- |
| Título | Nombre del festival: "Feria de las flores", "Fiesta del agua", "Fiesta de la cosecha" o "Noche de las luces" |
| Explicación | Una frase: "Presenta tu mejor cosecha. Gana la de mayor calidad y tamaño." |
| Elegir participación | Primavera: cuadrícula de cultivos de la mochila. Otoño: platos cocinados. Verano: el perro participa solo (no hay que elegir). Invierno: no hay concurso, solo cena y regalos |
| Botón | "Presentar" (con confirmación) |
| Resultado | Podio con los 3 primeros (el jugador y 2 vecinos), puesto del jugador y premio: 1.º 1.000 monedas y objeto exclusivo, 2.º 500, 3.º 250. Todos los participantes reciben una cinta de recuerdo |

**Concurso de perros (verano):** 3 pruebas seguidas de unos 15 segundos cada una sobre la propia plaza: "Obediencia" (el jugador elige la orden que pide el juez entre las que el perro sabe), "Agilidad" (tocar en el momento justo para que salte) y "Cariño" (la nota depende del vínculo). Puntuación final de 0 a 30.

Si el jugador no va al festival no pasa nada: al día siguiente, carta de la alcaldesa: "Te echamos de menos en la fiesta."

### 19.18 Despedida

**Cuándo aparece:** la primera vez que el jugador entra en la granja después de que un animal o el perro llegue al final de su vida. Si muere estando el jugador dentro del juego, ocurre en ese momento. **Tipo:** escena a pantalla completa con bandas negras arriba y abajo. El HUD desaparece.

**Animal (unos 20 segundos)**

1. La cámara se acerca al animal, tumbado en su sitio favorito. Música de despedida.
2. El jugador se agacha y lo acaricia (animación automática).
3. Texto en el centro, una línea cada vez: "{nombre} ha llegado al final de su camino." y "Vivió {n} días en tu granja."
4. El animal se desvanece en luz suave.
5. Texto final: "Su recuerdo queda en el jardín." y botón "Continuar".

Si la causa fue enfermedad o un depredador (solo en modo normal), la frase 3 cambia a "No pudimos cuidar de {nombre} a tiempo." sin culpar al jugador con más texto.

**Perro (unos 60 segundos)**

1. Atardecer. El perro está tumbado en el porche de la cabaña.
2. El jugador se sienta a su lado. El perro apoya la cabeza en sus piernas.
3. Recuerdos en fundido: 3 momentos de su vida tomados del juego real (el día de la adopción, el primer truco aprendido y el festival en que participó, o los que haya). Si no hay suficientes, se usan dibujos genéricos de cachorro, adulto y mayor.
4. Texto: "{nombre} te acompañó {n} días." y "Gracias por cada paseo."
5. Botón "Continuar".

El botón "Continuar" aparece a los 5 segundos en el animal y a los 15 en el perro. No se pueden saltar antes. Después aparece la lápida en el jardín de recuerdos y, en el perro, el aviso "Dentro de 7 días la niña del pueblo quiere verte."

### 19.19 Mientras no estabas

**Cuándo aparece:** al volver al juego tras más de 6 horas fuera, después de la carga. **Tipo:** ventana centrada, con forma de hoja de diario, sobre el mundo oscurecido.

| Elemento | Contenido |
| --- | --- |
| Título | "Mientras no estabas" |
| Tiempo fuera | "Has estado fuera 2 días y 5 horas" |
| Urgente (primero, en rojo) | "Margarita está enferma", "El comedero del establo está vacío" |
| Novedades | "Ha nacido un cordero. ¡Ponle nombre!" (con botón para ponerle nombre aquí mismo), "Tus fresas están listas para cosechar", "La obra del gallinero está terminada" |
| Producción | "14 huevos, 2 leches y 1 lana esperan en la granja" |
| Clima | "Llovió ayer: tu huerto está regado" |
| Correo | "Tienes 1 carta nueva" |
| Perro | Siempre al final, con su retrato: "{nombre} te ha echado de menos" o "{nombre} ha estado vigilando la granja" |
| Botón principal | "Ir a la granja" |

Máximo 8 líneas. Si hay más, se agrupan ("Y 4 cosas más") y se ven desplazando. Las líneas urgentes tienen botón "Ver" que, al cerrar, lleva la cámara hasta el problema.

### 19.20 Ajustes

**Cómo se abre:** desde el menú principal o el botón de engranaje del HUD. **Tipo:** pantalla completa con 4 pestañas a la izquierda.

| Pestaña | Opción | Control | Valores y textos |
| --- | --- | --- | --- |
| "Juego" | "Modo de juego" | Selector | "Normal" o "Suave". Debajo: "En modo suave los animales no mueren por enfermedad ni por depredadores, y las plantas no se pierden." Se puede cambiar cuando se quiera |
| "Juego" | "Modo vacaciones" | Botón "Activar" y selector de días (1 a 14) | Activo: "Vacaciones hasta el {fecha}" y botón "Volver antes". No disponible: "Disponible de nuevo el {fecha}" |
| "Juego" | "Hemisferio" | Selector | "Automático", "Norte", "Sur" |
| "Juego" | "Idioma" | Selector | "Español", "English" |
| "Juego" | "Notificaciones" | Interruptor y horario | "Silencio de 22:00 a 08:00" (horas editables) |
| "Sonido" | "Música", "Ambiente", "Efectos" | 3 deslizadores de 0 a 100 | Suena un ejemplo al soltar |
| "Sonido" | "Vibración" | Interruptor |  |
| "Pantalla y accesibilidad" | "Tamaño del texto" | Selector | "100 %", "125 %", "150 %" con vista previa |
| "Pantalla y accesibilidad" | "Modo para daltonismo" | Selector | "Desactivado", "Protanopia", "Deuteranopia", "Tritanopia" |
| "Pantalla y accesibilidad" | "Subtítulos de sonidos" | Interruptor | Muestra en texto los sonidos importantes: "\[El perro ladra\]" |
| "Pantalla y accesibilidad" | "Reducir movimiento" | Interruptor | Quita temblores de cámara y animaciones de interfaz |
| "Pantalla y accesibilidad" | "Tamaño del joystick" | Selector | "Pequeño", "Normal", "Grande" |
| "Pantalla y accesibilidad" | "Lado del joystick" | Selector | "Izquierda" o "Derecha" (cambia de lado joystick y botón de acción) |
| "Cuenta" | "Copia en la nube" | Estado y botón | "Conectado con Google Play Juegos" o "iCloud", "Última copia: hoy 16:20", botones "Guardar ahora" y "Recuperar" (con confirmación) |
| "Cuenta" | "Borrar partida" | Botón rojo | La misma confirmación en dos pasos que "Nueva partida" |
| "Cuenta" | "Privacidad" y "Condiciones" | Enlaces | Abren el navegador |

Los cambios se aplican al momento, sin botón de guardar. Botón X arriba a la derecha para volver.

### 19.21 Créditos

Pantalla completa con fondo de la pradera de noche con luciérnagas. Los nombres suben solos y se puede desplazar con el dedo. Al final aparece una dedicatoria y un dibujo del perro del jugador (su raza y pelaje). Botón X arriba a la derecha. Música de créditos.

### 19.22 Textos de las notificaciones

Las notificaciones son opcionales y como máximo 2 al día (sección 5). Siempre llevan el nombre del animal o del perro para que sean cercanas.

| Situación | Texto |
| --- | --- |
| Animales sin comida desde hace 24 h | "{nombre} y los demás tienen hambre. ¿Pasas por la granja?" |
| Animal enfermo | "{nombre} no se encuentra bien." |
| Perro sin paseo en todo el día | "{nombre del perro} espera junto a la puerta con la correa." |
| Cosecha lista | "Tus {cultivo} están listos para cosechar." |
| Nacimiento | "¡Ha nacido una cría en tu granja!" |
| Obra terminada | "El carpintero ha terminado {mejora}." |
| Festival al día siguiente | "Mañana es {festival}. ¡Te esperan en la plaza!" |
| Plato cocinado | "{plato} está listo." (solo si el jugador ha salido del juego mientras cocinaba) |
