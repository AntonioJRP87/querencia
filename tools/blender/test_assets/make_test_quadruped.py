"""Builds the test model of the sprite export: a simple quadruped.

Run it with Blender (the CI job does):

    blender -b --python test_assets/make_test_quadruped.py

It writes ``test-quadruped.blend`` next to this script. That file is generated
and never committed.

The model follows the contract of the artists (see LEEME.md):
- 1 unit = 1 tile; the origin is the centre of the base, on the floor;
- the front looks at -Y (the head, with an orange snout, is at -Y);
- the bounding box is centred on X and Y, and the legs touch Z = 0;
- ``idle`` and ``walk`` are loops that stay in place (the root bone and the
  object origin never move).
"""
import math
import os

import bmesh
import bpy

COLLECTION_NAME = "Quadruped"
ARMATURE_NAME = "QuadrupedRig"
OUTPUT_NAME = "test-quadruped.blend"
SOURCE_FPS = 24
# Short on purpose: every frame costs about 25 s of CI time (the shadow pass).
ACTIONS = {"idle": (1, 2), "walk": (1, 4)}

HALF_LENGTH = 0.75  # the snout and the tail end at -Y and +Y of this size
BODY_COLOR = (0.55, 0.38, 0.22)
HEAD_COLOR = (0.85, 0.80, 0.70)
SNOUT_COLOR = (0.95, 0.45, 0.10)
LEG_COLOR = (0.30, 0.20, 0.12)
EYE_COLOR = (0.02, 0.02, 0.02)

LEG_X = 0.14
LEG_Y = 0.22
LEG_HEIGHT = 0.30
LEG_BONES = {
    "leg_fl": (-LEG_X, -LEG_Y),
    "leg_fr": (LEG_X, -LEG_Y),
    "leg_bl": (-LEG_X, LEG_Y),
    "leg_br": (LEG_X, LEG_Y),
}


def make_material(name, color):
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    nodes = material.node_tree.nodes
    shader = next((n for n in nodes if n.type == "BSDF_PRINCIPLED"), None)
    if shader is None:
        shader = nodes.new("ShaderNodeBsdfPrincipled")
    shader.inputs["Base Color"].default_value = (*color, 1.0)
    material.diffuse_color = (*color, 1.0)
    return material


def make_box(collection, name, center, size, color, bone):
    """A box mesh object, skinned to one bone of the armature."""
    mesh = bpy.data.meshes.new(name)
    builder = bmesh.new()
    bmesh.ops.create_cube(builder, size=1.0)
    for vertex in builder.verts:
        vertex.co.x = vertex.co.x * size[0] + center[0]
        vertex.co.y = vertex.co.y * size[1] + center[1]
        vertex.co.z = vertex.co.z * size[2] + center[2]
    builder.to_mesh(mesh)
    builder.free()
    mesh.materials.append(make_material(name + "_mat", color))
    obj = bpy.data.objects.new(name, mesh)
    collection.objects.link(obj)
    group = obj.vertex_groups.new(name=bone)
    group.add(list(range(len(mesh.vertices))), 1.0, "REPLACE")
    return obj


def make_armature(collection):
    data = bpy.data.armatures.new(ARMATURE_NAME)
    rig = bpy.data.objects.new(ARMATURE_NAME, data)
    collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    edit = data.edit_bones

    def bone(name, head, tail, parent=None):
        item = edit.new(name)
        item.head, item.tail = head, tail
        if parent is not None:
            item.parent = edit[parent]
        return item

    bone("root", (0, 0, 0), (0, 0, 0.1))
    bone("body", (0, 0, 0.30), (0, 0, 0.60), "root")
    bone("head", (0, -0.30, 0.60), (0, -0.45, 0.60), "body")
    for name, (x, y) in LEG_BONES.items():
        bone(name, (x, y, LEG_HEIGHT), (x, y, 0.0), "root")
    bpy.ops.object.mode_set(mode="OBJECT")
    return rig


def build_geometry(collection, rig):
    objects = [
        make_box(collection, "Body", (0, 0, 0.45), (0.40, 0.70, 0.30), BODY_COLOR, "body"),
        make_box(collection, "Head", (0, -0.45, 0.62), (0.26, 0.26, 0.26), HEAD_COLOR, "head"),
        # The snout and the tail close the length of the model so that its
        # bounding box is centred on Y.
        make_box(collection, "Snout", (0, -0.625, 0.58), (0.14, 0.25, 0.12), SNOUT_COLOR, "head"),
        make_box(collection, "EyeL", (-0.08, -0.585, 0.68), (0.04, 0.03, 0.04), EYE_COLOR, "head"),
        make_box(collection, "EyeR", (0.08, -0.585, 0.68), (0.04, 0.03, 0.04), EYE_COLOR, "head"),
        make_box(collection, "Tail", (0, 0.62, 0.52), (0.08, 0.26, 0.08), BODY_COLOR, "body"),
    ]
    for name, (x, y) in LEG_BONES.items():
        objects.append(
            make_box(collection, name.replace("leg_", "Leg_"), (x, y, LEG_HEIGHT / 2),
                     (0.10, 0.10, LEG_HEIGHT), LEG_COLOR, name)
        )
    for obj in objects:
        obj.parent = rig
        modifier = obj.modifiers.new("Armature", "ARMATURE")
        modifier.object = rig
    return objects


def key(rig, bone_name, path, frame, index, value):
    pose_bone = rig.pose.bones[bone_name]
    getattr(pose_bone, path)[index] = value
    pose_bone.keyframe_insert(data_path=path, index=index, frame=frame, group=bone_name)


def new_action(rig, name):
    action = bpy.data.actions.new(name)
    action.use_fake_user = True
    rig.animation_data.action = action
    for pose_bone in rig.pose.bones:
        pose_bone.rotation_mode = "XYZ"
        pose_bone.location = (0, 0, 0)
        pose_bone.rotation_euler = (0, 0, 0)
    return action


def make_idle(rig):
    """The body breathes: a small bob that repeats at the end of the range."""
    action = new_action(rig, "idle")
    start, end = ACTIONS["idle"]
    for frame, lift in ((start, 0.0), (start + (end - start + 1) // 2, 0.02), (end + 1, 0.0)):
        key(rig, "body", "location", frame, 2, lift)
        key(rig, "head", "rotation_euler", frame, 0, math.radians(3) * (lift / 0.02))
    return action


def make_walk(rig):
    """Diagonal pairs of legs swing in opposite phase; nothing moves the root."""
    action = new_action(rig, "walk")
    start, end = ACTIONS["walk"]
    middle = start + (end - start + 1) // 2
    swing = math.radians(28)
    for frame, sign in ((start, 1), (middle, -1), (end + 1, 1)):
        for name in LEG_BONES:
            diagonal = 1 if name in ("leg_fl", "leg_br") else -1
            key(rig, name, "rotation_euler", frame, 0, swing * sign * diagonal)
        key(rig, "body", "location", frame, 2, 0.015 if sign == 1 else 0.0)
    return action


def build_model(scene):
    """Build the quadruped in ``scene`` and return its collection and rig."""
    scene.render.fps = SOURCE_FPS
    scene.frame_start, scene.frame_end = 1, 48

    collection = bpy.data.collections.new(COLLECTION_NAME)
    scene.collection.children.link(collection)
    rig = make_armature(collection)
    build_geometry(collection, rig)

    rig.animation_data_create()
    make_walk(rig)
    idle = make_idle(rig)
    rig.animation_data.action = idle
    scene.frame_set(1)
    return collection, rig


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    build_model(bpy.context.scene)
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), OUTPUT_NAME)
    bpy.ops.wm.save_as_mainfile(filepath=path)
    print(f"Modelo de prueba guardado en {path}")


if __name__ == "__main__":
    main()
