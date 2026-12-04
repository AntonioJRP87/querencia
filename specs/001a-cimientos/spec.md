# Spec 001a — Cimientos del proyecto
Estado: aprobada

Parte de la spec 001-base (dividida en 001a, 001b, 001c y 001d). Los números de RF, HU y RNF son los de la spec maestra (specs/001-base/spec.md).
Jira: épica QUER-1; QUER-21, 22, 23, 24 (rutas), 25 (ARB y paridad), 26 y subtareas QUER-117, 118, 119 a 124, 126, 127, 130, 131 a 133 y 138 (puntos de entrada). GDD: sección 15.
Dependencias: Ninguna.

## Contexto y objetivo
Primera de cuatro partes en que se divide la spec 001-base (spec maestra: specs/001-base/spec.md, que conserva la numeración de los RF). Deja los cimientos sobre los que se construye todo lo demás: estructura de capas con su comprobación, análisis estático, contenedor de dependencias, errores y logger, rutas con nombre (con pantallas provisionales), textos en español e inglés, tema visual y puntos de entrada dev y prod (sin configuración nativa de sabores). La orientación horizontal, las versiones mínimas y los sabores instalables de Android e iOS van en 001d.

Resultado visible: la app arranca desde los dos puntos de entrada y muestra una pantalla provisional con el tema aplicado y un texto traducido. Sin reloj, sin guardado y sin componente de juego (llegan en 001b).

## Usuarios
- Equipo de desarrollo: construye sobre la base y necesita reglas claras, tests y herramientas de depuración.
- Equipo de diseño: ajusta valores de juego (precios, tiempos, edades) sin tocar código.
- Jugador (indirecto): no ve funcionalidades todavía, pero la base le garantiza que su partida no se pierde y que el juego respeta su idioma y su orientación.

## Historias de usuario
- HU-1. Como desarrollador, quiero una estructura de carpetas por capas con reglas de dependencia documentadas y comprobadas, para que el código crezca ordenado. (QUER-21, 22)
- HU-2. Como desarrollador, quiero análisis estático y formato exigidos sin avisos, para mantener la calidad desde el primer día. (QUER-22)
- HU-3. Como desarrollador, quiero un único punto donde se registran y se reinician las dependencias, para poder testear con piezas falsas. (QUER-23)
- HU-4. Como desarrollador, quiero que los fallos esperados se devuelvan como resultados y no como excepciones, y que se registren en un solo lugar, para tratarlos de forma uniforme. (QUER-26)
- HU-5. Como desarrollador, quiero rutas declaradas con nombre, incluida la redirección según exista o no una partida guardada, para navegar sin cadenas sueltas. (QUER-24) (en esta parte: solo las rutas; la redirección llega en 001b)
- HU-6. Como jugador, quiero el juego en español o en inglés, para entender todos los textos. (QUER-25) (en esta parte: textos en ambos idiomas y resolución del idioma; guardado y cambio en caliente llegan en 001b)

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

### Idiomas (QUER-25)
- RF-13. EL SISTEMA mostrará todos los textos visibles desde los archivos de traducción en español e inglés, con las mismas claves en ambos.
- RF-14. SI una clave existe en un idioma y no en el otro, ENTONCES EL SISTEMA hará fallar un test.
- RF-17. DONDE el dispositivo tenga un idioma distinto de español o inglés y no haya elección guardada, EL SISTEMA usará inglés.

### Tema visual
- RF-44. EL SISTEMA definirá un tema visual base (colores, tipografía y estilo de botones según la sección 19.0 del GDD) y lo aplicará a la pantalla de inicio de prueba.

### Estado de la interfaz
- RF-45. EL SISTEMA gestionará todo estado de interfaz con Bloc, con eventos y estados explícitos; nunca con Cubit ni con setState que contenga lógica. El revisor lo comprobará.

## Requisitos no funcionales
- RNF-2. Código, nombres, comentarios y commits en inglés; textos visibles solo en los archivos de traducción.
- RNF-5. Ninguna dependencia nueva se añade sin aprobación previa (constitución, principio 1).

## Casos límite
- Idioma del dispositivo no soportado: inglés (RF-17).
- Una clave de traducción en un solo idioma: falla un test (RF-14).
- Un archivo de dominio que importa datos, presentación o Flutter: falla el test de capas (RF-3).

## Fuera de alcance
- Orientación solo horizontal, versiones mínimas de Android e iOS, identificadores y nombres distintos por sabor e instalación a la vez de dev y prod: 001d.
- Reloj de juego, guardado local, autoguardado, redirección por partida guardada, guardado del idioma elegido y cambio de idioma en caliente, formatos de fecha y número, pantalla de error y pantalla de inicio de prueba con componente Flame: 001b.
- Menú y herramientas de depuración, tiempo acelerado, datos de diseño en JSON, umbral de cobertura que bloquea y builds de CI: 001c.
- Pantallas reales de cualquier funcionalidad.

## Criterios de finalización
- `flutter analyze` sin avisos con very_good_analysis, `dart format` sin cambios y `flutter test` en verde (CI existente de la spec 002).
- Los tests de capas, de paridad de ARB, de rutas, del contenedor de dependencias y de uso de Bloc pasan, y cada uno falla con un caso que viola su regla.
- La app arranca en el emulador desde `lib/main_dev.dart` y `lib/main_prod.dart` y la pantalla provisional muestra el tema y un texto traducido en es y en (con el idioma del emulador en francés, en inglés).
- El README documenta la estructura y las reglas de dependencia.

## Dudas abiertas
Ninguna. Las dudas de la spec 001-base están resueltas y sus decisiones se mantienen (ver specs/001-base/spec.md).
