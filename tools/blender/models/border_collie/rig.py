"""The armature of the border collie (spec 007b, T12): bones from layout.BONES,
rigid skinning (each part follows one bone) and the measuring points attached to
their bones. Run inside Blender."""
import bpy

RIG_NAME = "BorderCollieRig"


def make_armature(collection, bones):
    """Create the armature with the bones of ``bones`` (layout.BONES)."""
    data = bpy.data.armatures.new(RIG_NAME)
    rig = bpy.data.objects.new(RIG_NAME, data)
    collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    edit = data.edit_bones
    for spec in bones:
        bone = edit.new(spec.name)
        bone.head, bone.tail = spec.head, spec.tail
        if spec.parent is not None:
            bone.parent = edit[spec.parent]
    bpy.ops.object.mode_set(mode="OBJECT")
    rig.select_set(False)
    return rig


def skin_parts(rig, objects, bones):
    """Make every part follow its bone (weight 1, no blending)."""
    by_name = {obj.name: obj for obj in objects}
    for spec in bones:
        for part_name in spec.parts:
            obj = by_name[part_name]
            obj.parent = rig
            group = obj.vertex_groups.new(name=spec.name)
            group.add(list(range(len(obj.data.vertices))), 1.0, "REPLACE")
            modifier = obj.modifiers.new("Armature", "ARMATURE")
            modifier.object = rig


def attach_markers(rig, markers, marker_bones, positions):
    """Parent each marker to its bone without moving it: the parent matrix of
    a bone parent (which Blender builds from the tail of the bone) is taken
    with the marker at the origin and cancelled by the parent inverse."""
    for name, empty in markers.items():
        empty.location = (0.0, 0.0, 0.0)
        empty.parent = rig
        empty.parent_type = "BONE"
        empty.parent_bone = marker_bones[name]
        bpy.context.view_layer.update()
        empty.matrix_parent_inverse = empty.matrix_world.copy().inverted()
        empty.location = positions[name]
    bpy.context.view_layer.update()
