# Plan 006b — Exportación de sprites: Blender en el CI, modelo de prueba y documentación
Estado: aprobado (4 dic 2026; cambio a Blender en el CI aprobado el mismo día). Plan maestro: specs/006-exportacion-sprites/plan.md; este plan solo reparte su parte. Spec: specs/006b-exportacion-blender/spec.md · Rama: feat/006b-exportacion-blender (tras mergear 006a). Sin código en esta fase.

## Decisión de ejecución
Nadie del equipo tiene Blender en local: la escena plantilla se generó en la nube. La exportación oficial corre en el CI, en Linux, con Blender 5.3 sin pantalla, y deja los PNG y el JSON como artefactos del job para revisarlos (RNF-4). No hay pruebas manuales en local: sus comprobaciones pasan a ser pasos del job.

## Qué incluye (del plan maestro)
- Sección 1: `export_sprites.py`, `sprite_export/blender_scene.py`, `sprite_export/blender_render.py`, `test_assets/make_test_quadruped.py`, `models/test-quadruped.json`, `LEEME.md` (modifica) y, nuevos, el job `sprites-export` en `.github/workflows/ci.yml` y `ci/` (scripts de comprobación del job).
- Sección 3: lógica 3.2 (giro por dirección con un vacío padre y la tabla ya escrita en 006a) y 3.6 (comprobaciones de escena).
- Sección 6: decisiones D6, D7, D8 y D11, más D14 y D15 (abajo).
- Sección 8: las comprobaciones con Blender, ahora en el job.

## Job `sprites-export` (D14)
- Ejecución: solo con cambios en `tools/blender/**` y a mano (`workflow_dispatch`); no es requisito del `check` de Flutter ni de las ramas protegidas. Linux (`ubuntu-latest`), `timeout-minutes: 30`.
- Blender: `blender-5.3.0-linux-x64.tar.xz` de download.blender.org (407 MB, 1255 MB extraído, unos 13 s de extracción). Su SHA-256 (`dacb8264197a3f7fda6001285a5a506fc97ee943881261c2c3bd63c882f22e05`) está fijado en el workflow; si no coincide, el job falla.
- Caché: `actions/cache` con la clave `blender-5.3.0-linux-x64-<sha256>` sobre el directorio extraído. Sin caché, descarga, verificación y extracción; con caché, restaurar.
- Pasos: restaurar o descargar Blender → generar el modelo de prueba (`blender -b --python test_assets/make_test_quadruped.py`) → exportar (`blender -b escena_plantilla.blend --python export_sprites.py -- --manifest models/test-quadruped.json --out <salida> --keep-raw <raw>`) → comprobaciones de `ci/` → subir artefactos.
- Artefactos (retención corta): salida (PNG y JSON), renders sin recortar y el log de Blender (también si el job falla).
- Duración estimada (sin medir en un runner de GitHub): sin caché, entre 10 y 20 min con la exportación; con caché, la restauración de 1,2 GB tarda entre 20 y 60 s. La primera ejecución fija las cifras reales.
- Python del job: el del sistema con `numpy==2.3.4` de `requirements-ci.txt` para `verify.py` y los scripts de `ci/`; el Python de Blender 5.3 es la 3.13 con la misma numpy.

## Comprobaciones del job (`ci/`, D15)
Un script de Blender (`ci/scene_checks.py`) cubre la escena y un script de Python (`ci/export_checks.py`) cubre la exportación; ambos salen con código distinto de 0 si algo falla y dejan una línea por comprobación en el log.
- Escena: `prepare` sin errores; pivote igual a `canvas / 2`; en `s` el cuadrúpedo mira a la cámara y las otras 7 direcciones siguen la tabla; modelo con cámara y luz propias (aviso, solo las de la plantilla); origen movido, acción inexistente y acción con desplazamiento (un error cada uno); hash del `.blend` igual antes y después (RF-10).
- Exportación: código 0 y fotogramas esperados (8 direcciones, cuerpo y sombra); `verify.py` sin diferencias píxel a píxel contra `--keep-raw`; JSON idéntico en dos ejecuciones; lienzo 1024 con los mismos px por tile; 4 direcciones con un manifiesto temporal de fauna (solo `sw`, `nw`, `ne`, `se`); `sombra: false`; validación fallida con código 1 sin tocar la salida; bloqueo obsoleto (error con instrucciones).
- No se puede simular en el CI: la interrupción a mitad (RF-29) se cubre con las pruebas de pytest de 006a.

## Decisiones nuevas
| # | Decisión | Alternativa descartada | Motivo |
| --- | --- | --- | --- |
| D14 | Job aparte con Blender descargado, con caché verificada por SHA-256 | Instalar `bpy` con pip, o un contenedor de Blender | Es el binario oficial que usa arte; la huella evita descargas alteradas; `bpy` por pip no trae exactamente la misma build |
| D15 | Comprobaciones manuales convertidas en scripts de CI | Revisión manual en un Mac | Nadie tiene Blender local; el log del job sirve de registro |

## Riesgos
- La tabla de giros y el pivote solo se verifican en el CI: las primeras ejecuciones servirán para depurar, y cada iteración cuesta minutos.
- El Blender de Linux no es el de macOS; el render debe ser igual (Cycles en CPU), pero RNF-1 solo pide determinismo en la misma máquina y versión.
- Descargar 407 MB depende de download.blender.org; si falla, el job falla y se reintenta a mano.

## Orden
Modelo de prueba (T11), job con Blender y descarga verificada (T12), escena (T13), render y punto de entrada (T14), comprobaciones de exportación (T15), documentación (T16) y revisión de arte con el cierre (T17).
