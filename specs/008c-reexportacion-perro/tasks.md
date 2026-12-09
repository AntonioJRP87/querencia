# Tareas 008c — Re-exportación del perro (trámite aparte, máx. 3 rondas de retoque)
Hija de specs/008-integracion-prueba-vertical. Plan: sección A (marcha) y RF-14, RF-15. Depende de 008a T1. Rama: feat/008c-reexportacion-perro.

- [ ] **T1. Marcha del perro para 1,6 y 4 tiles/s.** RF-12, 13, 14
  - Hecho cuando: `gait.py` y el manifiesto dan caminar a 1,6 y correr a 4 tiles/s; `model_checks` (zancada ±10 % leyendo `controls_rules.json`) y pytest en verde; job del perro verde en la PR.
- [ ] **T2. Revisión de arte de la nueva marcha.** RF-14
  - Hecho cuando: el usuario aprueba el paquete de revisión (máx. 3 rondas, contadas aparte de las de 007).
- [ ] **T3. Arte nuevo en el repositorio.** RF-15
  - Hecho cuando: `tools/sync_sprites.sh` trae el perro aprobado, `PROVENANCE.md` actualizado y los tests de zancada de 008a T10 pasan con él.
