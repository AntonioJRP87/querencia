# Spec 001c — Datos de diseño, herramientas de equipo y CI
Estado: aprobada

Parte de la spec 001-base (dividida en 001a, 001b, 001c, 001d y 001e). Los números de RF, HU y RNF son los de la spec maestra (specs/001-base/spec.md).
Jira: épica QUER-1; QUER-27 (QUER-134, 135, 136), QUER-28 (menú de depuración y tiempo acelerado), QUER-29 (QUER-139, 140, 141). GDD: sección 15.
Dependencias: Requiere 001a, 001d (sabores y orientación, necesarios para los builds de CI y el menú solo en dev), 001b (reloj y base de datos) y 001e (arranque y pantalla de prueba).

## Contexto y objetivo
Quinta de cinco partes de la spec 001-base (se hace después de 001a, 001d, 001b y 001e). Cierra la base con las herramientas del equipo y la red de seguridad: carga y validación de los datos de diseño desde JSON (con un test que bloquea la integración), el menú de depuración y el tiempo acelerado solo en dev, y el CI ampliado con umbral de cobertura que bloquea y builds de Android e iOS.

Resultado visible: en dev, la pantalla de prueba incluye los controles de tiempo (×1, ×60, ×1440, salto de días) y un menú con ausencia simulada y selector de idioma; en prod no hay nada de eso. El CI bloquea un JSON inválido y una cobertura baja, y construye ambas plataformas al integrar en develop y main.

## Usuarios
- Equipo de desarrollo: construye sobre la base y necesita reglas claras, tests y herramientas de depuración.
- Equipo de diseño: ajusta valores de juego (precios, tiempos, edades) sin tocar código.
- Jugador (indirecto): no ve funcionalidades todavía, pero la base le garantiza que su partida no se pierde y que el juego respeta su idioma y su orientación.

## Historias de usuario
- HU-7. Como desarrollador, quiero sabores dev y prod instalables a la vez, con herramientas de depuración solo en dev, para probar sin riesgo para la versión real. (QUER-28) (en esta parte: el menú de depuración; los sabores están en 001a)
- HU-8. Como diseñador, quiero que animales, cultivos, recetas, precios, vecinos, horarios y misiones vivan en archivos de datos validados, para cambiar valores sin tocar código. (QUER-29)
- HU-9. Como desarrollador y como jugador, quiero un reloj de juego único, inyectable y a prueba de retrocesos, para que la simulación sea predecible y testeable. (GDD 15) (en esta parte: el tiempo acelerado; el reloj está en 001b)
- HU-12. Como desarrollador, quiero que cada cambio pase por una comprobación automática y que existan builds de Android e iOS de la rama principal, para detectar roturas pronto. (QUER-27)

## Definiciones
- **Reloj de juego:** servicio único que da la hora local del dispositivo y la última vez que se jugó. Ninguna otra pieza lee la hora del sistema.
- **Paso de simulación:** unidad de 15 minutos con la que se recupera el tiempo transcurrido al abrir el juego.
- **Tiempo acelerado:** herramienta solo para el equipo que hace avanzar el reloj de juego más rápido que el real o salta días.
- **Datos de diseño:** valores de juego editables en archivos de datos, sin tocar código.
- **Partida guardada:** conjunto de datos del jugador almacenado en el dispositivo.
- **Pantalla de inicio de prueba:** pantalla provisional sin lógica de negocio, que se retirará cuando exista la primera pantalla real.

## Requisitos funcionales

### Idiomas (QUER-25)
- RF-46. DONDE el sabor sea dev, EL SISTEMA ofrecerá en el menú de depuración un selector de idioma (español, inglés) que aplica RF-16; el cambio de idioma se verifica con tests y con este selector.

### Sabores y herramientas de equipo (QUER-28)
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

### Integración continua (QUER-27)
- RF-37. CUANDO se abra o actualice una pull request, EL SISTEMA ejecutará una comprobación automática (análisis, formato, tests, cobertura) con mínimos del 80 % en dominio y del 60 % global. Esta comprobación ya existe desde la spec 002; esta spec la amplía (umbral de cobertura que bloquea y, en RF-38, los builds).
- RF-38. CUANDO se integre un cambio en develop o en main, EL SISTEMA generará builds de Android e iOS; el de iOS se genera sin firmar.

### Pantalla de inicio de prueba
- RF-42. DONDE el sabor sea dev, EL SISTEMA mostrará en la pantalla de prueba los controles de tiempo acelerado (×1, ×60, ×1440 y salto de días).

## Requisitos no funcionales
- RNF-1. Cobertura de tests: mínimo 80 % en dominio y 60 % global.

## Casos límite
- Dato de diseño inválido: en dev, mensaje con archivo, campo y motivo (RF-24); en prod, registro del error y pantalla genérica (RF-25); en CI, test en rojo (RF-49).
- Tiempo acelerado activo al cerrar: se conserva solo en dev (RF-48).
- «Simular ausencia de N días»: no la borra el autoguardado antes de reabrir (RF-47).
- Salto de días solo hacia delante.
- Cobertura de dominio sin líneas: «sin datos» y no bloquea; con líneas por debajo del 80 %, bloquea (RF-37).

## Fuera de alcance
- Contenido real de los datos de diseño (animales, precios, etc.): solo el mecanismo de carga y validación, con un registro de ejemplo por colección.
- Tipado de las colecciones en entidades de cada funcionalidad.
- Firma de releases y distribución en tiendas.
- Pantalla de Ajustes para el jugador.

## Criterios de finalización
- Todos los RF de esta parte tienen test automático o comprobación manual en el emulador (sabor dev).
- `flutter analyze` sin avisos, `flutter test` en verde y cobertura por encima de 80 % en domain y de 60 % global, ya bloqueando en el CI.
- Un JSON roto hace fallar el CI; en dev se muestra el detalle en el emulador.
- Los controles de tiempo y el menú de depuración funcionan en dev y no existen en prod (test del grafo de imports de `main_prod`).
- Los builds de Android (dev y prod) e iOS (dev y prod, sin firmar) se generan en un push a develop o main.

## Dudas abiertas
Ninguna. Las dudas de la spec 001-base están resueltas y sus decisiones se mantienen (ver specs/001-base/spec.md).
