# Plan 007b — Modelos de la prueba vertical: perro y gallina
Estado: aprobado (5 dic 2026). Plan maestro: specs/007-modelos-prueba-vertical/plan.md; este plan solo reparte su parte. Rama: feat/007b-modelos-arte (tras mergear 007a). Sin código en esta fase.

## Qué incluye (del plan maestro)
- Sección 3.1 (modelos: `models/common/`, `models/border_collie/`, `models/hen/`, manifiestos), 3.3 (`ci/model_checks.py`), 3.4 (llamadores por modelo), 3.6 (medición del tiempo); sección 4 (zancada, alturas y proporciones); sección 8 (riesgos).
- Los modelos se verifican en el CI con Blender: no hay ejecución local. Cada iteración cuesta minutos de CI: se agrupan cambios.

## Orden
Perro: manifiesto y workflow (T10), malla y marcadores (T11), armazón y animaciones (T12), pelo, materiales y primer render con medición de tiempo (T13), calibración de umbrales con tu revisión (T14). Gallina: malla (T15), armazón y animaciones (T16), plumaje y workflow (T17). Cierre: láminas conjuntas y revisión de arte (T18, T19).
