# Plan 006a — Exportación de sprites: lógica pura y CI
Estado: aprobado (4 dic 2026). Plan maestro: specs/006-exportacion-sprites/plan.md; este plan solo reparte su parte. Spec: specs/006a-exportacion-logica/spec.md · Rama: feat/006a-exportacion-logica. Sin código en esta fase.

## Qué incluye (del plan maestro)
- Sección 1, archivos puros: `export_config.json`, `sprite_export/{errors,config,manifest,naming,directions,timing,png_io,trim,packer,atlas,atlas_json,validation,output,progress,pipeline,cli,verify}.py`, `tests/`, `requirements-ci.txt`, `pytest.ini`, cambios en `.gitignore` y `.github/workflows/ci.yml`.
- Sección 2: entidades y la interfaz `Renderer` (aquí solo con el `FakeRenderer` de las pruebas).
- Sección 3: lógica 3.1 (fotogramas), 3.3 (recorte), 3.4 (empaquetado), 3.5 (escritura y confirmación). Quedan para 006b la 3.2 (giro, la tabla de ángulos sí se escribe aquí en `directions.py` y se comprueba en Blender) y la 3.6 (escena).
- Sección 4: salida por consola, códigos de salida.
- Sección 6: decisiones D1 a D5 y D9 a D13. Sección 8: todas las pruebas de pytest.

## Orden
Configuración y CI primero (T1, T2); los módulos puros después (T3 a T8); flujo, verificación y línea de órdenes al final (T9, T10).
