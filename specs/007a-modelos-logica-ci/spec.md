# Spec 007a — Modelos de la prueba vertical: comprobaciones, láminas y CI
Estado: implementada (9 dic 2026; revisión de arte aprobada por el usuario el 9 dic 2026)

Parte de la spec 007 (dividida en 007a y 007b el 5 dic 2026). Los números de RF, HU y RNF son los de la spec maestra (specs/007-modelos-prueba-vertical/spec.md), que sigue siendo la referencia y no se copia aquí para que no se desincronice.
Jira: QUER-33 (historia; no se cierra aquí). Dependencias: 006 integrada en develop.

## Contexto y objetivo
Primera parte: todo lo que no es modelar. Umbrales en configuración, comprobaciones puras sobre imágenes, láminas y GIF de revisión, el cambio de ruido del render y el workflow reutilizable de CI. Todo con pytest salvo el render (que se comprueba en el CI con Blender en 007b).

## Requisitos que cubre
RF-5 y RF-6 (comprobaciones), RF-7 (píxeles puros), RF-10 (margen), RF-17 y RF-18 (workflow), RF-19, RF-20, RF-21 (ruido), RF-23, RF-24 (tests puros), RF-25 (láminas y GIF), RNF-3.

## Criterios de finalización
Pytest verde con la cobertura mínima de la herramienta, Pillow fijado solo en `requirements-ci.txt`, el cambio de ruido sin romper el CI de la 006 y el workflow reutilizable probado por sus tests.
