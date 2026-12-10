"""The mesh of the test player (spec 008b, T7): head, trunk, arms and legs as
solids. The materials are provisional (the same two-tone material of the
animals, in the colours of layout.py). The numbers are in layout.py. Run
inside Blender."""
from common import materials, solids
from test_player import layout

# Cloth and skin have no hair to give them texture, and the denoiser removes a
# fine grain: a coarser grain with more contrast and a relief (spec 008b, T8).
GRAIN_SCALE = 10.0  # per tile
GRAIN_STRENGTH = 0.7
RELIEF = 0.5


def build_parts(collection, parts):
    """Create the mesh object of every part and link it to ``collection``."""
    return solids.build_parts(
        collection,
        parts,
        lambda part: materials.make_fur_material(
            part.name + "_mat",
            part.color,
            layout.COAT_ALT[part.color],
            grain_scale=GRAIN_SCALE,
            grain_strength=GRAIN_STRENGTH,
            bump=RELIEF,
        ),
    )
