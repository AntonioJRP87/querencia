"""The numbers of the player of the game, silhouette 1: its parts, in tiles
(1 unit = 1 tile). Pure Python, checked by pytest before Blender builds the
mesh (spec 010b2, T1; RF-5, RF-6, RF-7).

A person of 2 tiles from the sole to the crown (the top of the skull, without
hair), standing with the arms a little away from the body, looking at -Y. The
origin is the centre of its base, on the floor. The head measures a seventh of
the height. The hair, the outfits and the tools are other layers: they are
built over this body.

The body is the skin and goes in greys (RF-6): the game tints it with the ramp
of the skin tone, so its tones must cover the range of luminances. The
features (eyes and mouth) have their final colour.
"""
from common.parts import centre, cylinder, ellipsoid

SILHOUETTE = "s1"
RIG_NAME = "PlayerRig"
BLEND_NAME = "player-s1.blend"
BODY_COLLECTION = "Body"
FEATURES_COLLECTION = "Features"

HEIGHT = 2.0
HEADS = 7.0

# The two greys of the skin (linear): the tint ramp goes from black to white,
# so the tones of the body reach both ends. The grain and the patches of the
# material darken them further.
SKIN_LIGHT = (0.90, 0.90, 0.90)
SKIN_DARK = (0.03, 0.03, 0.03)
GREY_RANGE_MIN = 0.8  # the least luminance range of the two tones

# The final colours of the features (natural, never pure black or white).
EYE = (0.015, 0.012, 0.010)
MOUTH = (0.30, 0.07, 0.06)
FEATURE_ALT = {EYE: (0.008, 0.006, 0.005), MOUTH: (0.22, 0.05, 0.045)}

ARM_X = 0.25
LEG_X = 0.095
HEAD_HEIGHT = HEIGHT / HEADS

_BODY = [
    ellipsoid("Pelvis", (0.0, 0.0, 1.10), (0.18, 0.11, 0.13), SKIN_LIGHT),
    ellipsoid("Torso", (0.0, 0.0, 1.38), (0.20, 0.115, 0.27), SKIN_LIGHT),
    cylinder("Neck", (0.0, 0.0, 1.70), 0.055, 0.12, SKIN_LIGHT),
    # The head goes from the chin (HEIGHT - HEAD_HEIGHT) to the crown (HEIGHT).
    ellipsoid("Head", (0.0, 0.0, HEIGHT - HEAD_HEIGHT / 2), (0.105, 0.12, HEAD_HEIGHT / 2), SKIN_LIGHT),
    cylinder("UpperArmL", (-ARM_X, 0.0, 1.42), 0.045, 0.30, SKIN_LIGHT),
    cylinder("UpperArmR", (ARM_X, 0.0, 1.42), 0.045, 0.30, SKIN_LIGHT),
    cylinder("ForearmL", (-ARM_X, 0.0, 1.12), 0.038, 0.30, SKIN_LIGHT),
    cylinder("ForearmR", (ARM_X, 0.0, 1.12), 0.038, 0.30, SKIN_LIGHT),
    ellipsoid("HandL", (-ARM_X, 0.0, 0.92), (0.035, 0.045, 0.065), SKIN_LIGHT),
    ellipsoid("HandR", (ARM_X, 0.0, 0.92), (0.035, 0.045, 0.065), SKIN_LIGHT),
    cylinder("ThighL", (-LEG_X, 0.0, 0.82), 0.08, 0.42, SKIN_LIGHT),
    cylinder("ThighR", (LEG_X, 0.0, 0.82), 0.08, 0.42, SKIN_LIGHT),
    cylinder("ShinL", (-LEG_X, 0.0, 0.34), 0.06, 0.52, SKIN_LIGHT),
    cylinder("ShinR", (LEG_X, 0.0, 0.34), 0.06, 0.52, SKIN_LIGHT),
    ellipsoid("FootL", (-LEG_X, -0.05, 0.05), (0.055, 0.13, 0.05), SKIN_LIGHT),
    ellipsoid("FootR", (LEG_X, -0.05, 0.05), (0.055, 0.13, 0.05), SKIN_LIGHT),
]

# On the face, a little inside the head so that they stick out only a bit.
_FEATURES = [
    ellipsoid("EyeL", (-0.04, -0.105, 1.88), (0.012, 0.012, 0.012), EYE),
    ellipsoid("EyeR", (0.04, -0.105, 1.88), (0.012, 0.012, 0.012), EYE),
    ellipsoid("Mouth", (0.0, -0.105, 1.79), (0.03, 0.008, 0.008), MOUTH),
]

_RAW_MARKERS = {
    "Crown": (0.0, 0.0, HEIGHT),
    "Chin": (0.0, 0.0, HEIGHT - HEAD_HEIGHT),
}

_ALL, MARKERS = centre(_BODY + _FEATURES, _RAW_MARKERS)
_FEATURE_NAMES = {part.name for part in _FEATURES}
BODY_PARTS = [part for part in _ALL if part.name not in _FEATURE_NAMES]
FEATURE_PARTS = [part for part in _ALL if part.name in _FEATURE_NAMES]
PARTS = BODY_PARTS + FEATURE_PARTS
