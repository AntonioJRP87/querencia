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

# Provisional flat colours (the fur and its materials come in T13).
BLACK = (0.07, 0.07, 0.08)
WHITE = (0.85, 0.84, 0.80)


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
    _cylinder("LegFL", (-0.07, -0.20, 0.18), 0.032, 0.36, WHITE),
    _cylinder("LegFR", (0.07, -0.20, 0.18), 0.032, 0.36, WHITE),
    _cylinder("LegBL", (-0.08, 0.28, 0.20), 0.040, 0.40, WHITE),
    _cylinder("LegBR", (0.08, 0.28, 0.20), 0.040, 0.40, WHITE),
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
