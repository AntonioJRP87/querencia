"""Builds the player of the game, one .blend per silhouette (spec 010b2, 010e): the
layers that are ready as collections of one scene.

Run it with Blender (the CI job does):

    blender -b --factory-startup --python models/player/build.py

It writes ``models/generated/player-s1.blend`` and ``player-s2.blend``; those
files are generated and never committed. The model follows the contract of the artists (LEEME.md): 1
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
from player import anatomy, animations, layout, rig  # noqa: E402
from player.hair import short  # noqa: E402
from player.outfits import workwear  # noqa: E402
from player.tools import hoe  # noqa: E402

SOURCE_FPS = 24
RULES = os.path.join(os.path.dirname(os.path.dirname(TOOL)), "assets", "data", "controls_rules.json")


def build_model(scene, silhouette="s1"):
    """Build the layers of ``silhouette`` in ``scene``; returns the collection of
    the body (the one the checks measure). Only silhouette 1 has the layers of
    the pilot (outfit, hair and tool) for now; the others have the body, the
    features, the rig and the animations (spec 010e)."""
    shape = layout.body_of(silhouette)
    scene.render.fps = SOURCE_FPS
    body = bpy.data.collections.new(layout.BODY_COLLECTION)
    scene.collection.children.link(body)
    parts = anatomy.build_body(body, shape.body_parts)
    points = markers.make_markers(body, shape.markers)
    features = bpy.data.collections.new(layout.FEATURES_COLLECTION)
    scene.collection.children.link(features)
    parts = list(parts) + list(anatomy.build_features(features, shape.feature_parts))
    armature = rig.make_armature(body, shape.bones)
    rig.skin_parts(armature, parts, shape.bones)
    rig.attach_markers(armature, points, positions=shape.markers)
    if silhouette == layout.SILHOUETTE:
        workwear.build(scene, armature)
        short.build(scene, armature)
        hoe.build(scene, armature)
    animations.build_actions(armature, RULES)
    scene.frame_start, scene.frame_end = 1, 48
    scene.frame_set(1)
    bpy.context.view_layer.update()
    return body


def main():
    folder = os.path.join(MODELS, "generated")
    os.makedirs(folder, exist_ok=True)
    for silhouette in layout.SILHOUETTES:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        build_model(bpy.context.scene, silhouette)
        path = os.path.join(folder, layout.blend_name(silhouette))
        bpy.ops.wm.save_as_mainfile(filepath=path)
        print(f"Jugador {silhouette} guardado en {path}")


if __name__ == "__main__":
    main()
