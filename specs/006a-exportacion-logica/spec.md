# Spec 006a — Exportación de sprites: lógica pura y CI
Estado: implementada

Parte de la spec 006 (dividida en 006a y 006b el 4 dic 2026). Los números de RF, HU y RNF son los de la spec maestra (specs/006-exportacion-sprites/spec.md), que sigue siendo la referencia y no se copia aquí para que no se desincronice.
Jira: QUER-32, con QUER-148 (empaquetado de atlas) y la parte de lógica de QUER-149 (convención de nombres). La spec 006b (Blender) depende de esta.

## Contexto y objetivo
Primera de dos partes. Construye todo lo que no necesita Blender: configuración, nombres, direcciones, remuestreo, PNG, recorte, empaquetado, atlas, JSON, manifiesto y validación, salida segura, progreso, flujo completo y línea de órdenes, más el trabajo de CI con pytest. El flujo completo se prueba con un renderizador falso. Resultado visible: ninguno todavía; todo se comprueba con pytest en local y en el CI.

## Requisitos que cubre
RF-2, RF-3 (la parte pura), RF-4, RF-6, RF-7, RF-12 a RF-33 (salvo el render de Blender) y RNF-1, RNF-3, RNF-5, RNF-6 y RNF-7.

## Criterios de finalización
- `pytest` en verde en local y en el trabajo `sprites-tools` del CI, con cobertura ≥ 80 % de los módulos puros.
- `flutter analyze` y `flutter test` siguen en verde (no se toca `lib/`).
- Sin cambios en Jira hasta 006b (QUER-32 a «En curso» al empezar T1).
