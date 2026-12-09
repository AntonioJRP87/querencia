"""The feathers of the hen (spec 007b, T17): short, wide strands that lie
towards the tail and overlap, on the parts of layout.FUR, with a fixed seed.
The crest, the beak, the wattle and the legs have none. The work is shared with
the fur of the dog (common/fur.py). Run inside Blender."""
from common import fur as shared

FEATHER_THICKNESS = 0.012  # a feather is wider than a hair of the fur
FEATHER_CLUMP = 0.0  # feathers do not clump
FEATHER_CURL = 0.02


def add_feathers(objects, specs):
    """Add the plumage; it must run after the armature modifier."""
    shared.add_hair(
        objects, specs, radius_scale=FEATHER_THICKNESS, clump_factor=FEATHER_CLUMP,
        roughness=FEATHER_CURL, end_roughness=FEATHER_CURL,
    )
