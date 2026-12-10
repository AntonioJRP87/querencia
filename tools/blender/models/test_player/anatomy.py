"""The mesh of the test player (spec 008b, T7): head, trunk, arms and legs as
solids. The materials are provisional (the same two-tone material of the
animals, in the colours of layout.py). The numbers are in layout.py. Run
inside Blender."""
from common import materials, solids
from test_player import layout


def build_parts(collection, parts):
    """Create the mesh object of every part and link it to ``collection``."""
    return solids.build_parts(
        collection,
        parts,
        lambda part: materials.make_fur_material(
            part.name + "_mat", part.color, layout.COAT_ALT[part.color]
        ),
    )
