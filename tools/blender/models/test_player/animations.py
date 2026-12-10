"""The animations of the test player (spec 008b, T8): idle, walk and run as
actions of the armature, at 24 fps, in a loop and in place. The numbers come from
gait.py; this file turns them into keyframes. Run inside Blender."""
import bpy

from common import posing
from test_player import gait, layout

KEY_STEP = 0.5  # source frames between keys; linear interpolation between them
TRUNK_BONES = ("body", "head")


def _make_action(rig, name, gaits):
    start, end = layout.ANIMATION_FRAMES[name]
    length = end + 1 - start  # the key after the last frame repeats the first
    action = bpy.data.actions.new(name)
    action.use_fake_user = True
    rig.animation_data.action = action
    steps = round(length / KEY_STEP)
    for i in range(steps + 1):
        u = i / steps
        frame = start + i * KEY_STEP
        trunk = gait.pose(name, u, gaits)
        for bone in TRUNK_BONES:
            posing.key(rig, bone, trunk[bone]["location"], trunk[bone]["rotation"], frame)
        for leg, (dy, dz, _share) in gait.leg_targets(name, u, gaits).items():
            location, rotation = posing.leg_pose(rig.pose.bones[leg], dy, dz)
            posing.key(rig, leg, location, rotation, frame)
        for arm, (dy, dz) in gait.arm_targets(name, u, gaits).items():
            location, rotation = posing.leg_pose(rig.pose.bones[arm], dy, dz)
            posing.key(rig, arm, location, rotation, frame)
    return action


def build_actions(rig, rules_path):
    """Create the three actions and leave the idle assigned. Returns them by name."""
    frames = {n: layout.ANIMATION_FRAMES[n][1] - layout.ANIMATION_FRAMES[n][0] + 1 for n in ("walk", "run")}
    gaits = gait.build_gaits(rules_path, frames)
    edit = bpy.context.preferences.edit
    previous = edit.keyframe_new_interpolation_type
    edit.keyframe_new_interpolation_type = "LINEAR"
    try:
        rig.animation_data_create()
        actions = {name: _make_action(rig, name, gaits) for name in ("walk", "run", "idle")}
    finally:
        edit.keyframe_new_interpolation_type = previous
    posing.assign_action(rig, actions["idle"])
    return actions
