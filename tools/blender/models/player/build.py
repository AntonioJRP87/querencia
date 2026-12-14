"""Builds the player of the game, silhouette 1 (spec 010b2): the layers that
are ready as collections of one scene.

Run it with Blender (the CI job does):

    blender -b --factory-startup --python models/player/build.py

It writes ``models/generated/player-s1.blend``; that file is generated and
never committed. The model follows the contract of the artists (LEEME.md): 1
unit = 1 tile, the origin is the centre of the base on the floor and the
player looks at -Y. Each layer is a collection (``Body``, ``Features``, ...)
and the body is in greys (RF-6).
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
from player import anatomy, layout  # noqa: E402

SOURCE_FPS = 24


def build_model(scene):
    """Build the layers in ``scene``; returns the collection of the body (the
    one the checks measure)."""
    scene.render.fps = SOURCE_FPS
    body = bpy.data.collections.new(layout.BODY_COLLECTION)
    scene.collection.children.link(body)
    anatomy.build_body(body)
    markers.make_markers(body, layout.MARKERS)
    features = bpy.data.collections.new(layout.FEATURES_COLLECTION)
    scene.collection.children.link(features)
    anatomy.build_features(features)
    bpy.context.view_layer.update()
    return body


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    build_model(bpy.context.scene)
    folder = os.path.join(MODELS, "generated")
    os.makedirs(folder, exist_ok=True)
    path = os.path.join(folder, layout.BLEND_NAME)
    bpy.ops.wm.save_as_mainfile(filepath=path)
    print(f"Jugador guardado en {path}")


if __name__ == "__main__":
    main()
