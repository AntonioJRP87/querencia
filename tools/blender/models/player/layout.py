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
from dataclasses import dataclass

from common.parts import BoneSpec, Part, centre, cylinder, ellipsoid
from player.outfits import apron, festive, garden, herding, knitwear, market, overalls, rain, summer, winter, woodland, workwear
from player.hair import bob, braid, bun, buzz, curly, long, ponytail, short
from player.hair.hairstyle import HAIR_DARK, HAIR_LIGHT, Hair  # noqa: F401 (the greys are read from here)
from player.outfits.cloth import MARGIN, Cloth, Outfit, with_gap
from player.tools import basket, brush, bucket, hoe, shears, sickle, spade, watering_can
from player.tools.tool import ALT as TOOL_ALT, IRON, WOOD, Tool  # noqa: F401

# The outfits of the catalog that have their numbers, by id (spec 010f adds the rest).
OUTFIT_MODULES = {
    "workwear": workwear, "garden": garden, "herding": herding, "rain": rain, "winter": winter,
    "summer": summer, "market": market, "festive": festive, "woodland": woodland, "apron": apron,
    "overalls": overalls, "knitwear": knitwear,
}

# The hairstyles (the 8 of the catalog) and the tools that have their numbers, by id.
HAIR_MODULES = {
    "short": short, "buzz": buzz, "bob": bob, "long": long, "ponytail": ponytail, "bun": bun, "curly": curly, "braid": braid,
}
TOOL_MODULES = {
    "hoe": hoe, "spade": spade, "watering-can": watering_can, "sickle": sickle, "bucket": bucket, "shears": shears,
    "brush": brush, "basket": basket,
}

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


# The outfits and the tool keep their final colour (linear values, never pure black or white);
# the game does not tint them. The skin and the hair are the grey layers.
CLOTH_ALT = dict(TOOL_ALT)
for _tool in TOOL_MODULES.values():
    _own = getattr(_tool, "ALT", {})
    if _own is not TOOL_ALT:  # the shared wood and iron keep their own dark tones
        CLOTH_ALT.update({color: with_gap(color, alt) for color, alt in _own.items()})
for _module in OUTFIT_MODULES.values():
    CLOTH_ALT.update({color: with_gap(color, alt) for color, alt in _module.ALT.items()})
# The darker tone of the colour of each piece goes by colour: two outfits never share one with
# a different dark tone.
SHIRT, TROUSERS, BOOT = workwear.SHIRT, workwear.TROUSERS, workwear.BOOT


def cloth_of(silhouette: str) -> Cloth:
    """The raw body of ``silhouette`` and its shift, to write cloth over it."""
    raw_body, _ = _raw_parts(SILHOUETTES[silhouette])
    placed = body_of(silhouette).parts
    shift = tuple(a - b for a, b in zip(placed[0].center, raw_body[0].center))
    return Cloth(raw_body, shift)


def outfit_of(outfit_id: str, silhouette: str) -> Outfit:
    """The outfit ``outfit_id`` fitted to ``silhouette``; ``KeyError`` if there is none."""
    return OUTFIT_MODULES[outfit_id].make(cloth_of(silhouette))


def hair_of(hair_id: str, silhouette: str) -> Hair:
    """The hairstyle ``hair_id`` fitted to the skull of ``silhouette``; ``KeyError`` if there is none."""
    return HAIR_MODULES[hair_id].make(cloth_of(silhouette))


def tool_of(tool_id: str) -> Tool:
    """The tool ``tool_id``, held in the right hand (common to both silhouettes)."""
    return TOOL_MODULES[tool_id].make(cloth_of(SILHOUETTE))


CLOTH_MARGIN = MARGIN

# The work clothes on silhouette 1 (the first outfit of the catalog).
_WORKWEAR_S1 = outfit_of("workwear", "s1")
OUTFIT_COLLECTION = _WORKWEAR_S1.collection
OUTFIT_PARTS = _WORKWEAR_S1.parts
OUTFIT_BONES = _WORKWEAR_S1.bones
