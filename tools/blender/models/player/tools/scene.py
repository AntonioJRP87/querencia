"""Build a tool in Blender (spec 010g, T1): its collection ``Tool_<id>`` with the pieces in
their final colour, held by the right hand: they follow the bone ``hand_r``. The numbers
come from ``layout.tool_of``. Run inside Blender."""
import bpy

from common import solids
from player import layout, materials, rig as player_rig


def build(tool_id, scene, armature):
    tool = layout.tool_of(tool_id).in_scene()
    collection = bpy.data.collections.new(tool.collection)
    scene.collection.children.link(collection)
    parts = solids.build_parts(collection, tool.parts, lambda part: materials.cloth(part.name + "_mat", part.color))
    player_rig.skin_layer(armature, parts, tool.bones)
    return collection


def build_all(scene, armature):
    """Every tool of the registry."""
    return [build(tool_id, scene, armature) for tool_id in layout.TOOL_MODULES]
