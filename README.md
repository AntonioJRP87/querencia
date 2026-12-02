# Querencia

Simulador de vida rural 2D (aspecto 3D, isométrico) para móvil: granja, huerto, animales con ciclo de vida completo y un perro compañero, en tiempo real. Un jugador, sin conexión y solo en horizontal. El diseño completo está en `docs/gdd.md`.

Flutter + Flame · Android e iOS · estado con flutter_bloc (solo Bloc) · DI con get_it · rutas con go_router · datos con Drift · errores con fpdart.

## Estructura de carpetas

```
lib/
  core/            Código común a todo el proyecto
    app/           App raíz y arranque
    config/        Configuración y sabor (dev, prod)
    di/            Contenedor de dependencias y un registro por funcionalidad
    errors/        Failure, UseCase, logger
    l10n/          Textos (ARB es y en) y su código generado
    router/        Rutas con nombre y navegación
    ui/            Tema y componentes visuales comunes
  features/<feature>/
    domain/        Entidades, repositorios abstractos y casos de uso
    data/          Modelos, fuentes de datos e implementación de repositorios
    presentation/  Bloc, páginas y widgets
  game/            Capa de juego (Flame)
assets/data/       Datos de diseño en JSON (precios, tiempos, edades…)
docs/              Diseño (GDD), pantallas de referencia y constitución
specs/             Specs, planes y tareas (Spec-Driven Development)
```

El código común está en `lib/core`, las funcionalidades en `lib/features` y la capa de juego en `lib/game`. Cada funcionalidad vive en `lib/features/<feature>/` con sus tres capas. Una carpeta sin código todavía contiene un `.gitkeep`.

## Reglas de dependencia entre capas

Las comprueba un test que revisa los imports de `lib/` (`flutter test`).

- **domain**: solo Dart puro, los paquetes puros fpdart, equatable, meta y collection, y `core/errors` y `core/time`. No importa Flutter, Drift, Bloc, get_it, go_router ni Flame, ni las capas `data` y `presentation`.
- **data**: implementa los repositorios definidos en `domain`. Es la única capa que usa Drift y `dart:io`.
- **presentation**: Bloc, páginas y widgets. Usa casos de uso de `domain` y no importa `data`.
- **lib/game**: solo llama a casos de uso y entidades de `domain`. No importa `data`, `presentation` ni Drift.
- **core/**: no importa `features/`, salvo `core/di`, `core/router` y `core/app`, que son la raíz de composición.

Otras reglas: los casos de uso devuelven `Either<Failure, T>` y no lanzan excepciones hacia presentation; el estado se gestiona solo con Bloc (nunca Cubit); el tiempo se inyecta (nada de `DateTime.now()` fuera de `core/time`); los textos visibles van solo en los ARB.

## Comandos

```
flutter pub get                       # instalar dependencias
flutter gen-l10n                      # regenerar traducciones (ARB es, en)
flutter analyze                       # análisis, sin avisos
dart format .                         # formato
flutter test                          # tests
flutter test --coverage               # cobertura (genera coverage/lcov.info)
```

## Ejecutar

```
flutter run --flavor dev -t lib/main_dev.dart      # sabor dev
flutter run --flavor prod -t lib/main_prod.dart    # sabor prod
```

Los sabores dev y prod tienen identificadores y nombres distintos (`com.antoniojrp.querencia.dev` y `com.antoniojrp.querencia`), así que se instalan a la vez. Android e iOS exigen `--flavor` (en iOS son los esquemas `dev` y `prod`, con configuraciones `Debug-dev`, `Release-prod`, etc.). Un build sin sabor usa los valores de prod.
