"""The animations of the player as actions of ``PlayerRig`` (spec 010b2, T2).
Run inside Blender. Every action keys every bone, so that none inherits the
pose of the previous one. The numbers come from player/gait.py."""
import bpy

from common import posing
from player import gait, layout, poses

KEY_STEP = 0.5  # source frames between keys; linear interpolation between them
TRUNK_BONES = ("root", "body", "head")
LIMBS = ("leg_l", "leg_r", "arm_l", "arm_r")
HANDS = ("hand_l", "hand_r")


def key_span(name):
    """(first frame, last frame) of the keys of an animation: a loop has one
    key more, the first pose again, one frame after its last frame."""
    start, end = layout.ANIMATION_FRAMES[name]
    return start, end + 1 if layout.LOOPS[name] else end


def targets(name, u, gaits):
    """The trunk (root, body, head), the legs and the arms of animation ``name``
    at ``u``: the movements come from gait.py and the gestures from poses.py.
    A gesture keeps the feet where they rest (the legs are rigid)."""
    still = {"location": gait.ZERO, "rotation": gait.ZERO}
    if name in poses.GESTURES:
        legs = {leg: gait.ZERO for leg in gait.LEGS}
        return poses.trunk_pose(name, u), legs, poses.arm_targets(name, u)
    trunk = {"root": still, **gait.pose(name, u, gaits)}
    return trunk, gait.leg_targets(name, u, gaits), gait.arm_targets(name, u, gaits)


def make_action(rig, name, gaits):
    first, last = key_span(name)
    action = bpy.data.actions.new(name)
    action.use_fake_user = True
    rig.animation_data.action = action
    steps = round((last - first) / KEY_STEP)
    for i in range(steps + 1):
        u = i / steps
        frame = first + i * KEY_STEP
        trunk, legs, arms = targets(name, u, gaits)
        for bone in TRUNK_BONES:
            posing.key(rig, bone, trunk[bone]["location"], trunk[bone]["rotation"], frame)
        for leg, (dy, dz, _share) in legs.items():
            location, rotation = posing.leg_pose(rig.pose.bones[leg], dy, dz)
            posing.key(rig, leg, location, rotation, frame)
        for arm, (dy, dz) in arms.items():
            location, rotation = posing.leg_pose(rig.pose.bones[arm], dy, dz)
            posing.key(rig, arm, location, rotation, frame)
        for hand in HANDS:
            posing.key(rig, hand, gait.ZERO, gait.ZERO, frame)
    return action


def build_actions(rig, rules_path, names=None):
    """Create the actions (all of layout.ANIMATION_FRAMES unless ``names``) and
    leave the idle assigned. Returns them by name."""
    names = list(names or layout.ANIMATION_FRAMES)
    frames = {n: layout.ANIMATION_FRAMES[n][1] - layout.ANIMATION_FRAMES[n][0] + 1 for n in gait.GAITS}
    gaits = gait.build_gaits(rules_path, frames)
    edit = bpy.context.preferences.edit
    previous = edit.keyframe_new_interpolation_type
    edit.keyframe_new_interpolation_type = "LINEAR"
    try:
        rig.animation_data_create()
        actions = {name: make_action(rig, name, gaits) for name in names}
    finally:
        edit.keyframe_new_interpolation_type = previous
    posing.assign_action(rig, actions["idle"])
    return actions
