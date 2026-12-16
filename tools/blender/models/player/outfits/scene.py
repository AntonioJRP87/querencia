"""Build an outfit in Blender (spec 010f, T1): its collection ``Outfit_<id>``
with the pieces in their final colour, following the bones of the body they
cover. The numbers come from ``layout.outfit_of``. Run inside Blender."""
import bpy

from common import solids
from player import layout, materials, rig as player_rig
from player.outfits.cloth import grain_contrast


def build(outfit_id, scene, armature, silhouette):
    outfit = layout.outfit_of(outfit_id, silhouette).in_scene()
    collection = bpy.data.collections.new(outfit.collection)
    scene.collection.children.link(collection)
    parts = solids.build_parts(collection, outfit.parts, lambda part: materials.cloth(part.name + "_mat", part.color, grain_contrast(part.color), materials.CLOTH_GRAIN_SCALE))
    player_rig.skin_layer(armature, parts, outfit.bones)
    return collection


def build_all(scene, armature, silhouette):
    """Every outfit of the registry on ``silhouette``."""
    return [build(outfit_id, scene, armature, silhouette) for outfit_id in layout.OUTFIT_MODULES]
