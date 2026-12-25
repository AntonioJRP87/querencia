"""Build a hairstyle in Blender (spec 010g, T1): its collection ``Hair_<id>`` with the
pieces in greys, following the bone of the body they grow on, and their strands. The
strands are added after the armature modifier, so that they follow the deformed mesh. The
numbers come from ``layout.hair_of``. Run inside Blender."""
import bpy

from common import fur, solids
from player import layout, materials, rig as player_rig


def build(hair_id, scene, armature, silhouette):
    hair = layout.hair_of(hair_id, silhouette).in_scene()
    collection = bpy.data.collections.new(hair.collection)
    scene.collection.children.link(collection)
    parts = solids.build_parts(collection, hair.parts, lambda part: materials.hair(part.name + "_mat"))
    player_rig.skin_layer(armature, parts, hair.bones)
    fur.add_hair(parts, hair.fur, **hair.strand)
    return collection


def build_all(scene, armature, silhouette):
    """Every hairstyle of the registry on ``silhouette``."""
    return [build(hair_id, scene, armature, silhouette) for hair_id in layout.HAIR_MODULES]
