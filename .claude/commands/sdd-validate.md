---
description: SDD · Valida la spec RF por RF (tests + comprobación manual en emulador)
---
Recorre specs/$1/spec.md requisito por requisito. Para cada RF indica qué test
lo cubre y el resultado de ejecutarlo con `flutter test`. Ejecuta también `flutter analyze` (sin avisos) y `flutter test --coverage`: calcula con coverage/lcov.info
el % de líneas (LH/LF) en lib/features/*/domain y global, y compáralos con el mínimo de la constitución
(80 % y 60 %).
Los RF de interfaz se cubren con widget tests. Los que no se puedan testear así (escena
de Flame, gestos táctiles, audio, simulación al volver tras un tiempo, aspecto en
horizontal),
déjamelos como lista de comprobación manual para el emulador en horizontal (sabor dev), indicando
qué debo ver en cada uno.
Si algún RF no está cubierto o falla, dilo claramente. NO arregles nada todavía.
Después comprueba los criterios de finalización y dame un veredicto:
¿la spec está cumplida?
