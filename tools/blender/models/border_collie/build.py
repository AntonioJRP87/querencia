"""Builds the border collie of the vertical slice (spec 007).

Run it with Blender (the CI job does):

    blender -b --factory-startup --python models/border_collie/build.py

It writes ``models/generated/border-collie.blend``; that file is generated and
never committed. The model follows the contract of the artists (LEEME.md):
1 unit = 1 tile, the origin is the centre of the base on the floor and the dog
looks at -Y.
"""
import os
import sys

import bpy

MODELS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if MODELS not in sys.path:
    sys.path.insert(0, MODELS)

from border_collie import anatomy, layout  # noqa: E402
from common import markers  # noqa: E402

COLLECTION_NAME = "BorderCollie"
OUTPUT_NAME = "border-collie.blend"
SOURCE_FPS = 24


def build_model(scene):
    """Build the dog in ``scene`` and return its collection."""
    scene.render.fps = SOURCE_FPS
    scene.frame_start, scene.frame_end = 1, 48
    collection = bpy.data.collections.new(COLLECTION_NAME)
    scene.collection.children.link(collection)
    anatomy.build_parts(collection, layout.PARTS)
    markers.make_markers(collection, layout.MARKERS)
    return collection


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    build_model(bpy.context.scene)
    folder = os.path.join(MODELS, "generated")
    os.makedirs(folder, exist_ok=True)
    path = os.path.join(folder, OUTPUT_NAME)
    bpy.ops.wm.save_as_mainfile(filepath=path)
    print(f"Perro guardado en {path}")


if __name__ == "__main__":
    main()
