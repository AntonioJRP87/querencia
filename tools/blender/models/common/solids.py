"""Builds the solids of a model in Blender from its parts (common/parts.py):
ellipsoids and cylinders as meshes with a material. Run inside Blender."""
import bmesh
import bpy

SPHERE_SEGMENTS = 16  # multiples of 4 keep the extremes exactly on the axes
SPHERE_RINGS = 8
CYLINDER_SEGMENTS = 12


def solid_mesh(part):
    """The mesh of one part, at its place."""
    mesh = bpy.data.meshes.new(part.name)
    builder = bmesh.new()
    if part.kind == "ellipsoid":
        bmesh.ops.create_uvsphere(
            builder, u_segments=SPHERE_SEGMENTS, v_segments=SPHERE_RINGS, radius=1.0
        )
    else:
        bmesh.ops.create_cone(
            builder, cap_ends=True, cap_tris=False, segments=CYLINDER_SEGMENTS,
            radius1=1.0, radius2=1.0, depth=2.0,
        )
    scale = part.size  # semi axes, or (radius, radius, half depth)
    for vertex in builder.verts:
        vertex.co.x = vertex.co.x * scale[0] + part.center[0]
        vertex.co.y = vertex.co.y * scale[1] + part.center[1]
        vertex.co.z = vertex.co.z * scale[2] + part.center[2]
    builder.to_mesh(mesh)
    builder.free()
    for polygon in mesh.polygons:
        polygon.use_smooth = True
    return mesh


def build_parts(collection, parts, make_material):
    """Create the mesh object of every part, with ``make_material(part)``, and
    link it to ``collection``. Returns the objects."""
    objects = []
    for part in parts:
        mesh = solid_mesh(part)
        mesh.materials.append(make_material(part))
        obj = bpy.data.objects.new(part.name, mesh)
        collection.objects.link(obj)
        objects.append(obj)
    return objects
