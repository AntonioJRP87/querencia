# Plan 007a — Modelos de la prueba vertical: comprobaciones, láminas y CI
Estado: aprobado (5 dic 2026). Plan maestro: specs/007-modelos-prueba-vertical/plan.md; este plan solo reparte su parte. Rama: feat/007a-modelos-logica-ci. Sin código en esta fase.

## Qué incluye (del plan maestro)
- Sección 1 (umbrales) como configuración; sección 3.2 (`quality.py`, `sheet.py`, `gifs.py`, configuración de umbrales), 3.3 (`ci/vertical_checks.py`), 3.4 (workflow reutilizable), 3.5 (ruido en `blender_render.py` y configuración); sección 4 (lógica del salto de bucle, bloques lisos y contorno); sección 7 (tests de pytest y de workflows).
- Decisiones D-3 (suelo del salto), D-4 (Pillow fijado, solo en `requirements-ci.txt`), D-5 y D-6.

## Orden
Configuración (T1), comprobaciones (T2 a T4), láminas y GIF (T5, T6), ruido del render (T7), comprobador de salida (T8) y workflow (T9).
