"""Entry point of the sprite export inside Blender.

    blender -b escena_plantilla.blend --python export_sprites.py -- \
        --manifest models/<modelo>.json [--out <carpeta>] [--keep-raw <carpeta>]

Blender keeps the arguments before ``--``; the rest go to the tool. The exit
code is the one of the command line of the tool (0 good, 1 validation, 2 render
or packing, 3 locked folder, 4 wrong use).
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from sprite_export import cli  # noqa: E402
from sprite_export.blender_render import BlenderRenderer  # noqa: E402
from sprite_export.config import load_config  # noqa: E402


def make_renderer():
    return BlenderRenderer(load_config())


sys.exit(cli.main(cli.arguments_after_separator(sys.argv), make_renderer))
