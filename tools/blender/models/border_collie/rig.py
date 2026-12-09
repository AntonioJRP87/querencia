"""The armature of the border collie (spec 007b, T12): bones from layout.BONES.
The helpers are shared with the hen (common/rig.py). Run inside Blender."""
from common import rig as shared

RIG_NAME = "BorderCollieRig"


def make_armature(collection, bones):
    """Create the armature of the dog with the bones of ``bones`` (layout.BONES)."""
    return shared.make_armature(collection, bones, RIG_NAME)


def skin_parts(rig, objects, bones):
    """Make every part follow its bone (weight 1, no blending)."""
    shared.skin_parts(rig, objects, bones)


def attach_markers(rig, markers, marker_bones, positions):
    """Parent each marker to its bone without moving it."""
    shared.attach_markers(rig, markers, marker_bones, positions)
