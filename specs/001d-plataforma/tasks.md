# Tareas 001d — Plataforma: orientación, versiones mínimas y sabores
Estado: implementada (PR #7 mergeada). Spec: specs/001d-plataforma/spec.md · Plan: specs/001d-plataforma/plan.md · Rama: feat/001d-plataforma (desde develop, con 001a ya integrada).

Orden de dependencia: T1 → T2 → T3 → T4. Mismo método que en 001a: tests primero cuando hay código o configuración comprobable, `flutter test` en verde, `flutter analyze` sin avisos, commit y parar.

- [x] **T1. Bloqueo de orientación en el arranque.** Hacer que `bootstrap` llame a `SystemChrome.setPreferredOrientations` con solo horizontal izquierda y derecha antes de `runApp`, y añadir un test que lea `AndroidManifest.xml` e `Info.plist` y falle si aparece alguna orientación de retrato (en rojo hasta T2 y T3). RF-36
  - Hecho cuando: el test de `bootstrap` con el canal de plataforma simulado pasa y el test de configuración nativa falla por las orientaciones de retrato actuales (queda en rojo hasta T2 y T3; esa es la única causa).

- [x] **T2. Android: orientación, versión mínima y sabores.** En la actividad principal `sensorLandscape`, `minSdk = 26`, y los sabores `dev` (id `com.antoniojrp.querencia.dev`, nombre «Querencia Dev») y `prod` (id actual, nombre «Querencia»). RF-18, RF-36
  - Hecho cuando: `flutter build apk --debug --flavor dev -t lib/main_dev.dart` y `flutter build apk --debug --flavor prod -t lib/main_prod.dart` terminan bien, el manifiesto combinado muestra los dos ids y la orientación horizontal, y la parte de Android del test de configuración pasa.

- [x] **T3. iOS: orientación, versión mínima y `.xcconfig`.** Quitar el retrato de `UISupportedInterfaceOrientations` y de `~ipad`, fijar `IPHONEOS_DEPLOYMENT_TARGET = 15.0` y crear los `.xcconfig` de `dev` y `prod` con identificador y nombre. No se crea Podfile (se fija en 001b). RF-36
  - Hecho cuando: el test de configuración nativa pasa entero, el target es 15.0 en todas las configuraciones y `flutter build ios --debug --no-codesign` termina bien.

- [x] **T4. [DEV] iOS: configuraciones y esquemas de sabor, y verificación manual.** Copia previa de `ios/Runner.xcodeproj`, crear las configuraciones `Debug/Release/Profile` × `dev/prod` y los esquemas compartidos `dev` y `prod` (te pediré permiso para lo que haga falta en Xcode); tú pruebas en el emulador y en un iPad si lo tienes; después actualizo la línea «Ejecutar» de CLAUDE.md y MEMORY.md. RF-18, RF-36
  - Verificado en el simulador de iOS (iPhone 17 Pro, iOS 26.5): dev (`com.antoniojrp.querencia.dev`) y prod (`com.antoniojrp.querencia`) instaladas a la vez, ambas arrancan en horizontal con el tema y el texto traducido. El build con `flutter build ios --simulator` falla en este equipo (Xcode 27.2 + Flutter 3.44.4); se compila con `xcodebuild -destination` a un simulador concreto.
  - Hecho cuando: `xcodebuild -list` muestra los esquemas `dev` y `prod`, `flutter build ios --debug --no-codesign --flavor dev -t lib/main_dev.dart` y el de `prod` terminan bien, y en el emulador dev y prod se instalan a la vez con nombre e id distintos y no giran a vertical (Android y iOS).

## Tamaño
4 tareas.
