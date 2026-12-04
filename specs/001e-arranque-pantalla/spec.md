# Spec 001e — Arranque, idioma y pantalla de prueba
Estado: aprobada

Parte de la spec 001-base (dividida en 001a, 001b, 001c, 001d y 001e). Los números de RF, HU y RNF son los de la spec maestra (specs/001-base/spec.md).
Jira: épica QUER-1; QUER-24 (redirección: QUER-125, 126), QUER-25 (QUER-128, 129) y GDD sección 15 (guardado continuo). GDD: sección 15.
Dependencias: Requiere 001a (estructura, DI, errores, ARB, tema, rutas), 001d (orientación y sabores) y 001b (reloj, base de datos, sesión y ajustes).

## Contexto y objetivo
Tercera de cinco partes de la spec 001-base. Conecta el reloj y la base de datos de 001b con la interfaz: el idioma elegido y su cambio en caliente con los formatos de fecha, hora y moneda, el arranque con pantalla de error si la base no se puede abrir, el autoguardado cada 30 s y al pasar a segundo plano, la redirección según exista partida y la pantalla de inicio de prueba con un componente Flame que lo demuestra de extremo a extremo.

Resultado visible: la pantalla de prueba muestra la hora de juego, la última vez jugada (que se conserva al cerrar y reabrir) y los pasos recuperados, con un componente animado.

## Usuarios
- Equipo de desarrollo: construye sobre la base y necesita reglas claras, tests y herramientas de depuración.
- Equipo de diseño: ajusta valores de juego (precios, tiempos, edades) sin tocar código.
- Jugador (indirecto): no ve funcionalidades todavía, pero la base le garantiza que su partida no se pierde y que el juego respeta su idioma y su orientación.

## Historias de usuario
- HU-5. Como desarrollador, quiero rutas declaradas con nombre, incluida la redirección según exista o no una partida guardada, para navegar sin cadenas sueltas. (QUER-24) (en esta parte: la redirección; las rutas están en 001a)
- HU-6. Como jugador, quiero el juego en español o en inglés, para entender todos los textos. (QUER-25) (en esta parte: formatos, guardado de la elección y cambio en caliente; el selector de dev llega en 001c)
- HU-10. Como jugador, quiero que mi progreso se guarde en el dispositivo de forma continua y segura, para no perderlo nunca. (GDD 15) (en esta parte: el autoguardado continuo y el error visible; la base de datos está en 001b)
- HU-13. Como desarrollador, quiero una pantalla de inicio de prueba con un componente de juego, para comprobar en el emulador que la base funciona de extremo a extremo.

## Definiciones
- **Reloj de juego:** servicio único que da la hora local del dispositivo y la última vez que se jugó. Ninguna otra pieza lee la hora del sistema.
- **Paso de simulación:** unidad de 15 minutos con la que se recupera el tiempo transcurrido al abrir el juego.
- **Tiempo acelerado:** herramienta solo para el equipo que hace avanzar el reloj de juego más rápido que el real o salta días.
- **Datos de diseño:** valores de juego editables en archivos de datos, sin tocar código.
- **Partida guardada:** conjunto de datos del jugador almacenado en el dispositivo.
- **Pantalla de inicio de prueba:** pantalla provisional sin lógica de negocio, que se retirará cuando exista la primera pantalla real.

## Requisitos funcionales

### Navegación (QUER-24)
- RF-12. SI no existe partida guardada, ENTONCES EL SISTEMA redirigirá a la ruta de crear personaje; SI existe, ENTONCES permitirá entrar al juego. Esta redirección se verifica solo con tests: la ruta inicial de la app en esta spec es la pantalla de inicio de prueba (RF-39).

### Idiomas (QUER-25)
- RF-15. EL SISTEMA soportará plurales y marcadores de posición ({nombre}, {n}) en las traducciones, y formateará fechas, horas, números y monedas según el idioma activo.
- RF-16. CUANDO se cambie el idioma, EL SISTEMA actualizará los textos visibles sin reiniciar la app y recordará la elección en el siguiente arranque.

### Reloj de juego (GDD 15)
- RF-27. CUANDO el juego se cierre o pase a segundo plano, EL SISTEMA guardará la última vez que se jugó.

### Guardado local (GDD 15)
- RF-32. MIENTRAS la app esté en primer plano, EL SISTEMA guardará cada 30 segundos y, además, al salir o pasar a segundo plano.
- RF-34. SI la base de datos no se puede leer o la migración falla, ENTONCES EL SISTEMA mostrará un error claro, conservará el archivo sin modificarlo y no creará una partida nueva sobre él.

### Pantalla de inicio de prueba
- RF-39. CUANDO arranque la app con partida existente o sin ella, EL SISTEMA mostrará la pantalla de inicio de prueba con un componente de juego animado.
- RF-40. EL SISTEMA mostrará en la pantalla de prueba la hora de juego actual y la última vez jugada guardada, que se conservará entre aperturas.
- RF-41. EL SISTEMA mostrará los textos de la pantalla de prueba en el idioma activo.
- RF-43. EL SISTEMA no incluirá lógica de negocio ni pantallas reales de funcionalidades en esta spec.

## Requisitos no funcionales
- RNF-3. La pantalla de prueba mantendrá 60 fps en un móvil de gama media.

## Casos límite
- Base de datos ilegible o migración fallida: error visible y archivo intacto, sin partida nueva encima (RF-34).
- Cierre abrupto entre dos guardados: se pierden como máximo 30 segundos de progreso.
- Idioma del dispositivo no soportado y sin elección guardada: inglés (RF-17, de 001a).
- Primera apertura sin partida guardada: la pantalla de prueba muestra que nunca se había jugado.
- Reloj retrocedido o ausencia de más de 60 días: la pantalla lo indica con los textos traducidos.

## Fuera de alcance
- Herramientas de depuración y tiempo acelerado (incluidos los controles en la pantalla de prueba y la ausencia simulada), datos de diseño, umbral de cobertura que bloquea y builds de CI: 001c.
- Recuperación o restauración de una partida dañada, copia en Google Play Juegos o iCloud, simulación de seres vivos.
- Selector de idioma para el jugador (Ajustes); creación de partida (nada escribe todavía `game_created_at`: los tests lo insertan).

## Criterios de finalización
- Cada RF tiene test automático o comprobación manual en el emulador en horizontal.
- `flutter analyze` sin avisos y `flutter test` en verde.
- La hora de juego y la última vez jugada se conservan tras cerrar y reabrir la app en el emulador.
- El cambio de idioma se aplica sin reiniciar y se recuerda; con idioma del dispositivo no soportado se usa inglés.
- Un archivo de base de datos corrupto produce el error de RF-34 y queda con los mismos bytes.
- El componente de juego se mueve a ~60 fps en `--profile`.

## Dudas abiertas
Ninguna. Las dudas de la spec 001-base están resueltas y sus decisiones se mantienen (ver specs/001-base/spec.md).
