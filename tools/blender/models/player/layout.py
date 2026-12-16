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
from dataclasses import dataclass, replace

from common.parts import BoneSpec, FurSpec, Part, centre, cylinder, ellipsoid

SILHOUETTE = "s1"
RIG_NAME = "PlayerRig"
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

HEAD_HEIGHT = HEIGHT / HEADS


@dataclass(frozen=True)
class Silhouette:
    """The widths that tell one build from another (spec 010e). Heights, the
    length of the limbs, the head and the colours are the same in all of them:
    the legs, the stride and the layers over the body do not change."""

    pelvis_x: float
    torso: tuple[float, float]  # semi-axes on X and Y of the chest
    neck_radius: float
    arm_x: float
    upper_arm_radius: float
    forearm_radius: float
    hand: tuple[float, float, float]
    leg_x: float
    thigh_radius: float
    shin_radius: float
    foot: tuple[float, float, float]
    eye_x: float
    mouth_width: float


SILHOUETTES = {
    # The first build, the one the pilot and the outfits are made over.
    "s1": Silhouette(
        pelvis_x=0.18, torso=(0.20, 0.115), neck_radius=0.055, arm_x=0.25, upper_arm_radius=0.045,
        forearm_radius=0.038, hand=(0.035, 0.045, 0.065), leg_x=0.095, thigh_radius=0.08,
        shin_radius=0.06, foot=(0.055, 0.13, 0.05), eye_x=0.04, mouth_width=0.03,
    ),
    # Slimmer (decision of 15 dec 2026): narrower shoulders and hips, thinner limbs.
    "s2": Silhouette(
        pelvis_x=0.145, torso=(0.165, 0.10), neck_radius=0.048, arm_x=0.215, upper_arm_radius=0.038,
        forearm_radius=0.032, hand=(0.031, 0.04, 0.065), leg_x=0.08, thigh_radius=0.068,
        shin_radius=0.051, foot=(0.048, 0.125, 0.05), eye_x=0.037, mouth_width=0.027,
    ),
}


def blend_name(silhouette: str) -> str:
    return f"player-{silhouette}.blend"


BLEND_NAME = blend_name(SILHOUETTE)


def _raw_parts(d: Silhouette):
    """The raw parts of the body and of the features of a silhouette (before
    putting the origin at the centre of the base)."""
    body = [
        ellipsoid("Pelvis", (0.0, 0.0, 1.10), (d.pelvis_x, 0.11, 0.13), SKIN_LIGHT),
        ellipsoid("Torso", (0.0, 0.0, 1.38), (d.torso[0], d.torso[1], 0.27), SKIN_LIGHT),
        cylinder("Neck", (0.0, 0.0, 1.70), d.neck_radius, 0.12, SKIN_LIGHT),
        # The head goes from the chin (HEIGHT - HEAD_HEIGHT) to the crown (HEIGHT).
        ellipsoid("Head", (0.0, 0.0, HEIGHT - HEAD_HEIGHT / 2), (0.105, 0.12, HEAD_HEIGHT / 2), SKIN_LIGHT),
        cylinder("UpperArmL", (-d.arm_x, 0.0, 1.42), d.upper_arm_radius, 0.30, SKIN_LIGHT),
        cylinder("UpperArmR", (d.arm_x, 0.0, 1.42), d.upper_arm_radius, 0.30, SKIN_LIGHT),
        cylinder("ForearmL", (-d.arm_x, 0.0, 1.12), d.forearm_radius, 0.30, SKIN_LIGHT),
        cylinder("ForearmR", (d.arm_x, 0.0, 1.12), d.forearm_radius, 0.30, SKIN_LIGHT),
        ellipsoid("HandL", (-d.arm_x, 0.0, 0.92), d.hand, SKIN_LIGHT),
        ellipsoid("HandR", (d.arm_x, 0.0, 0.92), d.hand, SKIN_LIGHT),
        cylinder("ThighL", (-d.leg_x, 0.0, 0.82), d.thigh_radius, 0.42, SKIN_LIGHT),
        cylinder("ThighR", (d.leg_x, 0.0, 0.82), d.thigh_radius, 0.42, SKIN_LIGHT),
        cylinder("ShinL", (-d.leg_x, 0.0, 0.34), d.shin_radius, 0.52, SKIN_LIGHT),
        cylinder("ShinR", (d.leg_x, 0.0, 0.34), d.shin_radius, 0.52, SKIN_LIGHT),
        ellipsoid("FootL", (-d.leg_x, -0.05, 0.05), d.foot, SKIN_LIGHT),
        ellipsoid("FootR", (d.leg_x, -0.05, 0.05), d.foot, SKIN_LIGHT),
    ]
    # On the face, a little inside the head so that they stick out only a bit.
    features = [
        ellipsoid("EyeL", (-d.eye_x, -0.105, 1.88), (0.012, 0.012, 0.012), EYE),
        ellipsoid("EyeR", (d.eye_x, -0.105, 1.88), (0.012, 0.012, 0.012), EYE),
        ellipsoid("Mouth", (0.0, -0.105, 1.79), (d.mouth_width, 0.008, 0.008), MOUTH),
    ]
    return body, features


_RAW_MARKERS = {
    "Crown": (0.0, 0.0, HEIGHT),
    "Chin": (0.0, 0.0, HEIGHT - HEAD_HEIGHT),
}


@dataclass(frozen=True)
class PlayerBody:
    """The parts, markers and bones of one silhouette, with the origin at the
    centre of the base."""

    parts: list
    body_parts: list
    feature_parts: list
    markers: dict
    bones: list


def body_of(silhouette: str) -> PlayerBody:
    """The body of ``silhouette`` ("s1", "s2"); ``KeyError`` if there is none."""
    raw_body, raw_features = _raw_parts(SILHOUETTES[silhouette])
    placed, markers = centre(raw_body + raw_features, _RAW_MARKERS)
    feature_names = {part.name for part in raw_features}
    body = [p for p in placed if p.name not in feature_names]
    features = [p for p in placed if p.name in feature_names]
    return PlayerBody(body + features, body, features, markers, _bones(body + features))


# ---- skeleton and animations (T2) --------------------------------------------------------

# Source frames at 24 fps, from the catalog (assets/data/player_catalog.json): a loop lasts
# seconds x 24 frames, loops and animations that play once alike: the last frame of one that
# plays once is its last pose (rest) and the exporter spreads its frames from the first to the
# last, so the game gets seconds x fps frames (RF-3 of the catalog). The five movements are in
# gait.py and the 13 gestures in poses.py.
ANIMATION_FRAMES = {
    "idle": (1, 24),
    "walk": (1, 24),
    "run": (1, 16),
    "walk-tired": (1, 32),
    "sleep": (1, 48),
    "dig": (1, 24),
    "sow": (1, 24),
    "water": (1, 28),
    "harvest": (1, 20),
    "gather": (1, 20),
    "milk": (1, 28),
    "shear": (1, 24),
    "brush": (1, 24),
    "pet": (1, 24),
    "cook": (1, 28),
    "eat": (1, 24),
    "talk": (1, 20),
    "celebrate": (1, 28),
}
DURATION_SECONDS = {
    "idle": 1,
    "walk": 1,
    "run": 0.67,
    "walk-tired": 1.33,
    "sleep": 2,
    "dig": 1,
    "sow": 1,
    "water": 1.17,
    "harvest": 0.83,
    "gather": 0.83,
    "milk": 1.17,
    "shear": 1,
    "brush": 1,
    "pet": 1,
    "cook": 1.17,
    "eat": 1,
    "talk": 0.83,
    "celebrate": 1.17,
}
LOOPS = {
    "idle": True,
    "walk": True,
    "run": True,
    "walk-tired": True,
    "sleep": True,
    "dig": False,
    "sow": False,
    "water": False,
    "harvest": False,
    "gather": False,
    "milk": False,
    "shear": False,
    "brush": False,
    "pet": False,
    "cook": False,
    "eat": False,
    "talk": False,
    "celebrate": False,
}


def _bones(parts) -> list[BoneSpec]:
    """The body and the head are horizontal bones that point to +Y (the player
    looks at -Y), so that a positive turn about X leans forward. Each leg and
    each arm is a vertical bone from the hip or the shoulder to the sole or the
    wrist: it swings from there, rigid. The hands are child bones of the arms
    (the tools go to ``hand_r``)."""
    part = {p.name: p for p in parts}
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


MARKER_BONES = {"Crown": "head", "Chin": "head"}

# Silhouette 1 as module constants: the layers of the pilot (outfit, hair, tool) are written
# over it. The other silhouettes come from ``body_of``.
_S1 = body_of("s1")
PARTS, BODY_PARTS, FEATURE_PARTS, MARKERS, BONES = _S1.parts, _S1.body_parts, _S1.feature_parts, _S1.markers, _S1.bones
_ALL = PARTS
_BODY, _FEATURES = _raw_parts(SILHOUETTES["s1"])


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
