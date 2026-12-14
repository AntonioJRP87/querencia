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
from dataclasses import replace

from common.parts import BoneSpec, FurSpec, Part, centre, cylinder, ellipsoid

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


# ---- skeleton and animations (T2) --------------------------------------------------------

# Source frames at 24 fps, from the catalog (assets/data/player_catalog.json): a loop lasts
# seconds x 24 frames; an animation that plays once, one frame more (its last frame is its
# last pose). Only the animations the pilot and the legs of the game need are here; the
# others come with the catalog.
ANIMATION_FRAMES = {
    "idle": (1, 24),
    "walk": (1, 24),
    "run": (1, 16),
    "walk-tired": (1, 32),
    "dig": (1, 25),
}
DURATION_SECONDS = {"idle": 1.0, "walk": 1.0, "run": 0.67, "walk-tired": 1.33, "dig": 1.0}
LOOPS = {"idle": True, "walk": True, "run": True, "walk-tired": True, "dig": False}


def _bones() -> list[BoneSpec]:
    """The body and the head are horizontal bones that point to +Y (the player
    looks at -Y), so that a positive turn about X leans forward. Each leg and
    each arm is a vertical bone from the hip or the shoulder to the sole or the
    wrist: it swings from there, rigid. The hands are child bones of the arms
    (the tools go to ``hand_r``)."""
    part = {p.name: p for p in PARTS}
    pelvis, neck = part["Pelvis"], part["Neck"]
    waist = (0.0, 0.0, pelvis.center[2])
    base = (0.0, 0.0, neck.center[2] - neck.size[2])
    bones = [
        BoneSpec("root", (0.0, 0.0, 0.0), (0.0, 0.0, 0.1), None, ()),
        BoneSpec("body", waist, (0.0, 0.2, waist[2]), "root", ("Pelvis", "Torso")),
        BoneSpec("head", base, (0.0, 0.1, base[2]), "body", ("Neck", "Head", "EyeL", "EyeR", "Mouth")),
    ]
    for side, suffix in (("l", "L"), ("r", "R")):
        top = part[f"UpperArm{suffix}"]
        hand = part[f"Hand{suffix}"]
        x = top.center[0]
        wrist = hand.center[2] + hand.size[2]
        bones.append(
            BoneSpec(
                f"arm_{side}", (x, 0.0, top.center[2] + top.size[2]), (x, 0.0, wrist), "body",
                (f"UpperArm{suffix}", f"Forearm{suffix}"),
            )
        )
        bones.append(
            BoneSpec(f"hand_{side}", (x, 0.0, wrist), (x, 0.0, hand.center[2] - hand.size[2]), f"arm_{side}", (f"Hand{suffix}",))
        )
    for side, suffix in (("l", "L"), ("r", "R")):
        thigh = part[f"Thigh{suffix}"]
        x = thigh.center[0]
        bones.append(
            BoneSpec(
                f"leg_{side}", (x, 0.0, thigh.center[2] + thigh.size[2]), (x, 0.0, 0.0), "root",
                (f"Thigh{suffix}", f"Shin{suffix}", f"Foot{suffix}"),
            )
        )
    return bones


BONES = _bones()
MARKER_BONES = {"Crown": "head", "Chin": "head"}


# ---- the pilot layers over the body (T3) ---------------------------------------------------

# The raw coordinates of the body shifted by ``centre``: the layers are written over the raw
# body and moved by the same amount, so that they fit it.
SHIFT = tuple(a - b for a, b in zip(_ALL[0].center, _BODY[0].center))
_RAW_BODY = {part.name: part for part in _BODY}


def _moved(part: Part) -> Part:
    return replace(part, center=tuple(round(c + d, 9) for c, d in zip(part.center, SHIFT)))


def _over(body_part: str, name: str, color, margin: float, lift: float = 0.0) -> Part:
    """A piece of cloth that wraps a part of the body, ``margin`` tiles thicker
    (``lift`` raises it, so that a sole does not go under the floor)."""
    raw = _RAW_BODY[body_part]
    center = (raw.center[0], raw.center[1], raw.center[2] + lift)
    return _moved(Part(name, raw.kind, center, tuple(s + margin for s in raw.size), color))


# The outfits and the tool keep their final colour (linear values, never pure black or white);
# the game does not tint them. The skin and the hair are the grey layers.
SHIRT = (0.10, 0.22, 0.45)
TROUSERS = (0.14, 0.12, 0.10)
BOOT = (0.07, 0.04, 0.025)
WOOD = (0.22, 0.11, 0.045)
IRON = (0.30, 0.31, 0.33)
CLOTH_ALT = {
    SHIRT: (0.07, 0.16, 0.36),
    TROUSERS: (0.10, 0.085, 0.07),
    BOOT: (0.045, 0.025, 0.015),
    WOOD: (0.15, 0.07, 0.03),
    IRON: (0.20, 0.21, 0.23),
}

OUTFIT_COLLECTION = "Outfit_workwear"
HAIR_COLLECTION = "Hair_short"
TOOL_COLLECTION = "Tool_hoe"
CLOTH_MARGIN = 0.014

# Work clothes: shirt with short sleeves, trousers and boots.
OUTFIT_PARTS = [
    _over("Torso", "ShirtTorso", SHIRT, CLOTH_MARGIN),
    _over("UpperArmL", "ShirtSleeveL", SHIRT, CLOTH_MARGIN),
    _over("UpperArmR", "ShirtSleeveR", SHIRT, CLOTH_MARGIN),
    _over("Pelvis", "TrousersPelvis", TROUSERS, CLOTH_MARGIN),
    _over("ThighL", "TrousersThighL", TROUSERS, CLOTH_MARGIN),
    _over("ThighR", "TrousersThighR", TROUSERS, CLOTH_MARGIN),
    _over("ShinL", "TrousersShinL", TROUSERS, CLOTH_MARGIN),
    _over("ShinR", "TrousersShinR", TROUSERS, CLOTH_MARGIN),
    _over("FootL", "BootL", BOOT, CLOTH_MARGIN, CLOTH_MARGIN),
    _over("FootR", "BootR", BOOT, CLOTH_MARGIN, CLOTH_MARGIN),
]
OUTFIT_BONES = {
    "body": ("ShirtTorso", "TrousersPelvis"),
    "arm_l": ("ShirtSleeveL",),
    "arm_r": ("ShirtSleeveR",),
    "leg_l": ("TrousersThighL", "TrousersShinL", "BootL"),
    "leg_r": ("TrousersThighR", "TrousersShinR", "BootR"),
}

# Short hair: a cap over the top and the back of the skull where the strands grow. In greys,
# like the skin: the game tints it with the ramp of the hair colour.
HAIR_LIGHT = (0.85, 0.85, 0.85)
HAIR_DARK = (0.10, 0.10, 0.10)
_SKULL = _RAW_BODY["Head"]
HAIR_PARTS = [
    _moved(
        ellipsoid(
            "Scalp",
            (_SKULL.center[0], _SKULL.center[1] + 0.012, _SKULL.center[2] + 0.02),
            (_SKULL.size[0] + 0.008, _SKULL.size[1] + 0.008, _SKULL.size[2] - 0.005),
            HAIR_LIGHT,
        )
    )
]
HAIR_FUR = [FurSpec("Scalp", 2400, 3, 0.045, (0.0, 0.3, 0.0), 1301)]
HAIR_BONES = {"head": ("Scalp",)}

# A hoe held in the right hand, the handle upright through the fist and the blade at its foot,
# turned to the front (-Y).
_HAND = _RAW_BODY["HandR"]
HOE_PARTS = [
    _moved(cylinder("HoeHandle", (_HAND.center[0], _HAND.center[1], _HAND.center[2] - 0.05), 0.017, 1.10, WOOD)),
    _moved(ellipsoid("HoeBlade", (_HAND.center[0], _HAND.center[1] - 0.07, _HAND.center[2] - 0.60), (0.055, 0.075, 0.012), IRON)),
]
TOOL_BONES = {"hand_r": ("HoeHandle", "HoeBlade")}
