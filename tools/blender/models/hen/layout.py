"""The numbers of the hen: its marker points and its parts, in tiles (1 unit =
1 tile). Pure Python, checked by pytest before Blender builds the mesh (spec
007b, T15; RF-2, RF-4, RF-9).

The hen looks at -Y. The origin is the centre of its base, on the floor. Standing,
with the crest, it is 0.5 tiles high (25 % of the player). The crest is the
highest point of the model.
"""
from common.parts import centre, cylinder, ellipsoid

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
