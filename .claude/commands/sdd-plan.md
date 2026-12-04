---
description: SDD · Genera el plan técnico de una spec aprobada
agent: plan
---
Lee docs/constitution.md, CLAUDE.md y specs/$1/spec.md. Usa la skill sdd y, si toca lib/game, la skill feature-flame (feature-flutter está pendiente: se creará con el huerto).
NO escribas código.
Genera specs/$1/plan.md con: archivos que se crean o modifican y la
responsabilidad de cada uno (por capas: domain, data, presentation, lib/game, navegación y DI),
entidades y casos de uso (con el tiempo inyectado como parámetro si hay lógica temporal), lógica no trivial en pseudocódigo, cómo se pinta en la interfaz
(estados y eventos del Bloc y qué muestra cada uno), lo que falta fuera del código Dart (JSON de reglas en
assets/data/, claves en las ARB es/en, esquema de Drift), decisiones técnicas justificadas
(con su alternativa descartada) y estrategia de tests
con mocktail y bloc_test (skill tests-flame en lib/game; tests-flutter, pendiente de crear con el huerto).
Todo debe respetar la constitución y cubrir todos los RF. Marca qué RF cubre
cada parte. Si la spec no está aprobada o tiene dudas abiertas, para y avísame.
