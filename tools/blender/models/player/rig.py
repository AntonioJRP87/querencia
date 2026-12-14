"""The armature of the player (spec 010b2, T2): bones from layout.BONES, rigid
skinning and the markers attached to their bones. The helpers are shared with
the animals (common/rig.py). Run inside Blender."""
from common import rig as shared
from player import layout


def make_armature(collection, bones=None):
    """Create ``PlayerRig`` with the bones of ``layout.BONES``."""
    return shared.make_armature(collection, bones or layout.BONES, layout.RIG_NAME)


def skin_parts(rig, objects, bones=None):
    """Make every part follow its bone (weight 1, no blending)."""
    shared.skin_parts(rig, objects, bones or layout.BONES)


def attach_markers(rig, markers, marker_bones=None, positions=None):
    """Parent each marker to its bone without moving it."""
    shared.attach_markers(rig, markers, marker_bones or layout.MARKER_BONES, positions or layout.MARKERS)


def skin_layer(rig, objects, groups):
    """Make the parts of a layer follow the bones of ``groups`` ({bone: part names})."""
    from common.parts import BoneSpec

    zero = (0.0, 0.0, 0.0)
    shared.skin_parts(rig, objects, [BoneSpec(bone, zero, zero, None, tuple(names)) for bone, names in groups.items()])
