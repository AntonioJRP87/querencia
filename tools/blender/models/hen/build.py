"""Builds the hen of the vertical slice (spec 007).

Run it with Blender (the CI job does):

    blender -b --factory-startup --python models/hen/build.py

It writes ``models/generated/hen.blend``; that file is generated and never
committed. The model follows the contract of the artists (LEEME.md): 1 unit =
1 tile, the origin is the centre of the base on the floor and the hen looks at
-Y. Its skeleton and its animations come in T16 and its plumage in T17.
"""
import os
import sys

import bpy

MODELS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOOL = os.path.dirname(MODELS)
for folder in (MODELS, TOOL):  # the model scripts and the pure modules of the export tool
    if folder not in sys.path:
        sys.path.insert(0, folder)

from common import markers  # noqa: E402
from hen import anatomy, layout  # noqa: E402

OUTPUT_NAME = "hen.blend"
SOURCE_FPS = 24


def build_model(scene):
    """Build the hen in ``scene`` and return its collection."""
    scene.render.fps = SOURCE_FPS
    scene.frame_start, scene.frame_end = 1, 48
    collection = bpy.data.collections.new(layout.COLLECTION_NAME)
    scene.collection.children.link(collection)
    anatomy.build_parts(collection, layout.PARTS)
    markers.make_markers(collection, layout.MARKERS)
    scene.frame_set(1)
    bpy.context.view_layer.update()
    return collection


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    build_model(bpy.context.scene)
    folder = os.path.join(MODELS, "generated")
    os.makedirs(folder, exist_ok=True)
    path = os.path.join(folder, OUTPUT_NAME)
    bpy.ops.wm.save_as_mainfile(filepath=path)
    print(f"Gallina guardada en {path}")


if __name__ == "__main__":
    main()
