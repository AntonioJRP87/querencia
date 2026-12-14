"""The work clothes (spec 010b2, T3): shirt, trousers and boots wrapped over the
body, in their final colour, in the collection ``Outfit_workwear``. They follow
the bones of the body they cover. Run inside Blender."""
import bpy

from common import solids
from player import layout, materials, rig as player_rig


def build(scene, armature):
    collection = bpy.data.collections.new(layout.OUTFIT_COLLECTION)
    scene.collection.children.link(collection)
    parts = solids.build_parts(collection, layout.OUTFIT_PARTS, lambda part: materials.cloth(part.name + "_mat", part.color))
    player_rig.skin_layer(armature, parts, layout.OUTFIT_BONES)
    return collection
