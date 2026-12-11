# Spec 009 — Tiempo y calendario: estaciones, hemisferio, luz del día y clima
Estado: implementada (11 dic 2026; validación en validacion.md)

Jira: épica QUER-4 «Reloj real, calendario y clima». Historias QUER-40 «Estaciones y hemisferio» (subtareas QUER-169, 170, 171), QUER-41 «Ciclo de luz del día» (QUER-172, 173), QUER-42 «Clima diario» (QUER-174, 175, 176), y el cierre de QUER-39 «Servicio de tiempo de juego» (QUER-166, 167, 168) y QUER-44 «Herramienta de tiempo acelerado (solo dev)» (QUER-180, 181). Sprint 3 · H2 Tiempo y jugador. GDD: sección 5 (Reloj y calendario, Clima; actualizada el 11 dic 2026 con las reglas de esta spec), sección 12 (Ajustes: hemisferio) y sección 15 (herramienta de tiempo acelerado). Dependencias: spec 001b (reloj de juego, última vez jugada, reloj que retrocede, límite de 60 días), spec 001c (menú de depuración y tiempo acelerado) y specs 004 y 008 (mapas de prueba de desarrollo y protocolo de medición).
Carpeta fijada por el usuario: specs/Estaciones/ (no sigue la convención NNN-nombre).
Revisada el 11 dic 2026 tras la clarificación: las respuestas del dueño del producto están en los RF; el cómo está en «Decisiones para el plan»; lo que quedó sin resolver está en «Riesgos anotados».

## Contexto y objetivo
Uno de los pilares del juego es que «el tiempo es el real»: la hora, el día y la estación son los del jugador, y el mundo cambia aunque no abra el juego. La base ya tiene un reloj de juego único, inyectable y a prueba de retrocesos (spec 001b) y una herramienta de tiempo acelerado solo para desarrollo (spec 001c). Falta lo que ese reloj tiene que decir al mundo:

1. **Qué estación es**, según el calendario real y el hemisferio del jugador.
2. **Cómo está la luz**: amanecer y atardecer fijos por estación, transiciones de una hora y una capa de color sobre el mundo.
3. **Qué tiempo hace**: un clima por día decidido a las 06:00 con probabilidades por estación, que puede cambiar una vez a lo largo del día. El clima de un día es siempre el mismo y queda guardado, y se puede consultar para los días en que el jugador no entró: la lluvia riega el huerto aunque nadie mire.

Estas reglas son la base de los cultivos de temporada, los festivales, el pasto y el heno, los depredadores nocturnos, el resumen «Mientras no estabas» y el HUD, que llegan en sprints posteriores. Todavía no hay mundo de producción, HUD ni pantalla de Ajustes. Por eso la luz y el clima se ven en los mapas de prueba de desarrollo, y la información se lee y se fuerza en el menú de depuración.

Sobre las historias que ya estaban cubiertas:
- **QUER-39**: sus criterios ya los cumple la spec 001b (hora local, última vez jugada, un retroceso del reloj da tiempo transcurrido cero, reloj falso en tests). Esta spec separa la hora que se ve de la que se simula y garantiza que un retroceso no altera un clima ya resuelto.
- **QUER-44**: sus criterios ya los cumple la spec 001c (×1, ×60, ×1440, saltar días, solo en dev). Esta spec la conecta con estaciones, luz y clima y amplía el menú de depuración.
- **QUER-40** queda abierta: su criterio «cambiable en Ajustes» llega con la pantalla de Ajustes (QUER-102, Sprint 4). Esta spec hace el dominio, el guardado y el control desde el menú de depuración.

Resultado visible (sabor dev): en los mapas de prueba el mundo se oscurece de noche, amanece y atardece a la hora de su estación, y llueve, nieva, hay niebla o tormenta según el día. Con el tiempo a ×1440 se ve pasar un día en un minuto. En el menú de depuración se leen la estación, el hemisferio, el amanecer y el atardecer, la fase de luz y el clima, se cambia el hemisferio y se fuerzan un clima y una estación.

## Usuarios
- El jugador (indirecto en esta versión): más adelante verá el mundo con la estación, la luz y el clima de su lugar real.
- El equipo de diseño y desarrollo, que comprueba en los mapas de prueba y con el tiempo acelerado que estaciones, luz y clima se comportan según el GDD y ajusta los valores en los datos de diseño.
- El dueño del producto, que revisa los colores de la luz y los efectos del clima (máximo 3 rondas) y mide el rendimiento en su móvil.
- Las features futuras (huerto, animales, festivales, HUD, resumen al volver), que consultan la estación, la fase de luz y el clima de cualquier día de la partida.

## Historias de usuario
- HU-1. Como jugador, quiero que la estación del juego sea la del calendario real de mi hemisferio para que el campo cambie al mismo ritmo que mi vida. (QUER-40)
- HU-2. Como jugador del hemisferio sur, quiero que el juego lo detecte solo y que pueda cambiarlo si se equivoca para que mi verano no sea invierno. (QUER-40; el cambio en Ajustes llega con QUER-102)
- HU-3. Como jugador, quiero ver amanecer, día, atardecer y noche a horas creíbles para cada estación para que el mundo se sienta vivo a cualquier hora en que juegue. (QUER-41)
- HU-4. Como jugador, quiero que cada día tenga su clima, que a veces cambie y que no cambie si vuelvo a mirarlo, para que los días no sean todos iguales y el mundo sea coherente. (QUER-42)
- HU-5. Como diseñador, quiero las fechas, las horas de luz, los colores, los factores y las probabilidades del clima en los datos de diseño para ajustarlos sin tocar el código. (QUER-40, 41, 42)
- HU-6. Como desarrollador, quiero saber si llovió en cualquier día de la partida, también en los que el jugador no entró, para que el huerto pueda contar la lluvia como riego. (QUER-42)
- HU-7. Como equipo, quiero ver y forzar estas reglas con el tiempo acelerado y el menú de depuración para probar un año en minutos. (QUER-44)

## Definiciones
- **Reloj de juego, última vez jugada, tiempo acelerado, menú de depuración:** los de las specs 001b y 001c.
- **Hora vista:** la hora local que da el dispositivo (o el reloj acelerado en dev), aunque haya retrocedido. Con ella se calculan la estación, la luz y el clima que se muestran.
- **Tiempo simulado:** el tiempo que avanza la simulación, con la regla de la spec 001b: nunca hacia atrás, en pasos de 15 minutos y con un máximo de 60 días por apertura.
- **Partida:** la partida guardada en el dispositivo. Al crearla se le asignan una semilla y una fecha de creación. **Crear la partida:** hasta que exista la creación de partida (QUER-46), es la primera apertura con la base de datos vacía. QUER-46 guardará la semilla y la fecha en el mismo sitio.
- **Estación:** primavera, verano, otoño o invierno. **Hemisferio norte:** primavera del 20 mar al 20 jun, verano del 21 jun al 22 sep, otoño del 23 sep al 20 dic e invierno del 21 dic al 19 mar, todas las fechas incluidas, de 00:00 a 23:59 hora local. **Hemisferio sur:** las estaciones se invierten, con las mismas fechas (del 20 mar al 20 jun es otoño, etc.).
- **Preferencia de hemisferio:** Automático, Norte o Sur. **Hemisferio efectivo:** el que se usa para calcular. En Automático se deduce de la región (país) del dispositivo.
- **Hora de amanecer y de atardecer:** la mitad de su transición de luz. Valores por estación: primavera 07:30 y 20:30, verano 06:45 y 21:30, otoño 08:00 y 19:30, invierno 08:30 y 18:15.
- **Transición de luz:** 60 minutos de reloj de juego, de 30 minutos antes a 30 minutos después de la hora de amanecer o de atardecer.
- **Fase de luz:** noche, amanecer (transición), día o atardecer (transición).
- **Punto de referencia de luz:** un color RGB y una intensidad. Por estación hay cuatro: noche, mitad del amanecer, día y mitad del atardecer.
- **Luz final:** color de la fase × intensidad × factor del clima. Se aplica sobre el mundo como una capa que multiplica sus colores. Los sprites se renderizan con luz neutra (GDD §13).
- **Clima:** soleado, nublado, lluvia, tormenta, nieve o niebla. **Lluvia (para el riego):** clima lluvia o tormenta.
- **Día de clima:** empieza a las 06:00 locales de una fecha y acaba al empezar el siguiente. Si esas 06:00 no existen por un cambio de hora, empieza en la primera hora válida posterior; si se repiten, la primera vez. Puede durar 23, 24 o 25 horas. Antes de las 06:00 sigue el día de clima anterior. **Estación del día de clima:** la que haya en sus 06:00.
- **Clima de la mañana / clima de la tarde / hora del cambio:** el clima con el que empieza el día de clima; y, si hay cambio, el minuto en que cambia y el clima desde ese minuto hasta el final del día de clima.
- **Día resuelto:** un día de clima cuyo resultado (fecha, clima de la mañana, clima de la tarde, hora del cambio y estación) ya está guardado. No se vuelve a calcular nunca. **Día sin resolver:** el que aún no se ha mostrado ni usado.
- **Fundido de vuelta:** paso de 1 segundo real desde lo que se veía hasta el estado correcto, al volver de una pausa o del segundo plano.

## Requisitos funcionales

### Estaciones y hemisferio (QUER-40)
- RF-1. EL SISTEMA calculará la estación de cualquier fecha a partir de la fecha local y del hemisferio efectivo, con las fechas de las Definiciones.
- RF-2. EL SISTEMA leerá las fechas de inicio de cada estación desde los datos de diseño.
- RF-3. CUANDO la hora vista pase de las 23:59 del último día de una estación a las 00:00 del primero de la siguiente, EL SISTEMA dará la estación nueva sin reiniciar la partida ni la pantalla, y la luz pasará a la de la estación nueva con el fundido de RF-17.
- RF-4. EL SISTEMA guardará en el dispositivo la preferencia de hemisferio. Si nunca se ha cambiado, será Automático.
- RF-5. MIENTRAS la preferencia sea Norte o Sur, EL SISTEMA usará ese hemisferio.
- RF-6. MIENTRAS la preferencia sea Automático, EL SISTEMA usará el hemisferio sur solo si la región (país) del dispositivo figura en la lista de países del hemisferio sur de los datos de diseño. Con cualquier otra región, o sin región, usará el norte. No se usan zonas horarias.
- RF-7. MIENTRAS la preferencia sea Automático, CUANDO se abra el juego, EL SISTEMA volverá a deducir el hemisferio con la región de ese momento.
- RF-8. CUANDO cambie el hemisferio efectivo (por la preferencia o por RF-7), EL SISTEMA aplicará al momento la estación y la luz del hemisferio nuevo. El clima solo cambiará en los días sin resolver (RF-24).
- RF-9. SI falla la lectura o el guardado de la preferencia de hemisferio, o el valor guardado no es válido, ENTONCES EL SISTEMA lo registrará en el log y usará el hemisferio norte, sin bloquear el juego.

### Ciclo de luz del día (QUER-41)
- RF-10. EL SISTEMA calculará la fase de luz de cualquier instante a partir de la hora vista y de la estación de esa fecha, con las horas de amanecer y atardecer y la transición de las Definiciones.
- RF-11. EL SISTEMA leerá desde los datos de diseño las horas de amanecer y atardecer, la duración de las transiciones (60 minutos) y los cuatro puntos de referencia de luz de cada estación.
- RF-12. EL SISTEMA aplicará la luz final sobre todo el mundo de los mapas de prueba, por debajo de la interfaz (botones, joystick, contadores y menús no se tiñen).
- RF-13. MIENTRAS dure una transición, EL SISTEMA interpolará de forma lineal, por separado, cada componente RGB del color y la intensidad: de la noche (o del día) a la mitad de la transición, y de ahí al día (o a la noche).
- RF-14. MIENTRAS se juega a ×1, EL SISTEMA no cambiará ningún componente de la luz final más de 1/255 entre dos muestras separadas 1 segundo. Quedan fuera el fundido de vuelta (RF-38) y los saltos de días en dev (RF-44).
- RF-15. EL SISTEMA multiplicará la intensidad de la luz por el factor del clima actual, de día, de noche y durante las transiciones, con los factores de los datos de diseño (soleado 1,0; nublado 0,85; niebla 0,85; nieve 0,9; lluvia 0,75; tormenta 0,65). El factor no cambia el color.
- RF-16. CUANDO cambie el clima (por el cambio de la tarde o por un día de clima nuevo), EL SISTEMA pasará del factor y de los efectos del clima anterior a los del nuevo en 10 minutos de reloj de juego.
- RF-17. CUANDO cambie la estación, EL SISTEMA pasará de la luz de la estación anterior a la de la nueva en 10 minutos de reloj de juego.
- RF-18. MIENTRAS coincidan varias transiciones (luz del día, clima, estación), EL SISTEMA calculará cada una por separado y multiplicará sus resultados.

### Clima diario (QUER-42)
- RF-19. CUANDO se cree la partida (hasta QUER-46: en la primera apertura con la base de datos vacía), EL SISTEMA le asignará una semilla de clima propia y guardará la semilla y la fecha de creación. En las aperturas siguientes las leerá sin cambiarlas.
- RF-20. EL SISTEMA decidirá el clima de la mañana de un día de clima con las probabilidades de su estación que fijan los datos de diseño.
- RF-21. EL SISTEMA decidirá, con la probabilidad de cambio de su estación que fijan los datos de diseño (0,3 al inicio en todas), si el día de clima cambia una vez. Si cambia, el clima de la tarde se elegirá entre los climas de la estación salvo el de la mañana, con sus probabilidades renormalizadas, y la hora del cambio será un minuto elegido de forma uniforme en [10:00, 20:00). Si no queda ningún otro clima con probabilidad mayor que 0, el día no cambia.
- RF-22. EL SISTEMA solo dará nieve (de mañana o de tarde) en días de clima de invierno.
- RF-23. EL SISTEMA calculará un día sin resolver solo a partir de la semilla de la partida, de la fecha y de la estación de ese día de clima: con la misma semilla, fecha, hemisferio y datos de diseño, el resultado será siempre el mismo.
- RF-24. CUANDO un día de clima se muestre o se use por primera vez (también al calcular una ausencia o al responder RF-26), EL SISTEMA lo guardará como día resuelto y desde entonces devolverá siempre ese resultado, aunque después cambien el hemisferio, la región, la preferencia o los datos de diseño.
- RF-25. EL SISTEMA conservará los días resueltos de los últimos 60 días, como el límite de la spec 001b, y podrá borrar los más antiguos.
- RF-26. EL SISTEMA responderá qué clima hay en un instante y si un día de clima tuvo lluvia (lluvia o tormenta, de mañana o de tarde), para cualquier día desde la creación de la partida hasta hoy, también los días en que el jugador no abrió el juego.
- RF-27. SI se pide el clima de un día futuro, anterior a la creación de la partida o de hace más de 60 días, ENTONCES EL SISTEMA devolverá un error «fuera de rango» y no calculará ni guardará nada.
- RF-28. MIENTRAS el jugador esté en un mapa de prueba, CUANDO llegue la hora del cambio o empiece un día de clima nuevo, EL SISTEMA mostrará el clima nuevo sin salir del mapa, con la transición de RF-16.
- RF-29. SI cambia la zona horaria a mitad de un día de clima, ENTONCES EL SISTEMA seguirá usando ese día si ya está resuelto. Si con la hora nueva la hora del cambio ya ha pasado, aplicará el clima de la tarde con su transición.

### Efectos visibles del clima (QUER-175)
- RF-30. MIENTRAS el clima sea lluvia, EL SISTEMA mostrará lluvia sobre el mundo de los mapas de prueba.
- RF-31. MIENTRAS el clima sea tormenta, EL SISTEMA mostrará lluvia más densa y rápida que la de RF-30, y destellos de luz cada 8 a 25 segundos (intervalo al azar), de 150 ms de duración y +40 % de brillo sobre la luz final.
- RF-32. MIENTRAS el clima sea nieve, EL SISTEMA mostrará nieve cayendo sobre el mundo de los mapas de prueba.
- RF-33. MIENTRAS el clima sea niebla, EL SISTEMA mostrará un velo que rebaja el contraste del mundo de los mapas de prueba.
- RF-34. MIENTRAS el clima sea soleado o nublado, EL SISTEMA no mostrará ningún efecto: nublado solo cambia la luz (RF-15).
- RF-35. EL SISTEMA leerá de los datos de diseño la densidad, la velocidad, la inclinación, la opacidad y el color de cada efecto, el velo de la niebla y los límites de los destellos. Los tests comprobarán que se aplican los valores de los datos con una tolerancia del 1 %.
- RF-36. EL SISTEMA dibujará los efectos sobre toda la vista, también fuera del mapa y en su borde en zigzag, con la cámara quieta o en movimiento, por debajo de la interfaz y de forma que acompañen a la cámara (no se quedan atrás al moverla).
- RF-37. EL SISTEMA combinará luz, efectos y destellos multiplicándolos, sin reglas especiales para la noche (tormenta, niebla o nieve de noche).
- RF-38. MIENTRAS la partida esté en segundo plano o en pausa, EL SISTEMA detendrá los efectos y los destellos. CUANDO vuelva, mostrará el estado de la hora vista actual con un fundido de vuelta. Si esa hora cae dentro de una transición, la mostrará en ese punto.

### Hora vista, retrocesos y datos (cierre de QUER-39)
- RF-39. EL SISTEMA calculará la estación, la luz y el clima con la hora vista del reloj de juego (o del acelerado en dev), nunca con otra fuente de hora. Lo que se simula sigue la regla del tiempo simulado de la spec 001b: nada se simula hacia atrás.
- RF-40. SI el reloj del dispositivo retrocede, ENTONCES EL SISTEMA mostrará la estación, la luz y el clima de la hora vista, sin cambiar ningún día resuelto ni simular hacia atrás.
- RF-41. SI la hora vista es anterior a la fecha de creación de la partida, ENTONCES EL SISTEMA mostrará el clima del día de creación y lo registrará en el log.
- RF-42. CUANDO la hora vista avance de golpe (reloj adelantado, hasta el año 2100), EL SISTEMA lo aceptará. Los días intermedios solo se calcularán y resolverán si algo los pide.
- RF-43. EL SISTEMA validará los datos de diseño de estaciones, luz y clima al cargarlos:
  - en cada estación, las probabilidades del clima suman 1 (±0,001) y al menos un clima tiene probabilidad mayor que 0;
  - la nieve tiene probabilidad 0 fuera del invierno;
  - las transiciones de luz no cruzan la medianoche ni se solapan;
  - los factores, intensidades, densidades y opacidades están dentro de rango.

  SI los datos no son válidos, ENTONCES EL SISTEMA lo registrará en el log como error, sin pantalla en blanco, y usará estos valores por defecto según lo que falle:
  - si son del clima (falta un clima, una estación o la lista de países del sur, o fallan sus reglas): soleado como clima;
  - si son de la luz: luz neutra fija (blanco, intensidad 1, sin transiciones);
  - si son de las estaciones: las fechas del hemisferio norte de las Definiciones.

  Estos valores por defecto van fijos en el código: es una excepción aprobada a la regla de que las reglas de juego van en los datos. Un test de CI leerá el fichero real de datos y fallará si no es válido.

### Herramienta de tiempo acelerado y menú de depuración (cierre de QUER-44)
- RF-44. DONDE el sabor sea dev, MIENTRAS el tiempo acelerado esté activo, EL SISTEMA hará avanzar estaciones, luz y clima al ritmo del reloj acelerado (a ×1440 un día completo pasa en 1 minuto real). Los saltos de días se aplicarán de golpe, sin transición.
- RF-45. DONDE el sabor sea dev, EL SISTEMA mostrará en el menú de depuración:
  - la preferencia de hemisferio y el hemisferio efectivo;
  - la región del dispositivo y la zona horaria, tal cual;
  - la estación con su primer y último día;
  - el amanecer y el atardecer de hoy y la fase de luz actual;
  - el clima de la mañana y, si lo hay, la hora del cambio y el clima de la tarde;
  - si el día está resuelto.
- RF-46. DONDE el sabor sea dev, EL SISTEMA permitirá cambiar la preferencia de hemisferio (Automático, Norte o Sur) desde el menú de depuración, y se guardará igual que en RF-4.
- RF-47. DONDE el sabor sea dev, EL SISTEMA permitirá forzar desde el menú de depuración un clima y una estación para lo que se ve (luz y efectos), y quitar el forzado. El forzado no se guarda entre aperturas, no resuelve ni cambia ningún día y no altera la respuesta de RF-26.
- RF-48. DONDE el sabor sea prod, EL SISTEMA no mostrará nada de RF-45 a RF-47. Estaciones, luz y clima se seguirán calculando, y la preferencia de hemisferio guardada se respetará.
- RF-49. Todos los textos visibles nuevos (estaciones, fases de luz, climas, hemisferios y etiquetas del menú de depuración) estarán en español e inglés en los archivos de traducción, con botones de 14 caracteres como máximo. Las horas se formatearán según el idioma (24 horas en español).

## Requisitos no funcionales
- RNF-1. Rendimiento. Protocolo de la spec 008 en el móvil físico del dueño del producto, en profile: 5 s de calentamiento, 20 s de captura, 3 repeticiones, media y p95. La base es el mapa grande sin capa ni efectos. Criterio relativo: en el peor caso, tormenta de noche, el p95 del tiempo de fotograma no subirá más de 2 ms respecto de la base. El valor absoluto frente a 16,6 ms se informa, pero no es criterio. El mapa de 12 × 12 solo se revisa a ojo.
- RNF-2. Fotosensibilidad: los destellos no superarán 3 por segundo (con el intervalo de 8 a 25 s de RF-31 hay como mucho uno cada 8 s).
- RNF-3. Determinismo: el clima de un día sin resolver depende solo de la lógica del juego, sin servicios ni generadores de la plataforma, así que es idéntico en Android, en iOS y en los tests. Se comprueba con un test de vector fijo: 365 días seguidos con una semilla dada deben dar exactamente los resultados guardados en un fichero de referencia. No hace falta probarlo en un dispositivo iOS.
- RNF-4. Distribución: en 10.000 días de clima simulados por estación, la frecuencia de cada clima de la mañana, la de cada clima de la tarde (sobre los días con cambio) y la de la hora del cambio en franjas de 1 hora estarán a ±2 puntos porcentuales de lo esperado. La frecuencia de días con cambio también. (QUER-176)
- RNF-5. Testeabilidad: todo el cálculo de estación, luz y clima se prueba con el reloj falso y sin dispositivo, incluidas las fechas frontera (QUER-171), los años bisiestos y los días con cambio de hora. El azar de los efectos es inyectable y con semilla, para que los tests sean reproducibles.
- RNF-6. Privacidad: la región se lee de la configuración del propio dispositivo, sin servicios de ubicación ni de red (constitución, principio 5).

## Casos límite
- Fechas frontera: 19/20 mar, 20/21 jun, 22/23 sep y 20/21 dic, a las 23:59 y a las 00:00, en los dos hemisferios (RF-1, RF-3).
- Entre las 00:00 y las 06:00 del primer día de una estación, la luz ya es de la estación nueva y el clima todavía es del día de clima anterior, de la estación vieja. Aceptado: por ejemplo, puede nevar de madrugada el 20 de marzo en el norte. RF-22 se cumple porque ese día de clima es de invierno.
- 29 de febrero: invierno en el norte y verano en el sur. Su clima se decide igual que el de cualquier otro día.
- Cambio de hora: el amanecer y el atardecer siguen la hora local de reloj. El día de clima empieza según las Definiciones y puede durar 23 o 25 h. Es un test.
- Sin región en el dispositivo, o con una región ecuatorial que no está en la lista: hemisferio norte (RF-6).
- La preferencia cambia de Norte a Sur con el día de hoy ya resuelto: la estación y la luz cambian al momento, pero el clima de hoy se mantiene (RF-8, RF-24). Puede quedar, por ejemplo, nieve en un día que ahora es de verano hasta las 06:00 siguientes.
- Abrir el juego antes de las 06:00: se ve el clima del día de clima anterior.
- Abrir el juego por primera vez a las 15:00 un día con cambio a las 12:00: se ve el clima de la tarde, sin transición, porque no hay nada anterior que fundir.
- Volver del segundo plano justo a la hora del cambio o a las 06:00: el estado sale de la hora vista. Si cae dentro de una transición, se muestra en ese punto (RF-38).
- Reloj retrocedido a un día ya resuelto: se ve ese clima guardado (RF-40). A un día anterior a la creación: se ve el del día de creación y queda en el log (RF-41).
- Reloj adelantado años: se acepta, y solo se resuelve el día que se pide (RF-42).
- Ausencia de más de 60 días: solo se pueden consultar los últimos 60 días. Lo anterior da «fuera de rango» (RF-27), igual que el límite de simulación de la spec 001b.
- Una estación con un solo clima posible: ese día nunca cambia (RF-21). No es un error.
- Datos con nieve en primavera, probabilidades que no suman 1 o falta de la lista del sur: error en el log y soleado (RF-43).
- Clima forzado en dev mientras el día real es otro: se ve el forzado, pero «¿llovió?» responde con el real (RF-47).
- Salto de días o ×1440 en dev que cruza una frontera de estación o la hora de un cambio: el cambio se aplica de golpe en el salto (RF-44) y con transición a ×1440.

## Fuera de alcance
- La pantalla de Ajustes y su selector de hemisferio (QUER-102, Sprint 4). QUER-40 queda abierta hasta entonces.
- La creación de partida y el borrado de partida (QUER-46, QUER-56): aquí solo se exige que una partida creada tenga semilla y fecha de creación. Ver riesgos.
- El HUD con la hora, la estación y el clima, y su ventanita (QUER-99, Sprint 4).
- El riego del huerto por la lluvia: esta spec solo responde si llovió (RF-26).
- Las reacciones al clima y a la noche: animales y perro asustados, el perro que se sacude o juega con la nieve, el perro durmiendo, el búho y las luciérnagas, el zorro nocturno, el gallinero que se cierra.
- Las paletas de suelo, árboles y plantas por estación, y los tilesets de nieve.
- Música y ambientes por estación, hora y clima.
- El resumen «Mientras no estabas» (QUER-76) y la simulación al volver (QUER-43).
- Pasto y heno (QUER-73), festivales.
- El modo «Reducir movimiento» de Accesibilidad aplicado a los efectos (QUER-103).
- La prueba de controles con jugadores (QUER-38).

## Criterios de finalización
- Todos los RF tienen un test o una comprobación manual en el emulador, en horizontal y con el sabor dev. Las fechas frontera, los años bisiestos, el cambio de hora, el retroceso del reloj y la continuidad de RF-14 están cubiertos con el reloj falso.
- Pasan los tests de distribución (RNF-4), de vector fijo (RNF-3) y de los datos reales (RF-43).
- En el emulador, forzando clima y estación desde el menú de depuración y con el tiempo a ×1440 en el mapa grande, se ven un día completo con transiciones suaves, las cuatro estaciones y los cuatro efectos.
- El dueño del producto aprueba en una revisión los colores de la luz, el velo de la niebla y los efectos (máximo 3 rondas, como en la spec 007), a partir de los valores propuestos en «Decisiones para el plan».
- La medición de RNF-1 consta en la validación, con la comparación con la base.
- El sabor prod no muestra ninguna herramienta de depuración nueva.
- `flutter analyze` sin avisos, `flutter test` en verde y la cobertura mínima de la constitución cumplida. Las tablas nuevas tienen migración y test de migración.
- En Jira: QUER-39 y QUER-44 se cierran, y la validación nombra qué RF de las specs 001b, 001c y de esta cubre cada criterio de aceptación. QUER-41 y QUER-42 se cierran. QUER-40 queda abierta con un comentario: falta Ajustes (QUER-102).

## Decisiones para el plan (resueltas el 11 dic 2026 por el dueño del producto)
- **Aprobado de antemano:** tablas nuevas de Drift para la preferencia de hemisferio, para los días de clima resueltos y para la partida (una sola fila con la semilla y la fecha de creación, que también usará QUER-46), con su migración y su test de migración; los registros en core/di; la conexión con core/time. Para cualquier otro cambio en core/ hay que preguntar. Sin dependencias nuevas.
- **Azar del clima:** un generador pseudoaleatorio propio, en Dart puro y sin APIs de plataforma, sembrado con un hash de la semilla de la partida y la fecha.
- **Región:** el código de país del locale del dispositivo, sin dependencias. La lista de países del sur va en los datos de diseño.
- **Errores:** los casos de uso devuelven Failure (fpdart), registran con AppLogger y usan el valor por defecto (norte o soleado). Hay tests de éxito, error y vacío para la preferencia de hemisferio y para los días resueltos.
- **Formato de horas:** con intl (ya es dependencia) según el idioma.
- **Fichero de vector fijo:** 365 días con una semilla dada, versionado con los tests.
- **Azar de los efectos:** inyectado con semilla.
- **Medición:** la sonda y el protocolo de la spec 008.
- **Valores iniciales propuestos, pendientes de la revisión del dueño del producto:**
  - **Luz.** Salen de las capas de docs/guia-estilo.pdf (página 5: amanecer #FFB070 al 20 %, atardecer #E86A3A/#5A3A7A al 30 % y noche #0A1434 al 56 %), pasadas a color × intensidad. La noche se mezcla un 30 % con el tinte de sombra de cada estación (página 4). El día es neutro.

    | Estación | Noche | Mitad del amanecer | Día | Mitad del atardecer |
    | --- | --- | --- | --- | --- |
    | Primavera | #E3EFFF · 0,54 | #FFEFE2 · 0,92 | #FFFFFF · 1,00 | #FFE4E7 · 0,89 |
    | Verano | #EBF2FF · 0,56 | #FFEEE0 · 0,94 | #FFFFFF · 1,00 | #FFE2E5 · 0,88 |
    | Otoño | #D5DFFF · 0,55 | #FFEFE2 · 0,92 | #FFFFFF · 1,00 | #FFE4E7 · 0,89 |
    | Invierno | #CFDCFF · 0,55 | #FFF2E8 · 0,90 | #FFFFFF · 1,00 | #FFE8EB · 0,90 |

  - **Niebla.** Velo de color #DCE3E8 (entre el cielo de invierno y el papel de la guía) con opacidad 0,35 sobre el mundo, lo que deja el contraste en el 65 %. Encima, dos bandas suaves con 0,10 de opacidad extra que se desplazan a 6 dp/s.
  - **Lluvia.** 120 gotas por pantalla, 900 dp/s, inclinación 12°, opacidad 0,45, color #BFD0DC.
  - **Tormenta.** 260 gotas, 1300 dp/s, 20°, opacidad 0,55, más los destellos de RF-31.
  - **Nieve.** 90 copos, 60 dp/s, vaivén lateral de 20 dp, opacidad 0,85, color #F4F6F8 (nunca blanco puro, como pide la guía).

## Riesgos anotados (sin resolver)
- **Columna antigua de fecha de creación.** La columna de fecha de creación que dejó la spec 001b en el estado de sesión sigue sin escribirse. La fecha que vale es la de la tabla nueva de la partida. No se toca la columna vieja sin preguntar, porque estaría en core/.
- **Guía de estilo desactualizada.** docs/guia-estilo.pdf (página 5) conserva las horas de amanecer y atardecer antiguas y describe la luz como capas superpuestas con opacidad, no como color × intensidad. Si contradice al GDD, manda el GDD. No se toca en esta spec: queda como aviso para el equipo de arte.
- **Nieve en verano tras cambiar el hemisferio.** Si el día de hoy ya está resuelto, su clima se mantiene hasta las 06:00 siguientes aunque la estación haya cambiado (caso límite aceptado). Puede verse raro en la revisión.
- **Días resueltos borrados.** Si la fecha de creación tiene más de 60 días y su día resuelto se ha borrado, RF-41 recalcula ese día. El resultado podría no coincidir con el que se vio si después cambiaron el hemisferio o los datos.
- **Región del dispositivo distinta del lugar real.** Por ejemplo, un dispositivo en inglés de EE. UU. usado en Australia da hemisferio norte. Hasta que exista Ajustes, en prod no se puede corregir.
