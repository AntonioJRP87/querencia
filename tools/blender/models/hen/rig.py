"""The armature of the hen (spec 007b, T16): bones from layout.BONES, rigid
skinning and the markers attached to their bones. The helpers are shared with
the dog (common/rig.py). Run inside Blender."""
from common import rig as shared

RIG_NAME = "HenRig"


def make_armature(collection, bones):
    """Create the armature of the hen with the bones of ``bones`` (layout.BONES)."""
    return shared.make_armature(collection, bones, RIG_NAME)


def skin_parts(rig, objects, bones):
    """Make every part follow its bone (weight 1, no blending)."""
    shared.skin_parts(rig, objects, bones)


def attach_markers(rig, markers, marker_bones, positions):
    """Parent each marker to its bone without moving it."""
    shared.attach_markers(rig, markers, marker_bones, positions)
