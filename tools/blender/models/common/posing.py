"""Keyframe helpers shared by the animations of the models (spec 007b, T12
and T16). Run inside Blender."""
import math

from mathutils import Euler, Vector


def leg_pose(pose_bone, dy, dz):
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


def key(rig, name, location, rotation, frame):
    pose_bone = rig.pose.bones[name]
    pose_bone.rotation_mode = "XYZ"
    pose_bone.location = location
    pose_bone.rotation_euler = rotation
    pose_bone.keyframe_insert("location", frame=frame, group=name)
    pose_bone.keyframe_insert("rotation_euler", frame=frame, group=name)
