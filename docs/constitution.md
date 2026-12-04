# Constitución — Querencia

Principios innegociables. Si un cambio choca con uno, Claude para y pregunta.

1. **Stack cerrado.** Flutter + Flame, flutter_bloc (solo Bloc, nunca Cubit), mocktail y bloc_test (solo en tests), get_it, go_router, Drift, fpdart y flutter gen-l10n. Cualquier dependencia nueva necesita aprobación explícita antes de añadirla a pubspec.yaml.
2. **La spec manda.** No se escribe código sin una spec aprobada en specs/. Si código y spec no coinciden, se corrige el código o se actualiza la spec con aprobación. Las reglas de juego salen de docs/gdd.md.
3. **Clean Architecture por feature.** lib/features/<feature>/{domain,data,presentation}. domain no importa data, presentation ni Flutter. La capa de juego (lib/game) solo llama a casos de uso. Los casos de uso devuelven Either<Failure, T> y nunca lanzan excepciones hacia presentation.
4. **Tests obligatorios.** Cada caso de uso, repositorio y Bloc tiene tests de éxito, error y vacío. El tiempo siempre se inyecta (reloj falso en tests). Cobertura mínima: 80 % en domain y 60 % global. Nada se da por terminado con tests en rojo o avisos de very_good_analysis.
5. **Datos del jugador.** Todo se guarda en el dispositivo. Ningún dato sale de él salvo la copia en Google Play Juegos o iCloud que el jugador activa. Sin analítica, anuncios ni servicios de terceros sin aprobación.
6. **Idioma.** Código, nombres, comentarios y commits en inglés. Ningún texto visible escrito en el código: todo en ARB (app_es.arb y app_en.arb) con las mismas claves.
7. **Herramientas.** Las herramientas de tools/ quedan fuera del stack de la app; tienen sus propios tests.
