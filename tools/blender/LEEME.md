# Querencia · escena plantilla de render isométrico (QUER-31)

Software: Blender (bpy 5.3, Cycles CPU). Requisitos: Python 3.13 y `bpy` 5.3 (`pip install bpy`); el `.blend` se abre en Blender 5.x.
`python3 querencia_render.py setup` genera `escena_plantilla.blend` limpia; `python3 querencia_render.py test` regenera las pruebas de `out/` y guarda `escena_pruebas.blend` (con un tile y un cubo de ejemplo).

| Parámetro | Valor |
|---|---|
| Cámara | Ortográfica, fija: elevación 30°, giro 45°, sin rotación entre modelos |
| Escala | 1 unidad = 1 tile (arista 1 m). Rombo de 128×64 px lógicos, renderizado al doble: 256×128 px |
| Lienzo del sprite | 512×512 px, ortho_scale 2,828; el centro de la base del objeto cae en el píxel central (255,5) |
| Luz | Mundo gris neutro 0,62 + sol blanco (sin tinte); la hora y la estación se aplican en juego |
| Dirección de la luz | Desde arriba a la izquierda de la pantalla; la sombra cae hacia abajo a la derecha |
| Sombra | Segunda pasada: `*_sombra.png` con RGB negro y solo alfa; el objeto proyecta pero no se ve |
| Color | Vista «Estándar», sin tonemapping |

Medido en las pruebas: tile 254×128 px (umbral alfa 50 %, 256×128 con los vértices antialiasados); cubo de 1 tile: 256 px de ancho y 285 px de alto (128 de rombo + 157 de altura).
Pendiente (no implementado): render de modelos reales, exportación de 8 direcciones y atlas. El software 3D no estaba fijado en el ticket: se asumió Blender.
