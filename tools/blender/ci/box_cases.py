"""The cases of ``ci/box_checks.py``: layers and animations whose render box is
checked against a full render. Pure Python (the script needs Blender; a test
checks these tables). Spec 010d T1 and spec 010f T5."""

DIRECTIONS = ("s", "ne", "w")

# The widest silhouettes and the pieces whose strands or shape leave the mesh the most.
BASE_CASES = [
    ("body-s1", ("walk", "run")),
    ("outfit-workwear-s1", ("walk",)),
    ("hair-short-s1", ("walk", "run")),
    ("tool-hoe", ("dig",)),
]

# Loose or bulky clothes, on both silhouettes, in the animations that stretch the figure the
# most: the stride, the run, lying down and the jump of the celebration.
LOOSE_OUTFITS = ("winter", "rain", "woodland", "apron")
SILHOUETTES = ("s1", "s2")
OUTFIT_ANIMATIONS = ("walk", "run", "sleep", "celebrate")


def outfit_cases():
    return [(f"outfit-{outfit}-{silhouette}", OUTFIT_ANIMATIONS) for outfit in LOOSE_OUTFITS for silhouette in SILHOUETTES]


# The hair that falls past the head (the curtain, the tail and the braid), on both silhouettes:
# the stride and the run swing it, lying down lays it on the floor.
LONG_HAIRSTYLES = ("long", "ponytail", "braid")


def hair_cases():
    return [(f"hair-{hair}-{silhouette}", OUTFIT_ANIMATIONS) for hair in LONG_HAIRSTYLES for silhouette in SILHOUETTES]


# The other seven tools, each in the gesture that uses it (the hoe is in ``BASE_CASES``): the
# long handles and the can with its spout are the ones that can leave the box.
TOOL_ANIMATIONS = {
    "spade": ("dig",),
    "watering-can": ("water",),
    "sickle": ("harvest",),
    "bucket": ("milk",),
    "shears": ("shear",),
    "brush": ("brush",),
    "basket": ("gather",),
}


def tool_cases():
    return [(f"tool-{tool}", names) for tool, names in TOOL_ANIMATIONS.items()]


CASES = BASE_CASES + outfit_cases() + hair_cases() + tool_cases()
