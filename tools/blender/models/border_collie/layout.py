"""The numbers of the border collie: its marker points and its parts, in tiles
(1 unit = 1 tile). Pure Python, so that pytest checks them before Blender
builds the mesh (spec 007b, T11; RF-1, RF-3, RF-8, RF-9).

The dog looks at -Y. The origin is the centre of its base, on the floor: the
raw numbers below are shifted at the end so that the bounding box is centred on
X and Y and rests on Z = 0. The withers are 0.6 tiles high (30 % of the player),
the head is 0.35 of the trunk and the elbow is at 55 % of the withers height.
"""
from __future__ import annotations

from dataclasses import dataclass

# Natural coat colours (linear values of the material, neutral light): the base
# of each tone and the lighter or darker tone it is mixed with. Never pure black
# or white: the CI rejects a body pixel that is (0, 0, 0) or (255, 255, 255).
BLACK = (0.070, 0.066, 0.072)
WHITE = (0.80, 0.78, 0.72)
COAT_ALT = {BLACK: (0.17, 0.14, 0.12), WHITE: (0.58, 0.53, 0.45)}


@dataclass(frozen=True)
class Part:
    """A solid of the body. ``size`` is the half-size on each axis: the semi
    axes of an ellipsoid or (radius, radius, half depth) of a cylinder."""

    name: str
    kind: str
    center: tuple[float, float, float]
    size: tuple[float, float, float]
    color: tuple[float, float, float]

    @property
    def low(self) -> tuple[float, float, float]:
        return tuple(c - s for c, s in zip(self.center, self.size))

    @property
    def high(self) -> tuple[float, float, float]:
        return tuple(c + s for c, s in zip(self.center, self.size))


def _ellipsoid(name, center, semi, color):
    return Part(name, "ellipsoid", center, semi, color)


def _cylinder(name, center, radius, depth, color):
    return Part(name, "cylinder", center, (radius, radius, depth / 2), color)


_RAW_PARTS = [
    _ellipsoid("Torso", (0, 0.03, 0.43), (0.13, 0.36, 0.17), BLACK),
    _ellipsoid("Neck", (0, -0.31, 0.55), (0.07, 0.10, 0.10), WHITE),
    _ellipsoid("Skull", (0, -0.40, 0.58), (0.065, 0.08, 0.065), BLACK),
    _ellipsoid("Muzzle", (0, -0.49, 0.535), (0.035, 0.06, 0.035), WHITE),
    _ellipsoid("NoseTip", (0, -0.54, 0.51), (0.018, 0.015, 0.015), BLACK),
    _ellipsoid("EarL", (-0.05, -0.37, 0.645), (0.018, 0.03, 0.04), BLACK),
    _ellipsoid("EarR", (0.05, -0.37, 0.645), (0.018, 0.03, 0.04), BLACK),
    # The legs go up into the trunk (their top is hidden in it), so that no hip
    # shows when a leg swings.
    _cylinder("LegFL", (-0.07, -0.20, 0.25), 0.032, 0.50, WHITE),
    _cylinder("LegFR", (0.07, -0.20, 0.25), 0.032, 0.50, WHITE),
    _cylinder("LegBL", (-0.08, 0.28, 0.26), 0.040, 0.52, WHITE),
    _cylinder("LegBR", (0.08, 0.28, 0.26), 0.040, 0.52, WHITE),
    _ellipsoid("Tail", (0, 0.46, 0.36), (0.035, 0.10, 0.035), BLACK),
]

_RAW_MARKERS = {
    "Withers": (0.0, -0.18, 0.60),
    "Chest": (0.0, -0.30, 0.38),
    "Rump": (0.0, 0.36, 0.45),
    "Nape": (0.0, -0.34, 0.62),
    "Nose": (0.0, -0.545, 0.505),
    "Elbow": (0.07, -0.15, 0.33),
}


def _shift() -> tuple[float, float, float]:
    """The move that centres the dog on X and Y and puts its feet on Z = 0."""
    lows = [min(part.low[axis] for part in _RAW_PARTS) for axis in range(3)]
    highs = [max(part.high[axis] for part in _RAW_PARTS) for axis in range(3)]
    return (-(lows[0] + highs[0]) / 2, -(lows[1] + highs[1]) / 2, -lows[2])


def _moved(point, shift):
    return tuple(round(c + d, 9) for c, d in zip(point, shift))


_SHIFT = _shift()
PARTS = [
    Part(p.name, p.kind, _moved(p.center, _SHIFT), p.size, p.color) for p in _RAW_PARTS
]
MARKERS = {name: _moved(point, _SHIFT) for name, point in _RAW_MARKERS.items()}


# ---- animation data ---------------------------------------------------------------------

# Source ranges (24 fps) and the nominal duration of each animation in seconds.
ANIMATION_FRAMES = {"idle": (1, 48), "walk": (1, 19), "run": (1, 16)}
DURATION_SECONDS = {"idle": 2.0, "walk": 0.8, "run": 0.67}


# ---- skeleton -----------------------------------------------------------------------------


@dataclass(frozen=True)
class BoneSpec:
    """A bone of the armature: where it starts and ends (armature space), its
    parent and the parts of the mesh that follow it."""

    name: str
    head: tuple[float, float, float]
    tail: tuple[float, float, float]
    parent: str | None
    parts: tuple[str, ...]


def _bones() -> list[BoneSpec]:
    part = {p.name: p for p in PARTS}
    torso, tail, neck = part["Torso"], part["Tail"], part["Neck"]
    nose = MARKERS["Nose"]
    bones = [
        BoneSpec("root", (0.0, 0.0, 0.0), (0.0, 0.0, 0.1), None, ()),
        BoneSpec(
            "body",
            (0.0, torso.center[1] - 0.2, torso.center[2]),
            (0.0, torso.center[1] + 0.2, torso.center[2]),
            "root",
            ("Torso",),
        ),
        BoneSpec(
            "head",
            (0.0, neck.center[1], neck.center[2]),
            nose,
            "body",
            ("Neck", "Skull", "Muzzle", "NoseTip", "EarL", "EarR"),
        ),
        BoneSpec(
            "tail",
            (0.0, tail.center[1] - tail.size[1], tail.center[2]),
            (0.0, tail.center[1] + tail.size[1], tail.center[2]),
            "body",
            ("Tail",),
        ),
    ]
    for bone, name in (("leg_fl", "LegFL"), ("leg_fr", "LegFR"), ("leg_bl", "LegBL"), ("leg_br", "LegBR")):
        leg = part[name]
        x, y, z = leg.center
        bones.append(
            BoneSpec(bone, (x, y, z + leg.size[2]), (x, y, z - leg.size[2]), "root", (name,))
        )
    return bones


BONES = _bones()

# The bone each measuring point follows (the elbow is the one of the right foreleg).
MARKER_BONES = {
    "Withers": "body",
    "Chest": "body",
    "Rump": "body",
    "Nape": "head",
    "Nose": "head",
    "Elbow": "leg_fr",
}


# ---- fur ----------------------------------------------------------------------------------


@dataclass(frozen=True)
class FurSpec:
    """Hair strands grown on a part: parents, children per parent, length in
    tiles, the direction the coat lies (object axes; + Y is towards the tail)
    and the fixed seed of the particle system."""

    part: str
    count: int
    children: int
    length: float
    align: tuple[float, float, float]
    seed: int


FUR = [
    FurSpec("Torso", 1800, 3, 0.050, (0.0, 0.5, 0.0), 1101),
    FurSpec("Neck", 400, 3, 0.035, (0.0, 0.4, 0.0), 1102),
    FurSpec("Skull", 300, 2, 0.025, (0.0, 0.2, 0.0), 1103),
    FurSpec("EarL", 80, 2, 0.020, (0.0, 0.3, 0.0), 1104),
    FurSpec("EarR", 80, 2, 0.020, (0.0, 0.3, 0.0), 1105),
    FurSpec("LegFL", 350, 2, 0.030, (0.0, 0.0, -0.4), 1106),
    FurSpec("LegFR", 350, 2, 0.030, (0.0, 0.0, -0.4), 1107),
    FurSpec("LegBL", 350, 2, 0.030, (0.0, 0.0, -0.4), 1108),
    FurSpec("LegBR", 350, 2, 0.030, (0.0, 0.0, -0.4), 1109),
    FurSpec("Tail", 300, 3, 0.060, (0.0, 0.6, 0.0), 1110),
]
