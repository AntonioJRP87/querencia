"""The animations of the border collie (spec 007b, T12): idle, walk and run as
actions of the armature, at 24 fps, in a loop and in place. The numbers come
from gait.py; this file turns them into keyframes. Run inside Blender."""
import math

import bpy
from mathutils import Euler, Vector

from border_collie import gait, layout

KEY_STEP = 0.5  # source frames between keys; linear interpolation between them
TRUNK_BONES = ("body", "head", "tail")


def _leg_pose(pose_bone, dy, dz):
    """Location and rotation of a leg bone that put its foot ``dy`` along the
    body and ``dz`` up from where it rests. The leg swings from the hip by the
    angle that gives that travel (the sign is the one that moves the foot the
    right way) and the location only corrects what the swing does not give:
    the foot rises as the leg turns and the hip goes down to keep it at ``dz``."""
    bone = pose_bone.bone
    basis = bone.matrix_local.to_3x3()
    along = Vector((0.0, bone.length, 0.0))
    rest_foot = basis @ along
    angle = math.asin(max(-1.0, min(1.0, dy / bone.length)))
    turned = basis @ (Euler((angle, 0.0, 0.0)).to_matrix() @ along)
    if (turned - rest_foot).y * dy < 0:
        angle = -angle
        turned = basis @ (Euler((angle, 0.0, 0.0)).to_matrix() @ along)
    delta = Vector((0.0, dy, dz)) - (turned - rest_foot)
    return tuple(basis.inverted() @ delta), (angle, 0.0, 0.0)


def assign_action(rig, action):
    """Assign an action to the armature, picking its slot when Blender did not."""
    rig.animation_data.action = action
    if getattr(rig.animation_data, "action_slot", None) is None and getattr(action, "slots", None):
        rig.animation_data.action_slot = action.slots[0]


def _key(rig, name, location, rotation, frame):
    pose_bone = rig.pose.bones[name]
    pose_bone.rotation_mode = "XYZ"
    pose_bone.location = location
    pose_bone.rotation_euler = rotation
    pose_bone.keyframe_insert("location", frame=frame, group=name)
    pose_bone.keyframe_insert("rotation_euler", frame=frame, group=name)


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
        legs = gait.leg_targets(name, u, gaits)
        for bone in TRUNK_BONES:
            _key(rig, bone, trunk[bone]["location"], trunk[bone]["rotation"], frame)
        for leg, (dy, dz, _share) in legs.items():
            location, rotation = _leg_pose(rig.pose.bones[leg], dy, dz)
            _key(rig, leg, location, rotation, frame)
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
    assign_action(rig, actions["idle"])
    return actions
