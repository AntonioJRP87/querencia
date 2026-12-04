# Spec 001b — Reloj de juego y guardado local
Estado: aprobada

Parte de la spec 001-base (dividida en 001a, 001b, 001c, 001d y 001e). Los números de RF, HU y RNF son los de la spec maestra (specs/001-base/spec.md).
Jira: épica QUER-1; GDD sección 15 (reloj y guardado local); sin subtareas de Jira propias. GDD: sección 15.
Dependencias: Requiere 001a (estructura, DI, errores, ARB, tema, rutas) y 001d (sabores y orientación).

## Contexto y objetivo
Segunda de cinco partes de la spec 001-base. Construye el mecanismo de tiempo y de guardado sin tocar lo que ve el jugador: el reloj de juego único e inyectable, el cálculo del tiempo transcurrido al abrir, la base de datos local con Drift (esquema v1) y su apertura a prueba de fallos, y las funcionalidades de sesión y de ajustes (dominio y datos). El cableado con la interfaz (arranque, autoguardado, idioma, redirección y pantalla de prueba) es 001e.

Resultado visible: ninguno. Todo se comprueba con tests (reloj falso, bases en memoria y archivos temporales).

## Usuarios
- Equipo de desarrollo: construye sobre la base y necesita reglas claras, tests y herramientas de depuración.
- Equipo de diseño: ajusta valores de juego (precios, tiempos, edades) sin tocar código.
- Jugador (indirecto): no ve funcionalidades todavía, pero la base le garantiza que su partida no se pierde y que el juego respeta su idioma y su orientación.

## Historias de usuario
- HU-9. Como desarrollador y como jugador, quiero un reloj de juego único, inyectable y a prueba de retrocesos, para que la simulación sea predecible y testeable. (GDD 15) (en esta parte: el reloj y la recuperación al abrir; el reloj acelerado llega en 001c)
- HU-10. Como jugador, quiero que mi progreso se guarde en el dispositivo de forma continua y segura, para no perderlo nunca. (GDD 15) (en esta parte: la base de datos y su apertura segura; el autoguardado continuo llega en 001e)

## Definiciones
- **Reloj de juego:** servicio único que da la hora local del dispositivo y la última vez que se jugó. Ninguna otra pieza lee la hora del sistema.
- **Paso de simulación:** unidad de 15 minutos con la que se recupera el tiempo transcurrido al abrir el juego.
- **Tiempo acelerado:** herramienta solo para el equipo que hace avanzar el reloj de juego más rápido que el real o salta días.
- **Datos de diseño:** valores de juego editables en archivos de datos, sin tocar código.
- **Partida guardada:** conjunto de datos del jugador almacenado en el dispositivo.
- **Pantalla de inicio de prueba:** pantalla provisional sin lógica de negocio, que se retirará cuando exista la primera pantalla real.

## Requisitos funcionales

### Reloj de juego (GDD 15)
- RF-26. EL SISTEMA obtendrá la hora de juego únicamente a través del reloj de juego único, que usa la hora local del dispositivo.
- RF-28. CUANDO se abra el juego y exista una última vez jugada, EL SISTEMA calculará el tiempo transcurrido en pasos de 15 minutos, hasta un máximo de 60 días por apertura.
- RF-29. SI el reloj del dispositivo retrocede respecto de la última vez jugada, ENTONCES EL SISTEMA no calculará pasos de simulación negativos y tratará el tiempo transcurrido como cero.
- RF-30. DONDE se ejecuten tests, EL SISTEMA permitirá sustituir el reloj de juego por uno falso controlado por el test.

### Guardado local (GDD 15)
- RF-31. EL SISTEMA guardará la partida de forma local en el dispositivo, en una base de datos con versión de esquema (Drift).
- RF-33. CUANDO cambie la versión del esquema, EL SISTEMA migrará los datos existentes sin perderlos.
- RF-35. EL SISTEMA no enviará ningún dato del jugador fuera del dispositivo.

## Requisitos no funcionales
- RNF-4. Los datos del jugador se guardan solo en el dispositivo; sin analítica, anuncios ni servicios de terceros.

## Casos límite
- Primera apertura sin partida guardada: no hay última vez jugada y no se simula nada.
- Reloj retrocedido: tiempo transcurrido cero y la última vez jugada no retrocede (RF-29).
- Ausencia de más de 60 días: se simulan solo 60 días (RF-28).
- Base de datos ilegible o migración fallida: la apertura devuelve un fallo y el archivo queda sin modificar (el error visible es de 001e).

## Fuera de alcance
- Arranque con pantalla de error, autoguardado y ciclo de vida, idioma persistido y cambio en caliente, formateadores, redirección por partida, componente Flame y pantalla de prueba: 001e.
- Herramientas de depuración y tiempo acelerado, datos de diseño, umbral de cobertura que bloquea y builds de CI: 001c.
- Recuperación o restauración de una partida dañada, copia en Google Play Juegos o iCloud, simulación de seres vivos, creación de partida (nada escribe todavía `game_created_at`: los tests lo insertan).

## Criterios de finalización
- Cada RF tiene test automático.
- `flutter analyze` sin avisos y `flutter test` en verde (comprobado antes que nada que `sqlite3` funciona en `flutter test` en el equipo y en el CI).
- Un archivo de base de datos corrupto da el fallo de apertura y queda con los mismos bytes; una base v1 con datos se reabre intacta.
- Los builds de iOS de los dos sabores siguen terminando bien con los plugins nativos (Podfile con las configuraciones de sabor).

## Dudas abiertas
Ninguna. Las dudas de la spec 001-base están resueltas y sus decisiones se mantienen (ver specs/001-base/spec.md).
