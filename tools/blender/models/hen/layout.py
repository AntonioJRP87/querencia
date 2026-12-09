"""The numbers of the hen: its marker points and its parts, in tiles (1 unit =
1 tile). Pure Python, checked by pytest before Blender builds the mesh (spec
007b, T15; RF-2, RF-4, RF-9).

The hen looks at -Y. The origin is the centre of its base, on the floor. Standing,
with the crest, it is 0.5 tiles high (25 % of the player). The crest is the
highest point of the model.
"""
from common.parts import BoneSpec, FurSpec, centre, cylinder, ellipsoid

COLLECTION_NAME = "Hen"
RIG_NAME = "HenRig"

# One natural colour for the plumage (a reddish brown), and its own colours for
# the crest and the wattle, the beak and the legs. Linear values, never pure.
PLUMAGE = (0.28, 0.10, 0.04)
RED = (0.45, 0.02, 0.02)
BEAK = (0.75, 0.45, 0.08)
LEG = (0.62, 0.42, 0.12)
COAT_ALT = {
    PLUMAGE: (0.20, 0.07, 0.03),
    RED: (0.33, 0.015, 0.015),
    BEAK: (0.58, 0.33, 0.06),
    LEG: (0.46, 0.30, 0.08),
}

_RAW_PARTS = [
    ellipsoid("Body", (0.0, 0.0, 0.27), (0.12, 0.17, 0.13), PLUMAGE),
    ellipsoid("Neck", (0.0, -0.13, 0.36), (0.045, 0.05, 0.08), PLUMAGE),
    ellipsoid("Head", (0.0, -0.16, 0.43), (0.04, 0.045, 0.04), PLUMAGE),
    ellipsoid("Crest", (0.0, -0.16, 0.465), (0.012, 0.035, 0.035), RED),
    ellipsoid("Beak", (0.0, -0.21, 0.425), (0.012, 0.025, 0.012), BEAK),
    ellipsoid("Wattle", (0.0, -0.19, 0.395), (0.01, 0.012, 0.02), RED),
    ellipsoid("WingL", (-0.115, 0.02, 0.28), (0.025, 0.11, 0.08), PLUMAGE),
    ellipsoid("WingR", (0.115, 0.02, 0.28), (0.025, 0.11, 0.08), PLUMAGE),
    # The legs go up into the body.
    cylinder("LegL", (-0.05, 0.0, 0.10), 0.014, 0.20, LEG),
    cylinder("LegR", (0.05, 0.0, 0.10), 0.014, 0.20, LEG),
    ellipsoid("Tail", (0.0, 0.20, 0.35), (0.03, 0.06, 0.11), PLUMAGE),
]

_RAW_MARKERS = {
    "Crest": (0.0, -0.16, 0.50),
    "Beak": (0.0, -0.235, 0.425),
}

PARTS, MARKERS = centre(_RAW_PARTS, _RAW_MARKERS)


# ---- skeleton and animations (T16) --------------------------------------------------------

ANIMATION_FRAMES = {"idle": (1, 48), "walk": (1, 19), "eat": (1, 24)}
DURATION_SECONDS = {"idle": 2.0, "walk": 0.8, "eat": 1.0}


def _bones() -> list[BoneSpec]:
    """Body, head and tail bones point to +Y (the hen looks at -Y), so that a
    positive turn about X is a nose-down pitch. The body turns about its
    centre; the head about the base of the neck."""
    part = {p.name: p for p in PARTS}
    body, neck, tail = part["Body"], part["Neck"], part["Tail"]
    pivot = (0.0, neck.center[1] + 0.02, neck.center[2] - neck.size[2] * 0.6)
    bones = [
        BoneSpec("root", (0.0, 0.0, 0.0), (0.0, 0.0, 0.1), None, ()),
        BoneSpec(
            "body",
            body.center,
            (0.0, body.center[1] + 0.15, body.center[2]),
            "root",
            ("Body",),
        ),
        BoneSpec(
            "head",
            pivot,
            (0.0, pivot[1] + 0.08, pivot[2]),
            "body",
            ("Neck", "Head", "Crest", "Beak", "Wattle"),
        ),
        BoneSpec(
            "tail",
            (0.0, tail.center[1] - tail.size[1], tail.center[2] - tail.size[2] * 0.6),
            (0.0, tail.center[1] + tail.size[1], tail.center[2] - tail.size[2] * 0.6),
            "body",
            ("Tail",),
        ),
    ]
    for bone, name in (("wing_l", "WingL"), ("wing_r", "WingR")):
        wing = part[name]
        x, y, z = wing.center
        bones.append(
            BoneSpec(bone, (x, y - wing.size[1], z), (x, y + wing.size[1], z), "body", (name,))
        )
    for bone, name in (("leg_l", "LegL"), ("leg_r", "LegR")):
        leg = part[name]
        x, y, z = leg.center
        bones.append(BoneSpec(bone, (x, y, z + leg.size[2]), (x, y, z - leg.size[2]), "root", (name,)))
    return bones


BONES = _bones()

MARKER_BONES = {"Crest": "head", "Beak": "head"}


# ---- plumage (T17) ------------------------------------------------------------------------

# Feathers: parents, children per parent, length in tiles, the direction they lie
# (+ Y is towards the tail) and the fixed seed. The crest, beak, wattle and legs have none.
FUR = [
    FurSpec("Body", 1100, 2, 0.055, (0.0, 0.8, -0.2), 1201),
    FurSpec("Neck", 250, 2, 0.040, (0.0, 0.3, -0.7), 1202),
    FurSpec("Head", 120, 1, 0.020, (0.0, 0.8, 0.0), 1203),
    FurSpec("WingL", 300, 2, 0.050, (0.0, 0.9, -0.1), 1204),
    FurSpec("WingR", 300, 2, 0.050, (0.0, 0.9, -0.1), 1205),
    FurSpec("Tail", 300, 2, 0.090, (0.0, 0.7, -0.5), 1206),
]
