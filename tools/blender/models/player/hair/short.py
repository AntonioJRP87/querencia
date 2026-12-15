"""The short hair (spec 010b2, T3): a cap on the skull and strands that grow on it,
in greys, in the collection ``Hair_short``. The cap follows the bone ``head``
and the strands are added after the armature modifier, so that they follow the
deformed mesh. A fixed seed makes two generations give the same hair. Run inside
Blender."""
import bpy

from common import fur, solids
from player import layout, materials, rig as player_rig


def build(scene, armature):
    collection = bpy.data.collections.new(layout.HAIR_COLLECTION)
    scene.collection.children.link(collection)
    parts = solids.build_parts(collection, layout.HAIR_PARTS, lambda part: materials.hair(part.name + "_mat"))
    player_rig.skin_layer(armature, parts, layout.HAIR_BONES)
    fur.add_hair(parts, layout.HAIR_FUR)
    return collection
