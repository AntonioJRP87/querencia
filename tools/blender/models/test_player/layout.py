"""The numbers of the test player: its marker points and its parts, in tiles (1
unit = 1 tile). Pure Python, checked by pytest before Blender builds the mesh
(spec 008b, T7; RF-30).

A person of 2 tiles (the size of the player in the game), standing with the arms
a little away from the body, looking at -Y. The origin is the centre of its base,
on the floor. The top of the hair is the highest point of the model. The
colours are provisional: the same two-tone material of the animals.
"""
from common.parts import centre, cylinder, ellipsoid

COLLECTION_NAME = "TestPlayer"
RIG_NAME = "TestPlayerRig"

# Natural colours, linear values, never pure black or white.
SKIN = (0.50, 0.30, 0.20)
HAIR = (0.06, 0.035, 0.02)
SHIRT = (0.10, 0.22, 0.45)
TROUSERS = (0.14, 0.12, 0.10)
BOOT = (0.07, 0.04, 0.025)
EYE = (0.02, 0.015, 0.012)
COAT_ALT = {
    SKIN: (0.42, 0.24, 0.16),
    HAIR: (0.04, 0.022, 0.012),
    SHIRT: (0.07, 0.16, 0.36),
    TROUSERS: (0.10, 0.085, 0.07),
    BOOT: (0.045, 0.025, 0.015),
    EYE: (0.012, 0.009, 0.007),
}

ARM_X = 0.27  # the arms hang a little away from the torso
LEG_X = 0.09

_RAW_PARTS = [
    ellipsoid("Pelvis", (0.0, 0.0, 1.05), (0.19, 0.11, 0.12), TROUSERS),
    ellipsoid("Torso", (0.0, 0.0, 1.33), (0.23, 0.12, 0.26), SHIRT),
    cylinder("Neck", (0.0, 0.0, 1.60), 0.05, 0.10, SKIN),
    ellipsoid("Head", (0.0, 0.0, 1.78), (0.10, 0.11, 0.13), SKIN),
    # The hair covers the top and the back of the head.
    ellipsoid("Hair", (0.0, 0.02, 1.85), (0.108, 0.12, 0.15), HAIR),
    ellipsoid("EyeL", (-0.04, -0.098, 1.80), (0.012, 0.012, 0.012), EYE),
    ellipsoid("EyeR", (0.04, -0.098, 1.80), (0.012, 0.012, 0.012), EYE),
    ellipsoid("Nose", (0.0, -0.11, 1.76), (0.02, 0.025, 0.025), SKIN),
    # Arms: sleeve, bare forearm and hand.
    cylinder("UpperArmL", (-ARM_X, 0.0, 1.42), 0.05, 0.30, SHIRT),
    cylinder("UpperArmR", (ARM_X, 0.0, 1.42), 0.05, 0.30, SHIRT),
    cylinder("ForearmL", (-ARM_X, 0.0, 1.12), 0.042, 0.30, SKIN),
    cylinder("ForearmR", (ARM_X, 0.0, 1.12), 0.042, 0.30, SKIN),
    ellipsoid("HandL", (-ARM_X, 0.0, 0.92), (0.04, 0.05, 0.07), SKIN),
    ellipsoid("HandR", (ARM_X, 0.0, 0.92), (0.04, 0.05, 0.07), SKIN),
    # Legs: thigh, shin and boot (the toe points to -Y).
    cylinder("ThighL", (-LEG_X, 0.0, 0.80), 0.085, 0.42, TROUSERS),
    cylinder("ThighR", (LEG_X, 0.0, 0.80), 0.085, 0.42, TROUSERS),
    cylinder("ShinL", (-LEG_X, 0.0, 0.34), 0.065, 0.52, TROUSERS),
    cylinder("ShinR", (LEG_X, 0.0, 0.34), 0.065, 0.52, TROUSERS),
    ellipsoid("FootL", (-LEG_X, -0.05, 0.05), (0.06, 0.14, 0.05), BOOT),
    ellipsoid("FootR", (LEG_X, -0.05, 0.05), (0.06, 0.14, 0.05), BOOT),
]

_RAW_MARKERS = {
    "Crown": (0.0, 0.02, 2.0),
    "Face": (0.0, -0.135, 1.78),
}

PARTS, MARKERS = centre(_RAW_PARTS, _RAW_MARKERS)
