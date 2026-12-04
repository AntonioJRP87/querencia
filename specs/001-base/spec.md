# Spec 001 — Base técnica del proyecto
Estado: dividida en 001a-cimientos, 001d-plataforma, 001b-tiempo-guardado y 001c-datos-herramientas (referencia de numeración de RF; los requisitos se implementan en las tres)

Jira: épica QUER-1; historias QUER-21, 22, 23, 24, 25, 26, 27, 28 y 29; subtareas QUER-116 a QUER-141. GDD: sección 15 (Notas técnicas).

## Contexto y objetivo
Querencia es un simulador de vida rural para móvil, de un jugador, sin conexión y solo en horizontal, que se juega en tiempo real del dispositivo. Antes de construir ninguna funcionalidad de juego hace falta una base común: estructura de capas, análisis de código, dependencias, errores, rutas, idiomas, sabores dev/prod, datos de diseño, reloj de juego y guardado local.

Objetivo: dejar esa base lista y verificable, para que las siguientes specs añadan funcionalidades sin tocar los cimientos. No hay pantallas de negocio: solo una pantalla de inicio de prueba con un componente de juego que demuestra que todo funciona en conjunto.

## Usuarios
- Equipo de desarrollo: construye sobre la base y necesita reglas claras, tests y herramientas de depuración.
- Equipo de diseño: ajusta valores de juego (precios, tiempos, edades) sin tocar código.
- Jugador (indirecto): no ve funcionalidades todavía, pero la base le garantiza que su partida no se pierde y que el juego respeta su idioma y su orientación.

## Historias de usuario
- HU-1. Como desarrollador, quiero una estructura de carpetas por capas con reglas de dependencia documentadas y comprobadas, para que el código crezca ordenado. (QUER-21, 22)
- HU-2. Como desarrollador, quiero análisis estático y formato exigidos sin avisos, para mantener la calidad desde el primer día. (QUER-22)
- HU-3. Como desarrollador, quiero un único punto donde se registran y se reinician las dependencias, para poder testear con piezas falsas. (QUER-23)
- HU-4. Como desarrollador, quiero que los fallos esperados se devuelvan como resultados y no como excepciones, y que se registren en un solo lugar, para tratarlos de forma uniforme. (QUER-26)
- HU-5. Como desarrollador, quiero rutas declaradas con nombre, incluida la redirección según exista o no una partida guardada, para navegar sin cadenas sueltas. (QUER-24)
- HU-6. Como jugador, quiero el juego en español o en inglés, para entender todos los textos. (QUER-25)
- HU-7. Como desarrollador, quiero sabores dev y prod instalables a la vez, con herramientas de depuración solo en dev, para probar sin riesgo para la versión real. (QUER-28)
- HU-8. Como diseñador, quiero que animales, cultivos, recetas, precios, vecinos, horarios y misiones vivan en archivos de datos validados, para cambiar valores sin tocar código. (QUER-29)
- HU-9. Como desarrollador y como jugador, quiero un reloj de juego único, inyectable y a prueba de retrocesos, para que la simulación sea predecible y testeable. (GDD 15)
- HU-10. Como jugador, quiero que mi progreso se guarde en el dispositivo de forma continua y segura, para no perderlo nunca. (GDD 15)
- HU-11. Como jugador, quiero que el juego solo se muestre en horizontal, para tener el campo de visión previsto. (QUER-21)
- HU-12. Como desarrollador, quiero que cada cambio pase por una comprobación automática y que existan builds de Android e iOS de la rama principal, para detectar roturas pronto. (QUER-27)
- HU-13. Como desarrollador, quiero una pantalla de inicio de prueba con un componente de juego, para comprobar en el emulador que la base funciona de extremo a extremo.

## Definiciones
- **Reloj de juego:** servicio único que da la hora local del dispositivo y la última vez que se jugó. Ninguna otra pieza lee la hora del sistema.
- **Paso de simulación:** unidad de 15 minutos con la que se recupera el tiempo transcurrido al abrir el juego.
- **Tiempo acelerado:** herramienta solo para el equipo que hace avanzar el reloj de juego más rápido que el real o salta días.
- **Datos de diseño:** valores de juego editables en archivos de datos, sin tocar código.
- **Partida guardada:** conjunto de datos del jugador almacenado en el dispositivo.
- **Pantalla de inicio de prueba:** pantalla provisional sin lógica de negocio, que se retirará cuando exista la primera pantalla real.

## Requisitos funcionales

### Estructura y calidad (QUER-21, 22)
- RF-1. EL SISTEMA organizará el código en un área común, un área por funcionalidad (con capas de dominio, datos y presentación) y un área de juego.
- RF-2. EL SISTEMA documentará en el README la estructura y las reglas de dependencia entre capas.
- RF-3. SI un archivo de dominio depende de datos, de presentación o del framework de interfaz, ENTONCES EL SISTEMA hará fallar un test que revisa los imports de cada capa (sin añadir dependencias nuevas).
- RF-4. SI un archivo del área de juego accede directamente a datos, ENTONCES EL SISTEMA hará fallar ese mismo test de imports; el juego solo usa casos de uso.
- RF-5. EL SISTEMA no tendrá avisos de análisis estático (very_good_analysis) ni archivos sin formatear.

### Dependencias y errores (QUER-23, 26)
- RF-6. EL SISTEMA tendrá un único contenedor de dependencias con un registro por funcionalidad; los servicios se crean al primer uso y los Bloc se crean nuevos en cada petición.
- RF-7. CUANDO un test lo solicite, EL SISTEMA reiniciará el contenedor de dependencias dejándolo vacío.
- RF-8. EL SISTEMA expresará los fallos esperados de un caso de uso como un tipo de error común dentro de un resultado Either (fpdart), sin lanzar excepciones hacia presentación.
- RF-9. CUANDO se produzca un error, EL SISTEMA lo registrará mediante un único registrador de eventos.

### Navegación (QUER-24)
- RF-10. EL SISTEMA declarará las rutas con nombres constantes para: carga, menú, crear personaje, elegir cachorro, juego, cuaderno, mapa, ajustes y créditos.
- RF-11. EL SISTEMA declarará los paneles sobre el juego (mochila, fichas, tienda, etc.) como rutas hijas de la ruta del juego.
- RF-12. SI no existe partida guardada, ENTONCES EL SISTEMA redirigirá a la ruta de crear personaje; SI existe, ENTONCES permitirá entrar al juego. Esta redirección se verifica solo con tests: la ruta inicial de la app en esta spec es la pantalla de inicio de prueba (RF-39).

### Idiomas (QUER-25)
- RF-13. EL SISTEMA mostrará todos los textos visibles desde los archivos de traducción en español e inglés, con las mismas claves en ambos.
- RF-14. SI una clave existe en un idioma y no en el otro, ENTONCES EL SISTEMA hará fallar un test.
- RF-15. EL SISTEMA soportará plurales y marcadores de posición ({nombre}, {n}) en las traducciones, y formateará fechas, horas, números y monedas según el idioma activo.
- RF-16. CUANDO se cambie el idioma, EL SISTEMA actualizará los textos visibles sin reiniciar la app y recordará la elección en el siguiente arranque.
- RF-46. DONDE el sabor sea dev, EL SISTEMA ofrecerá en el menú de depuración un selector de idioma (español, inglés) que aplica RF-16; el cambio de idioma se verifica con tests y con este selector.
- RF-17. DONDE el dispositivo tenga un idioma distinto de español o inglés y no haya elección guardada, EL SISTEMA usará inglés.

### Sabores y herramientas de equipo (QUER-28)
- RF-18. EL SISTEMA tendrá dos sabores, dev y prod, con identificadores de aplicación distintos para poder instalarlos a la vez en un mismo dispositivo.
- RF-19. DONDE el sabor sea dev, EL SISTEMA ofrecerá un menú de depuración con la herramienta de tiempo acelerado.
- RF-20. DONDE el sabor sea prod, EL SISTEMA no incluirá ninguna herramienta de depuración ni de tiempo acelerado.
- RF-21. MIENTRAS el tiempo acelerado esté activo, EL SISTEMA permitirá avanzar el reloj de juego a ×1, ×60 y ×1440 y saltar días.
- RF-47. DONDE el sabor sea dev, EL SISTEMA ofrecerá en el menú de depuración la acción «Simular ausencia de N días», que retrasa N días la última vez jugada guardada para que la siguiente apertura recupere ese tiempo (con el límite de RF-28).
- RF-48. DONDE el sabor sea dev, EL SISTEMA conservará el estado del tiempo acelerado y de la ausencia simulada entre aperturas; en prod no se conserva nada de esto.

### Datos de diseño (QUER-29)
- RF-22. EL SISTEMA leerá animales, cultivos, recetas, precios, vecinos, horarios y misiones desde archivos de datos editables, nunca desde valores fijos en el código.
- RF-23. DONDE el sabor sea dev, CUANDO arranque la app, EL SISTEMA validará los datos de diseño contra su esquema.
- RF-24. SI un dato de diseño no cumple su esquema, ENTONCES EL SISTEMA mostrará en dev un mensaje que indique archivo, campo y motivo del error.
- RF-25. DONDE el sabor sea prod, SI un dato de diseño no es válido, ENTONCES EL SISTEMA registrará el error y mostrará una pantalla de error genérica, sin arrancar con datos corruptos.
- RF-49. SI algún archivo de datos de diseño no cumple su esquema, ENTONCES EL SISTEMA hará fallar un test en la comprobación automática, bloqueando la integración.

### Reloj de juego (GDD 15)
- RF-26. EL SISTEMA obtendrá la hora de juego únicamente a través del reloj de juego único, que usa la hora local del dispositivo.
- RF-27. CUANDO el juego se cierre o pase a segundo plano, EL SISTEMA guardará la última vez que se jugó.
- RF-28. CUANDO se abra el juego y exista una última vez jugada, EL SISTEMA calculará el tiempo transcurrido en pasos de 15 minutos, hasta un máximo de 60 días por apertura.
- RF-29. SI el reloj del dispositivo retrocede respecto de la última vez jugada, ENTONCES EL SISTEMA no calculará pasos de simulación negativos y tratará el tiempo transcurrido como cero.
- RF-30. DONDE se ejecuten tests, EL SISTEMA permitirá sustituir el reloj de juego por uno falso controlado por el test.

### Guardado local (GDD 15)
- RF-31. EL SISTEMA guardará la partida de forma local en el dispositivo, en una base de datos con versión de esquema (Drift).
- RF-32. MIENTRAS la app esté en primer plano, EL SISTEMA guardará cada 30 segundos y, además, al salir o pasar a segundo plano.
- RF-33. CUANDO cambie la versión del esquema, EL SISTEMA migrará los datos existentes sin perderlos.
- RF-34. SI la base de datos no se puede leer o la migración falla, ENTONCES EL SISTEMA mostrará un error claro, conservará el archivo sin modificarlo y no creará una partida nueva sobre él.
- RF-35. EL SISTEMA no enviará ningún dato del jugador fuera del dispositivo.

### Orientación (QUER-21)
- RF-36. EL SISTEMA se mostrará solo en horizontal en Android e iOS, sin cambiar a vertical al girar el dispositivo.

### Integración continua (QUER-27)
- RF-37. CUANDO se abra o actualice una pull request, EL SISTEMA ejecutará una comprobación automática (análisis, formato, tests, cobertura) con mínimos del 80 % en dominio y del 60 % global. Esta comprobación ya existe desde la spec 002; esta spec la amplía (umbral de cobertura que bloquea y, en RF-38, los builds).
- RF-38. CUANDO se integre un cambio en develop o en main, EL SISTEMA generará builds de Android e iOS; el de iOS se genera sin firmar.

### Pantalla de inicio de prueba
- RF-39. CUANDO arranque la app con partida existente o sin ella, EL SISTEMA mostrará la pantalla de inicio de prueba con un componente de juego animado.
- RF-40. EL SISTEMA mostrará en la pantalla de prueba la hora de juego actual y la última vez jugada guardada, que se conservará entre aperturas.
- RF-41. EL SISTEMA mostrará los textos de la pantalla de prueba en el idioma activo.
- RF-42. DONDE el sabor sea dev, EL SISTEMA mostrará en la pantalla de prueba los controles de tiempo acelerado (×1, ×60, ×1440 y salto de días).
- RF-43. EL SISTEMA no incluirá lógica de negocio ni pantallas reales de funcionalidades en esta spec.

### Tema visual
- RF-44. EL SISTEMA definirá un tema visual base (colores, tipografía y estilo de botones según la sección 19.0 del GDD) y lo aplicará a la pantalla de inicio de prueba.

### Estado de la interfaz
- RF-45. EL SISTEMA gestionará todo estado de interfaz con Bloc, con eventos y estados explícitos; nunca con Cubit ni con setState que contenga lógica. El revisor lo comprobará.

## Requisitos no funcionales
- RNF-1. Cobertura de tests: mínimo 80 % en dominio y 60 % global.
- RNF-2. Código, nombres, comentarios y commits en inglés; textos visibles solo en los archivos de traducción.
- RNF-3. La pantalla de prueba mantendrá 60 fps en un móvil de gama media.
- RNF-4. Los datos del jugador se guardan solo en el dispositivo; sin analítica, anuncios ni servicios de terceros.
- RNF-5. Ninguna dependencia nueva se añade sin aprobación previa (constitución, principio 1).
- RNF-6. Versiones mínimas confirmadas: Android 8 (API 26) e iOS 15.

## Casos límite
- Sin partida guardada y primera apertura: no hay última vez jugada; no se simula nada.
- Reloj retrocedido: tiempo transcurrido cero (RF-29); la última vez jugada no retrocede.
- Ausencia de más de 60 días: se simulan solo 60 días (RF-28).
- Tiempo acelerado activo al cerrar: solo se conserva en dev (RF-48); en prod no existe.
- Base de datos ilegible o migración fallida: error visible, archivo intacto (RF-34).
- Idioma del dispositivo no soportado: inglés (RF-17).
- Dato de diseño inválido: mensaje claro en dev (RF-24).
- Giro del dispositivo a vertical: la pantalla permanece en horizontal (RF-36).
- Cierre abrupto entre dos guardados: se pierden como máximo 30 segundos de progreso.

## Fuera de alcance
- Pantallas reales de carga, menú, crear personaje, elegir cachorro, juego, cuaderno, mapa, ajustes y créditos (solo existen sus rutas).
- Simulación de seres vivos, mapas con Tiled, audio, notificaciones y copia en Google Play Juegos o iCloud.
- Recuperación o restauración de una partida dañada (más allá de avisar y conservar el archivo).
- Contenido real de los datos de diseño (animales, precios, etc.): solo el mecanismo de carga y validación.
- Selector de idioma visible para el jugador (pantalla de Ajustes); en esta spec solo existe el selector del menú de depuración de dev.
- Distribución en tiendas y firma de releases.

## Criterios de finalización
- Todos los RF tienen test automático o, si no es testeable, comprobación manual en el emulador en horizontal (sabor dev).
- `flutter analyze` sin avisos, `dart format` sin cambios y `flutter test` en verde, con la cobertura mínima.
- La app arranca en los sabores dev y prod, se instalan a la vez, y la pantalla de prueba se ve en horizontal.
- La hora de juego y la última vez jugada se conservan tras cerrar y reabrir la app.
- El tiempo acelerado funciona en dev y no existe en prod.
- Los builds de Android e iOS se generan en la rama principal.

## Dudas abiertas
Ninguna. Resueltas por el usuario: ruta inicial = pantalla de prueba (RF-12, RF-39); idioma con tests y selector en dev (RF-46); datos validados por test en CI y pantalla de error en prod (RF-25, RF-49); ausencia simulada en dev (RF-47, RF-48); regla de capas con un test de imports, sin dependencias nuevas (RF-3, RF-4); iOS sin firmar (RF-38).
