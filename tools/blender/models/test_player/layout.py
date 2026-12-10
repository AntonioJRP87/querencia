"""The numbers of the test player: its marker points and its parts, in tiles (1
unit = 1 tile). Pure Python, checked by pytest before Blender builds the mesh
(spec 008b, T7; RF-30).

A person of 2 tiles (the size of the player in the game), standing with the arms
a little away from the body, looking at -Y. The origin is the centre of its base,
on the floor. The top of the hair is the highest point of the model. The
colours are provisional: the same two-tone material of the animals.
"""
from common.parts import BoneSpec, centre, cylinder, ellipsoid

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


# ---- skeleton and animations (T8) --------------------------------------------------------

# The idle is 1 s: a 1024 px frame takes 12 s to render, so 12 frames of idle instead of 24
# save 16 minutes of a job that already takes about an hour.
ANIMATION_FRAMES = {"idle": (1, 24), "walk": (1, 24), "run": (1, 16)}
DURATION_SECONDS = {"idle": 1.0, "walk": 1.0, "run": 0.67}


def _bones() -> list[BoneSpec]:
    """The body and the head are horizontal bones that point to +Y (the player
    looks at -Y), so that a positive turn about X leans forward. Each leg and
    each arm is a vertical bone from the hip or the shoulder to the sole or the
    hand: it swings from there, rigid."""
    part = {p.name: p for p in PARTS}
    pelvis, torso, neck = part["Pelvis"], part["Torso"], part["Neck"]
    waist = (0.0, 0.0, pelvis.center[2])
    base = (0.0, 0.0, neck.center[2] - neck.size[2])
    bones = [
        BoneSpec("root", (0.0, 0.0, 0.0), (0.0, 0.0, 0.1), None, ()),
        BoneSpec("body", waist, (0.0, 0.2, waist[2]), "root", ("Pelvis", "Torso")),
        BoneSpec(
            "head", base, (0.0, 0.1, base[2]), "body",
            ("Neck", "Head", "Hair", "EyeL", "EyeR", "Nose"),
        ),
    ]
    for side, suffix in (("l", "L"), ("r", "R")):
        arm_top = part[f"UpperArm{suffix}"]
        hand = part[f"Hand{suffix}"]
        x = arm_top.center[0]
        bones.append(
            BoneSpec(
                f"arm_{side}",
                (x, 0.0, arm_top.center[2] + arm_top.size[2]),
                (x, 0.0, hand.center[2] - hand.size[2]),
                "body",
                (f"UpperArm{suffix}", f"Forearm{suffix}", f"Hand{suffix}"),
            )
        )
    for side, suffix in (("l", "L"), ("r", "R")):
        thigh = part[f"Thigh{suffix}"]
        x = thigh.center[0]
        bones.append(
            BoneSpec(
                f"leg_{side}",
                (x, 0.0, thigh.center[2] + thigh.size[2]),
                (x, 0.0, 0.0),
                "root",
                (f"Thigh{suffix}", f"Shin{suffix}", f"Foot{suffix}"),
            )
        )
    return bones


BONES = _bones()

MARKER_BONES = {"Crown": "head", "Face": "head"}
