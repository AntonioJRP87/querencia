"""Builds the test player (spec 008, RF-30): a person of 2 tiles.

Run it with Blender (the CI job does):

    blender -b --factory-startup --python models/test_player/build.py

It writes ``models/generated/test-player.blend``; that file is generated and
never committed. The model follows the contract of the artists (LEEME.md): 1 unit
= 1 tile, the origin is the centre of the base on the floor and the player looks
at -Y. It is rigged (rigid bones) and animated with idle, walk and run, at the
speeds of the game (assets/data/controls_rules.json).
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
from test_player import anatomy, animations, layout, rig  # noqa: E402

RULES = os.path.join(os.path.dirname(os.path.dirname(TOOL)), "assets", "data", "controls_rules.json")
OUTPUT_NAME = "test-player.blend"
SOURCE_FPS = 24


def build_model(scene):
    """Build the player in ``scene`` and return its collection."""
    scene.render.fps = SOURCE_FPS
    scene.frame_start, scene.frame_end = 1, 48
    collection = bpy.data.collections.new(layout.COLLECTION_NAME)
    scene.collection.children.link(collection)
    parts = anatomy.build_parts(collection, layout.PARTS)
    points = markers.make_markers(collection, layout.MARKERS)
    armature = rig.make_armature(collection, layout.BONES)
    rig.skin_parts(armature, parts, layout.BONES)
    rig.attach_markers(armature, points, layout.MARKER_BONES, layout.MARKERS)
    animations.build_actions(armature, RULES)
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
    print(f"Jugador de prueba guardado en {path}")


if __name__ == "__main__":
    main()
