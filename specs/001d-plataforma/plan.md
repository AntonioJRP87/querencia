# Plan 001d — Plataforma: orientación, versiones mínimas y sabores
Estado: aprobado. Spec: specs/001d-plataforma/spec.md. Rama: feat/001d-plataforma. Sin código en esta fase.

Derivado del plan maestro specs/001-base/plan.md (aprobado el 2026-12-02), que sigue siendo la referencia de las decisiones comunes. Los apartados copiados conservan su numeración original; los recortes indican lo que se difiere a otra parte.

## Alcance
Bloqueo de orientación horizontal (en el arranque y en la configuración nativa de Android e iOS), versiones mínimas (Android 8 / API 26, iOS 15) y sabores dev y prod nativos con identificadores y nombres distintos. Cubre RF-18, RF-36 y RNF-6.

## Dependencias nuevas que se instalan en esta parte (aprobadas en el plan maestro, §0)
- Ninguna.

## Estado de partida
Parte de 001a: puntos de entrada `main_dev.dart` y `main_prod.dart` con `AppConfig`, `bootstrap` sin bloqueo de orientación, app con pantalla provisional. Android con `applicationId com.antoniojrp.querencia`, `minSdk = flutter.minSdkVersion` y sin sabores; iOS con target 13.0, retrato permitido y sin Podfile (no hay plugins nativos; su `platform :ios, '15.0'` se fija en 001b al añadir `sqlite3_flutter_libs`).

# Plan técnico

### 3.9 Orientación (RF-36)
- Android: `android:screenOrientation="sensorLandscape"` en la actividad principal.
- iOS: quitar las orientaciones de retrato de `UISupportedInterfaceOrientations` y de `~ipad` en `Info.plist`.
- Refuerzo en `bootstrap`: `SystemChrome.setPreferredOrientations([landscapeLeft, landscapeRight])`.
- Versiones mínimas (RNF-6): `minSdk = 26`; iOS `IPHONEOS_DEPLOYMENT_TARGET = 15.0`.

### 6.4 Plataforma
- **Android** (`android/app/build.gradle.kts`): `flavorDimensions`, sabores `dev` (`applicationIdSuffix ".dev"`, nombre «Querencia Dev») y `prod` (id actual `com.antoniojrp.querencia`, nombre «Querencia»); `minSdk = 26`.
- **iOS**: configuraciones y esquemas `dev` y `prod` con identificadores `com.antoniojrp.querencia.dev` y `com.antoniojrp.querencia`, nombre visible distinto; `.xcconfig`, configuraciones de compilación y esquemas compartidos creados por Claude editando `project.pbxproj` y `xcshareddata/xcschemes` (con copia previa del proyecto y comprobación con `xcodebuild -list` y un build de cada sabor). Podfile con `platform :ios, '15.0'`.
- Ejecución: `flutter run --flavor dev -t lib/main_dev.dart` (y `prod`). Hay que actualizar la línea «Ejecutar: pendiente» de CLAUDE.md.

> **Recorte en esta parte:** sin Podfile en esta parte (no existe todavía); se fija en 001b. La línea de CLAUDE.md «Ejecutar: pendiente» se actualiza al terminar (`flutter run --flavor dev -t lib/main_dev.dart`).


## Mapa RF → parte del plan
| RF | Dónde |
|---|---|
| RF-18 | §6.4 (sabores Android e iOS) |
| RF-36 | §3.9 (bloqueo en el arranque, Android e iOS) |
| RNF-6 | §3.9 y §6.4 (minSdk 26, iOS 15) |

## Decisiones técnicas aplicables (con alternativa descartada)


## Estrategia de tests (mocktail, bloc_test; éxito, error y vacío)
| Qué | Tests | RF |
|---|---|---|
| `bootstrap` (orientación) | Con el canal de plataforma simulado, llama a `setPreferredOrientations` con solo horizontal izquierda y derecha, antes de `runApp` | RF-36 |
| Comprobaciones de configuración | Test que lee `Info.plist` y `AndroidManifest.xml` y falla si aparecen orientaciones de retrato | RF-36 |
| Builds | `flutter build apk --debug --flavor dev|prod` y `flutter build ios --debug --no-codesign --flavor dev|prod` | RF-18, RNF-6 |
| Manual en emulador, horizontal | Dev y prod a la vez con nombre e id distintos; girar a vertical sin cambio (iPhone, iPad y Android); `xcodebuild -list` con los esquemas `dev` y `prod` | RF-18, 36 |

## Previsión de tareas
4 tareas de 20-30 min (detalle en `tasks.md`): bloqueo en el arranque; Android; iOS orientación y versión; iOS configuraciones y esquemas con verificación manual.
