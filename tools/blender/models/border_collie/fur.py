"""The fur of the border collie (spec 007b, T13): hair strands grown on the
parts of layout.FUR, with a fixed seed so that two generations give the same
strands. The strands lie towards the tail (the coat of a dog) and are short:
they give the silhouette the edge of the hair itself instead of a black line.
Run inside Blender."""
import bpy


def _set(settings, name, value):
    """Set a property of the particle settings; a name this version of Blender
    does not have is reported in the log instead of stopping the generation."""
    if hasattr(settings, name):
        setattr(settings, name, value)
    else:
        print(f"PELO: la propiedad {name} no existe en esta versión de Blender")


def add_fur(objects, specs):
    """Add a hair particle system to every part named in ``specs``. It must run
    after the armature modifier, so that the hair follows the deformed mesh."""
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
        settings.hair_length = spec.length
        _set(settings, "emit_from", "FACE")
        _set(settings, "distribution", "RAND")
        _set(settings, "normal_factor", 0.25)
        _set(settings, "object_align_factor", spec.align)
        _set(settings, "factor_random", 0.02)
        _set(settings, "child_type", "INTERPOLATED")
        _set(settings, "rendered_child_count", spec.children)
        _set(settings, "child_nbr", min(spec.children, 2))
        _set(settings, "child_radius", 0.05)
        _set(settings, "clump_factor", 0.25)
        _set(settings, "roughness_1", 0.04)
        _set(settings, "roughness_endpoint", 0.05)
        _set(settings, "render_step", 2)
        _set(settings, "display_step", 1)
        _set(settings, "radius_scale", 0.004)
        _set(settings, "material", 1)
