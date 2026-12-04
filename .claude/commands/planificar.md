---
description: Planifica una nueva funcionalidad antes de tocar código
agent: plan
---
Quiero añadir esta funcionalidad: $ARGUMENTS
Antes de escribir código, comprueba el estado actual del proyecto (`MEMORY.md`) y prepárame un plan con:
1. Cómo la vas a implementar, respetando las reglas de CLAUDE.md: qué va en `domain/`, `data/`
   y `presentation/`, y qué feature existente tomas como referencia (si no hay ninguna todavía, dilo).
2. Qué archivos vas a crear o modificar y qué cambia en cada uno. Avisa si son más de 3 o si
   tocan `core/` (incluida la DI) o el esquema de Drift.
3. Lo que falte fuera del código Dart: reglas de juego en `assets/data/*.json`, claves nuevas en las
   ARB (es y en), rutas en `lib/core/router` y registro en `lib/core/di`.
4. Los tests que añadirías: caso de uso, repositorio y Bloc (éxito, error y vacío), con el tiempo inyectado.
5. Los casos límite y las dudas que debo decidir yo antes de empezar.
6. Qué actualizarías en CLAUDE.md y en MEMORY.md.
7. Los comandos que tendré que ejecutar yo (`flutter gen-l10n`, `flutter pub get`, generación de Drift…).
Ten en cuenta el estado actual del proyecto: @MEMORY.md
No modifiques ningún archivo hasta que apruebe el plan.
