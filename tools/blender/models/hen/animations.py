"""The animations of the hen (spec 007b, T16): idle, walk and eat as actions of
the armature, at 24 fps, in a loop and in place. The numbers come from
motion.py; this file turns them into keyframes. Run inside Blender."""
import bpy

from common import posing
from hen import layout, motion

KEY_STEP = 0.5  # source frames between keys; linear interpolation between them
TRUNK_BONES = ("body", "head", "tail", "wing_l", "wing_r")
ANIMATIONS = ("idle", "walk", "eat")


def _make_action(rig, name):
    start, end = layout.ANIMATION_FRAMES[name]
    length = end + 1 - start  # the key after the last frame repeats the first
    action = bpy.data.actions.new(name)
    action.use_fake_user = True
    rig.animation_data.action = action
    steps = round(length / KEY_STEP)
    for i in range(steps + 1):
        u = i / steps
        frame = start + i * KEY_STEP
        trunk = motion.pose(name, u)
        for bone in TRUNK_BONES:
            posing.key(rig, bone, trunk[bone]["location"], trunk[bone]["rotation"], frame)
        for leg, (dy, dz, _planted) in motion.leg_targets(name, u).items():
            location, rotation = posing.leg_pose(rig.pose.bones[leg], dy, dz)
            posing.key(rig, leg, location, rotation, frame)
    return action


def build_actions(rig):
    """Create the three actions and leave the idle assigned. Returns them by name."""
    edit = bpy.context.preferences.edit
    previous = edit.keyframe_new_interpolation_type
    edit.keyframe_new_interpolation_type = "LINEAR"
    try:
        rig.animation_data_create()
        actions = {name: _make_action(rig, name) for name in ANIMATIONS}
    finally:
        edit.keyframe_new_interpolation_type = previous
    posing.assign_action(rig, actions["idle"])
    return actions
