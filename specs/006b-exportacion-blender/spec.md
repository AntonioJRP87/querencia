# Spec 006b — Exportación de sprites: Blender, modelo de prueba y documentación
Estado: implementada

Parte de la spec 006 (dividida en 006a y 006b el 4 dic 2026). Los números de RF, HU y RNF son los de la spec maestra (specs/006-exportacion-sprites/spec.md), que sigue siendo la referencia y no se copia aquí para que no se desincronice.
Jira: QUER-32, con QUER-147 (script de render por lotes) y QUER-149 (convención de nombres documentada).
Dependencias: 006a integrada en develop (lógica pura, CI y línea de órdenes).

## Contexto y objetivo
Segunda y última parte. Conecta la lógica pura con Blender, que corre solo en el CI (Linux, Blender 5.3 sin pantalla; nadie del equipo lo tiene en local): comprobaciones de escena, importación del modelo, giro por dirección, render de las pasadas `body` y `shadow`, el modelo de prueba (un cuadrúpedo con `idle` y `walk`), su manifiesto, las comprobaciones en el CI y la documentación del pipeline y del contrato del artista. Resultado visible: la exportación completa del modelo de prueba, revisada por arte.

## Requisitos que cubre
RF-1 (de principio a fin), RF-3 (comprobaciones de escena), RF-5, RF-8, RF-9, RF-10, RF-11, RNF-4 (job de CI con Blender) y los criterios de finalización de la spec 006 que dependen de Blender.

## Criterios de finalización
- La exportación del modelo de prueba con 8 direcciones cumple los criterios de la spec 006 y arte la ha revisado en los artefactos del job de CI.
- `pytest` y el CI siguen en verde.
- Jira: QUER-32 y sus subtareas 147, 148 y 149 pasan a «Listo» al mergear la PR, con un comentario con el enlace.
