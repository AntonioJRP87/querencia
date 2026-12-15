"""The hoe (spec 010b2, T3): a handle and a blade in the collection ``Tool_hoe``,
held by the right hand: both follow the bone ``hand_r``. Run inside Blender."""
import bpy

from common import solids
from player import layout, materials, rig as player_rig


def build(scene, armature):
    collection = bpy.data.collections.new(layout.TOOL_COLLECTION)
    scene.collection.children.link(collection)
    parts = solids.build_parts(collection, layout.HOE_PARTS, lambda part: materials.cloth(part.name + "_mat", part.color))
    player_rig.skin_layer(armature, parts, layout.TOOL_BONES)
    return collection
