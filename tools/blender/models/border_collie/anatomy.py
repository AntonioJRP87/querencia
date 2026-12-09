"""The mesh of the border collie (spec 007b, T11): body, head, ears, legs and
tail as solids with a procedural coat material (materials.py). The numbers are in
layout.py. Run inside Blender."""
from border_collie import layout
from common import materials, solids


def build_parts(collection, parts):
    """Create the mesh object of every part and link it to ``collection``."""
    return solids.build_parts(
        collection,
        parts,
        lambda part: materials.make_fur_material(
            part.name + "_mat", part.color, layout.COAT_ALT[part.color]
        ),
    )
