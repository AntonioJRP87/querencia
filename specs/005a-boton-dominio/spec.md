# Spec 005a — Botón de acción: datos, mapa y dominio
Estado: aprobada

Parte de la spec 005 (dividida en 005a y 005b el 4 dic 2026). Los números de RF, HU y RNF son los de la spec maestra (specs/005-boton-accion/spec.md), que sigue siendo la referencia y no se copia aquí para que no se desincronice.
Jira: QUER-37 (161 y las partes de datos de 162 y 163). GDD: secciones 12 y 19.5.
Dependencias: spec 004 integrada en develop. La spec 005b (juego y pantalla) depende de esta.

## Contexto y objetivo
Primera de dos partes. Construye lo que no depende de Flame: las reglas de la acción y su validación, la huella de los objetos del mapa, la seta del mapa grande, el buscador de objetivo con su caso de uso, la mirada, la zona del hueco, el modelo del botón, el cambio del clasificador de toques y los textos con su validación. Resultado visible: ninguno todavía; todo se comprueba con tests y con el mapa grande validado en CI.

## Requisitos que cubre
RF-1 a RF-4, RF-6 a RF-12 (geometría y modelo), RF-16, RF-17, RF-19 a RF-22, RF-27 y RF-30, y RF-5, RF-18 y RF-40 de la spec 004 (clasificador de toques). Todo sin Flame: reglas, mapa, seta, dominio y textos.

## Criterios de finalización
- `flutter analyze` sin avisos, `flutter test` en verde y cobertura dentro de los mínimos (80 % domain, 60 % global).
- El `.tmx` con la seta abre en Tiled sin avisos (lo comprueba el usuario).
- Los tests de 003 y 004 siguen en verde.
- Jira: sin cambios hasta 005b (QUER-37 a «En curso» al empezar T1).
