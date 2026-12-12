# Validación de la spec 009 — Estaciones, luz del día y clima

Fecha: 11 dic 2026 · Rama: feat/009c-tiempo-depuracion · Specs hijas: 009a (PR #36), 009b (PR #37) y 009c.

Resultado global: 2895 tests en verde, `flutter analyze` sin avisos, cobertura de dominio 97,2 % y global 96,5 % (mínimos: 80 % y 60 %). La migración de Drift v1 → v2 tiene sus tests (test/drift/app_database/).

## Requisitos funcionales

Rutas relativas a test/. «Emulador» = Pixel_10, sabor dev, en horizontal (009b T6 y 009c T3-T5).

| RF | Cómo se comprueba | Resultado |
|---|---|---|
| RF-1 | features/world_time/domain/services/season_calendar_test.dart (fronteras de QUER-171, todo el año, norte y sur) | OK |
| RF-2 | design_data/world_time_data_test.dart (inicios del GDD) y features/world_time/data/world_time_rules_source_test.dart | OK |
| RF-3 | world_conditions_model_test.dart (cambio de 23:59 a 00:00 con fundido) | OK |
| RF-4 | features/world_time/data/world_time_repository_impl_test.dart y domain/usecases/small_use_cases_test.dart (Automático por defecto) | OK |
| RF-5 | domain/services/hemisphere_resolver_test.dart («fixed preference») | OK |
| RF-6 | hemisphere_resolver_test.dart («automatic») y data/device_sources_test.dart | OK |
| RF-7 | small_use_cases_test.dart y device_sources_test.dart (región leída en cada apertura) | OK |
| RF-8 | world_conditions_model_test.dart, displayed_days_and_setup_test.dart, presentation/world_time_debug_link_test.dart y world_time_debug_bloc_test.dart; emulador: Sur pasa diciembre a primavera al momento | OK |
| RF-9 | world_time_repository_impl_test.dart y small_use_cases_test.dart (fallo y valor inválido → norte con log); world_time_debug_bloc_test.dart (la sección de dev con el hemisferio ilegible) | OK |
| RF-10 | domain/services/day_light_test.dart | OK |
| RF-11 | world_time_data_test.dart (horas, transiciones de 60 min y puntos de luz) y world_time_rules_source_test.dart | OK |
| RF-12 | game/world_time/world_time_layers_test.dart y map_scene_world_time_test.dart (capas en el viewport bajo la interfaz); emulador: joystick, botón de acción, contador y panel sin teñir | OK |
| RF-13 | day_light_test.dart y domain/entities/light_sample_test.dart | OK |
| RF-14 | features/world_time/light_continuity_test.dart (48 h × 4 estaciones × 15 parejas de clima); emulador a ×1440 sin saltos | OK |
| RF-15 | world_conditions_model_test.dart y components/light_layer_component_test.dart | OK |
| RF-16 | weather_timeline_test.dart, world_conditions_model_test.dart y effect_mix_test.dart | OK |
| RF-17 | world_conditions_model_test.dart (fundido de 10 min) | OK |
| RF-18 | world_conditions_model_test.dart (transiciones multiplicadas) | OK |
| RF-19 | small_use_cases_test.dart (EnsureGameSave), world_time_repository_impl_test.dart, device_sources_test.dart y core/di/world_time_wiring_test.dart; emulador: partida estable tras v1 → v2 | OK |
| RF-20 | weather_calculator_test.dart | OK |
| RF-21 | weather_calculator_test.dart | OK |
| RF-22 | world_time_rules_source_test.dart («snow outside the winter is an issue») y weather_calculator_test.dart | OK |
| RF-23 | weather_calculator_test.dart y get_weather_day_test.dart | OK |
| RF-24 | get_weather_day_test.dart y world_time_repository_impl_test.dart (sin pisar un día resuelto) | OK |
| RF-25 | get_weather_day_test.dart y world_time_repository_impl_test.dart (poda) | OK |
| RF-26 | domain/entities/weather_day_test.dart (hadRain, weatherAtMinute) y get_weather_day_test.dart | OK |
| RF-27 | get_weather_day_test.dart (futuro, antes de la creación, más de 60 días) | OK |
| RF-28 | weather_timeline_test.dart, displayed_days_and_setup_test.dart y game/world_time/world_time_controller_test.dart | OK |
| RF-29 | weather_timeline_test.dart y world_time_controller_test.dart | OK |
| RF-30 | effect_mix_test.dart y components/rain_effect_component_test.dart; emulador (día y noche) | OK |
| RF-31 | flash_scheduler_test.dart, effect_mix_test.dart, world_time_controller_test.dart y light_layer_component_test.dart; emulador: destello capturado | OK |
| RF-32 | effect_mix_test.dart y components/snow_effect_component_test.dart; emulador | OK |
| RF-33 | effect_mix_test.dart y components/fog_effect_component_test.dart; emulador | OK |
| RF-34 | effect_mix_test.dart y los tests de los tres componentes de efecto; emulador: nublado sin efecto | OK |
| RF-35 | effect_mix_test.dart, world_time_rules_source_test.dart y los tests de los componentes | OK |
| RF-36 | world_time_layers_test.dart, map_scene_world_time_test.dart y los tests de lluvia y nieve; emulador: fuera del rombo del 12 × 12 | OK |
| RF-37 | light_layer_component_test.dart (multiplicación); emulador: efectos de noche | OK |
| RF-38 | world_time_controller_test.dart, map_scene_world_time_test.dart y los tests de los efectos (pausa); emulador: vuelta del segundo plano | OK |
| RF-39 | world_time_controller_test.dart, displayed_days_and_setup_test.dart y presentation/world_time_inputs_loader_test.dart | OK |
| RF-40 | world_time_controller_test.dart y displayed_days_and_setup_test.dart (reloj hacia atrás) | OK |
| RF-41 | get_weather_day_test.dart, displayed_days_and_setup_test.dart y world_time_controller_test.dart | OK |
| RF-42 | get_weather_day_test.dart (año 2100, días intermedios sin resolver) | OK |
| RF-43 | world_time_rules_source_test.dart, design_data/world_time_data_test.dart (archivo real y esquema), core/di/world_time_rules_fallback_test.dart y small_use_cases_test.dart | OK |
| RF-44 | world_time_controller_test.dart (×1440 y saltos sin transición); emulador: un día por minuto a ×1440 | OK |
| RF-45 | world_time_debug_bloc_test.dart, world_time_debug_section_test.dart, debug_menu_page_test.dart y core/di/dev_tools_wiring_test.dart; emulador | OK |
| RF-46 | world_time_debug_bloc_test.dart y world_time_debug_section_test.dart; emulador | OK |
| RF-47 | world_time_debug_bloc_test.dart, world_time_debug_section_test.dart, world_time_debug_link_test.dart y world_conditions_model_test.dart; emulador | OK |
| RF-48 | world_time_debug_bloc_test.dart, core/di/dev_tools_wiring_test.dart (solo dev); APK prod sin menú ni mapas (009c T5) | OK |
| RF-49 | presentation/world_time_texts_test.dart, world_time_debug_section_test.dart (horas en es y en) y core/l10n/arb_parity_test.dart (mismas claves en es y en) | OK |

## Requisitos no funcionales

| RNF | Cómo se comprueba | Resultado |
|---|---|---|
| RNF-1 | Medición en el móvil del dueño del producto, en profile (ver abajo): +0,11 ms de p95 en la comparación limpia | OK |
| RNF-2 | flash_scheduler_test.dart y world_time_rules_source_test.dart (mínimo 1/3 s entre destellos) | OK |
| RNF-3 | features/world_time/weather_vector_test.dart (365 días, vector fijo) y weather_random_test.dart | OK |
| RNF-4 | features/world_time/weather_distribution_test.dart (10.000 días por estación, ±2 puntos) | OK |
| RNF-5 | Reloj falso en todos los tests de dominio; `Random` inyectado en los efectos | OK |
| RNF-6 | device_sources_test.dart (región del dispositivo, sin red) | OK |

## Revisión de arte

Aprobada por el dueño del producto en la ronda 1 (11 dic 2026), sin cambios en `world_time.json` (009c T5).

## RNF-1 — Medición

Móvil del dueño del producto (Huawei SNE-LX1), APK dev en profile, mapa grande con 30 animales, protocolo de la spec 008 (5 s de calentamiento, 20 s de captura, 3 repeticiones). Valores de `run=all` de las líneas MEASURE de logcat, en ms (11 dic 2026, de 15:28 a 15:42).

| Orden | Escena | Lógica p95 | Dibujo p95 | Raster media | Raster p95 | Fotograma media | Fotograma p95 |
|---|---|---|---|---|---|---|---|
| 1 | Base («Sin capa»), prado abierto | 2,01 | 6,09 | 13,66 | 17,68 | 21,75 | 28,31 |
| 2 | Tormenta de noche, prado abierto | 2,13 | 6,45 | 15,72 | 17,06 | 25,29 | 31,93 |
| 3 | Base («Sin capa»), junto a la casa | 2,02 | 6,19 | 14,62 | 17,39 | 23,29 | 29,37 |
| 4 | Noche sin efectos (soleado forzado), junto a la casa | 2,15 | 6,36 | 12,49 | 15,21 | 20,38 | 25,49 |
| 5 | Lluvia de noche (forzada), junto a la casa | 2,18 | 6,46 | 14,08 | 15,22 | 21,70 | 25,47 |

- Criterio: p95 del peor caso ≤ p95 de la base + 2 ms. Tormenta de noche frente a la base: +3,62 ms (frente a la 1) y +2,56 ms (frente a la 3): NO se cumple con estas pasadas.
- La lógica y el dibujo de Flame no cambian (≈ 2,1 y 6,4 ms de p95): la diferencia está en la GPU.
- La capa de luz de noche y la lluvia de 120 gotas no suben el fotograma (pasadas 4 y 5, por debajo incluso de la base 3). El ruido entre pasadas parecidas es de 1 a 4 ms en este móvil (pasadas 3 y 4, que solo se diferencian en la capa de luz).
- Valor absoluto: ninguna escena con 30 animales baja de 16,6 ms en este móvil (solo se informa).
- Faltó repetir tormenta y base seguidas en la misma posición: el móvil se desconectó. Se repitió al reconectarlo (abajo).

### Comparación limpia (la que cuenta, por decisión del dueño del producto)

Las 4 pasadas seguidas, alternas y sin mover la cámara (11 dic 2026, por la tarde):

| Orden | Escena | Lógica p95 | Dibujo p95 | Raster media | Raster p95 | Fotograma media | Fotograma p95 |
|---|---|---|---|---|---|---|---|
| 6 | Tormenta de noche | 2,40 | 7,07 | 15,80 | 17,34 | 26,55 | 31,83 |
| 7 | Base («Sin capa») | 2,30 | 6,65 | 14,49 | 18,06 | 24,45 | 31,02 |
| 8 | Tormenta de noche | 2,41 | 7,06 | 15,72 | 17,20 | 26,56 | 31,88 |
| 9 | Base («Sin capa») | 2,31 | 6,70 | 14,62 | 18,75 | 24,55 | 32,47 |

- p95 del fotograma: tormenta de noche 31,86 ms de media (6 y 8) y base 31,75 ms (7 y 9): **+0,11 ms ≤ 2 ms. RNF-1 se cumple.**
- La media del fotograma sube unos 2 ms con la tormenta (26,6 frente a 24,5), pero el criterio es el p95.
- Las pasadas 1 y 2 se tomaron en la misma posición, pero no alternas y con las gallinas moviéndose: dan +3,62 ms, que no cumpliría el criterio. La pasada 3 se tomó en otra posición (+2,56 ms frente a la 2). Las 4 y 5 son de diagnóstico (luz y lluvia sin tormenta).
- En la comparación limpia las dos bases difieren entre sí 1,45 ms (31,02 y 32,47): el +0,11 ms está dentro del ruido de este móvil, y la media del fotograma sube unos 2 ms con la tormenta.
- Decisión (12 dic 2026): el dueño del producto da RNF-1 por cumplido con la comparación limpia de las pasadas 6 a 9, sabiendo lo anterior.
- Valor absoluto (solo se informa): unos 32 ms de p95 con 30 animales en este móvil, que es muy antiguo; no llega a 16,6 ms ni sin capa.
