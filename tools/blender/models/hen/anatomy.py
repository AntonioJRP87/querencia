"""The mesh of the hen (spec 007b, T15): body, neck, head with crest, beak and
wattle, wings, legs and tail as solids. The materials are provisional (the
same coat material of the dog, in the colours of layout.py) until the plumage
of T17. The numbers are in layout.py. Run inside Blender."""
from common import materials, solids
from hen import layout


def build_parts(collection, parts):
    """Create the mesh object of every part and link it to ``collection``."""
    return solids.build_parts(
        collection,
        parts,
        lambda part: materials.make_fur_material(
            part.name + "_mat", part.color, layout.COAT_ALT[part.color]
        ),
    )
