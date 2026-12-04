# Spec 001d — Plataforma: orientación, versiones mínimas y sabores
Estado: aprobada

Parte de la spec 001-base (dividida en 001a, 001b, 001c y 001d). Los números de RF, HU y RNF son los de la spec maestra (specs/001-base/spec.md).
Jira: épica QUER-1; QUER-21 (QUER-116, orientación) y QUER-28 (QUER-137, sabores en Android e iOS). GDD: sección 15.
Dependencias: Requiere 001a (puntos de entrada `main_dev.dart` y `main_prod.dart`).

## Contexto y objetivo
Cuarta parte de la spec 001-base, que se hace justo después de 001a. Deja la plataforma preparada: la app solo se muestra en horizontal en Android e iOS, con las versiones mínimas confirmadas (Android 8, API 26; iOS 15) y con dos sabores, dev y prod, que se instalan a la vez en el mismo dispositivo. Toca configuración nativa (Gradle, manifiestos, proyecto de Xcode) y por eso va aparte del código Dart.

Resultado visible: dos apps instaladas a la vez, «Querencia Dev» y «Querencia», que no giran a vertical.

## Usuarios
- Equipo de desarrollo: construye sobre la base y necesita reglas claras, tests y herramientas de depuración.
- Equipo de diseño: ajusta valores de juego (precios, tiempos, edades) sin tocar código.
- Jugador (indirecto): no ve funcionalidades todavía, pero la base le garantiza que su partida no se pierde y que el juego respeta su idioma y su orientación.

## Historias de usuario
- HU-7. Como desarrollador, quiero sabores dev y prod instalables a la vez, con herramientas de depuración solo en dev, para probar sin riesgo para la versión real. (QUER-28) (en esta parte: los sabores y sus identificadores; el menú de depuración llega en 001c)
- HU-11. Como jugador, quiero que el juego solo se muestre en horizontal, para tener el campo de visión previsto. (QUER-21)

## Definiciones
- **Reloj de juego:** servicio único que da la hora local del dispositivo y la última vez que se jugó. Ninguna otra pieza lee la hora del sistema.
- **Paso de simulación:** unidad de 15 minutos con la que se recupera el tiempo transcurrido al abrir el juego.
- **Tiempo acelerado:** herramienta solo para el equipo que hace avanzar el reloj de juego más rápido que el real o salta días.
- **Datos de diseño:** valores de juego editables en archivos de datos, sin tocar código.
- **Partida guardada:** conjunto de datos del jugador almacenado en el dispositivo.
- **Pantalla de inicio de prueba:** pantalla provisional sin lógica de negocio, que se retirará cuando exista la primera pantalla real.

## Requisitos funcionales

### Sabores y herramientas de equipo (QUER-28)
- RF-18. EL SISTEMA tendrá dos sabores, dev y prod, con identificadores de aplicación distintos para poder instalarlos a la vez en un mismo dispositivo.

### Orientación (QUER-21)
- RF-36. EL SISTEMA se mostrará solo en horizontal en Android e iOS, sin cambiar a vertical al girar el dispositivo.

## Requisitos no funcionales
- RNF-6. Versiones mínimas confirmadas: Android 8 (API 26) e iOS 15.

## Casos límite
- Giro del dispositivo a vertical en Android o iOS (iPhone o iPad): la pantalla permanece en horizontal (RF-36).
- Instalar dev y prod en el mismo dispositivo: no se pisan (identificadores distintos, RF-18).
- Dispositivo por debajo de Android 8 o iOS 15: no puede instalar la app (RNF-6).

## Fuera de alcance
- El menú de depuración y las herramientas de dev (001c).
- Firma de releases, distribución en tiendas e iconos distintos por sabor.
- Reloj, guardado y pantalla de prueba (001b).

## Criterios de finalización
- `flutter build apk --flavor dev|prod` y `flutter build ios --no-codesign --flavor dev|prod` terminan bien.
- Los manifiestos y `Info.plist` solo permiten orientación horizontal y fijan las versiones mínimas (Android 8, iOS 15).
- En el emulador, dev y prod se instalan a la vez, con nombres e identificadores distintos, y no giran a vertical.

## Dudas abiertas
Ninguna. Las dudas de la spec 001-base están resueltas y sus decisiones se mantienen (ver specs/001-base/spec.md).
