"""The mesh of the border collie (spec 007b, T11): body, head, ears, legs and
tail as plain solids with provisional flat colours. The numbers are in
layout.py. Run inside Blender."""
import bmesh
import bpy

SPHERE_SEGMENTS = 16  # multiples of 4 keep the extremes exactly on the axes
SPHERE_RINGS = 8
CYLINDER_SEGMENTS = 12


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


def _solid(part):
    mesh = bpy.data.meshes.new(part.name)
    builder = bmesh.new()
    if part.kind == "ellipsoid":
        bmesh.ops.create_uvsphere(
            builder, u_segments=SPHERE_SEGMENTS, v_segments=SPHERE_RINGS, radius=1.0
        )
        scale = part.size
    else:
        bmesh.ops.create_cone(
            builder, cap_ends=True, cap_tris=False, segments=CYLINDER_SEGMENTS,
            radius1=1.0, radius2=1.0, depth=2.0,
        )
        scale = part.size  # (radius, radius, half depth)
    for vertex in builder.verts:
        vertex.co.x = vertex.co.x * scale[0] + part.center[0]
        vertex.co.y = vertex.co.y * scale[1] + part.center[1]
        vertex.co.z = vertex.co.z * scale[2] + part.center[2]
    builder.to_mesh(mesh)
    builder.free()
    for polygon in mesh.polygons:
        polygon.use_smooth = True
    return mesh


def build_parts(collection, parts):
    """Create the mesh object of every part and link it to ``collection``."""
    objects = []
    for part in parts:
        mesh = _solid(part)
        mesh.materials.append(make_material(part.name + "_mat", part.color))
        obj = bpy.data.objects.new(part.name, mesh)
        collection.objects.link(obj)
        objects.append(obj)
    return objects
