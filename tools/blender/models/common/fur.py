"""Hair strands grown on the parts of a model (spec 007b, T13 and T17): the fur
of the dog and the feathers of the hen. A fixed seed per part makes two
generations give the same strands. The strands lie along the body and are
short: they give the silhouette the edge of the hair itself instead of a
black line. Run inside Blender."""
import math

import bpy

# A strand is as long as four times its starting speed (Blender's "hair length"
# is only the normal factor times four), so the speeds are the lengths over 4.
LENGTH_PER_SPEED = 4.0
NORMAL_SHARE = 0.4  # of the length the strand goes out of the surface...
LIE_SHARE = 0.6  # ...and the rest it lies along the coat


def _set(settings, name, value):
    """Set a property of the particle settings; a name this version of Blender
    does not have is reported in the log instead of stopping the generation."""
    if hasattr(settings, name):
        setattr(settings, name, value)
    else:
        print(f"PELO: la propiedad {name} no existe en esta versión de Blender")


def add_hair(objects, specs, *, radius_scale=0.004, clump_factor=0.25, roughness=0.04, end_roughness=0.05):
    """Add a hair particle system to every part named in ``specs``. It must run
    after the armature modifier, so that the hair follows the deformed mesh.
    The thickness of the strand, how much they clump and how much they curl
    change from fur to feathers."""
    by_name = {obj.name: obj for obj in objects}
    for spec in specs:
        obj = by_name[spec.part]
        modifier = obj.modifiers.new("Fur", "PARTICLE_SYSTEM")
        system = modifier.particle_system
        system.seed = spec.seed
        settings = bpy.data.particles.new(spec.part + "_fur")
        system.settings = settings
        settings.type = "HAIR"
        settings.count = spec.count
        size = math.sqrt(sum(c * c for c in spec.align))
        lie = tuple(c / size * LIE_SHARE * spec.length / LENGTH_PER_SPEED for c in spec.align)
        _set(settings, "emit_from", "FACE")
        _set(settings, "distribution", "RAND")
        _set(settings, "normal_factor", NORMAL_SHARE * spec.length / LENGTH_PER_SPEED)
        _set(settings, "object_align_factor", lie)
        _set(settings, "factor_random", 0.2 * spec.length / LENGTH_PER_SPEED)
        _set(settings, "child_type", "INTERPOLATED")
        _set(settings, "rendered_child_count", spec.children)
        _set(settings, "child_radius", 0.05)
        _set(settings, "clump_factor", clump_factor)
        _set(settings, "roughness_1", roughness)
        _set(settings, "roughness_endpoint", end_roughness)
        _set(settings, "render_step", 2)
        _set(settings, "display_step", 1)
        _set(settings, "radius_scale", radius_scale)
        _set(settings, "material", 1)
