# Spec 005b — Botón de acción: juego y pantalla
Estado: aprobada

Parte de la spec 005 (dividida en 005a y 005b el 4 dic 2026). Los números de RF, HU y RNF son los de la spec maestra (specs/005-boton-accion/spec.md), que sigue siendo la referencia y no se copia aquí para que no se desincronice.
Jira: QUER-37 (162, 163 y 161 en pantalla). GDD: secciones 12 y 19.5.
Dependencias: 005a integrada en develop.

## Contexto y objetivo
Segunda de dos partes. Construye con el dominio de 005a el botón, el contorno, el cambio de `ControlsGame` (entrada, mirada, objetivo), la pantalla con los textos traducidos y el cableado, y cierra la spec en el emulador. Resultado visible: en dev, en el mapa grande, el botón dice «Entrar», «Recoger», «Acariciar» o «Usar» según lo que hay delante, con el contorno dorado en el objetivo.

## Requisitos que cubre
RF-5, RF-11 a RF-15 (en pantalla), RF-16 a RF-26, RF-28, RF-29, RF-30 (pantalla de error), RNF-1 a RNF-4, más el cambio en `core/` (AppLogger.debug, dorado en AppColors, registro en register_controls_test.dart) aprobado el 4 dic 2026.

## Criterios de finalización
- `flutter analyze` sin avisos, `flutter test` en verde y cobertura dentro de los mínimos (80 % domain, 60 % global).
- Comprobación en el emulador en horizontal con el sabor dev (criterios de la spec maestra) y 60 fps medidos en profile.
- En prod no hay botón, contorno ni seta.
- Jira: QUER-37 y sus subtareas 161-163 pasan a Listo tras mergear la PR.
