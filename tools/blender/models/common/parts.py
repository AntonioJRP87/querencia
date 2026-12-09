"""The solids a model is made of, as pure numbers (spec 007b). A model lists its
parts and its marker points in raw coordinates; ``centre`` shifts them so that
the bounding box is centred on X and Y and rests on Z = 0 (the origin is the
centre of the base, on the floor). Pure Python: pytest checks the numbers before
Blender builds the mesh."""
from __future__ import annotations

from dataclasses import dataclass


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


@dataclass(frozen=True)
class BoneSpec:
    """A bone of the armature: where it starts and ends (armature space), its
    parent and the parts of the mesh that follow it."""

    name: str
    head: tuple[float, float, float]
    tail: tuple[float, float, float]
    parent: str | None
    parts: tuple[str, ...]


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


def ellipsoid(name, center, semi, color):
    return Part(name, "ellipsoid", center, semi, color)


def cylinder(name, center, radius, depth, color):
    return Part(name, "cylinder", center, (radius, radius, depth / 2), color)


def centre(raw_parts, raw_markers):
    """The parts and the markers shifted so that the origin is the centre of
    the base: centred on X and Y, the lowest point on Z = 0."""
    lows = [min(part.low[axis] for part in raw_parts) for axis in range(3)]
    highs = [max(part.high[axis] for part in raw_parts) for axis in range(3)]
    shift = (-(lows[0] + highs[0]) / 2, -(lows[1] + highs[1]) / 2, -lows[2])

    def moved(point):
        return tuple(round(c + d, 9) for c, d in zip(point, shift))

    parts = [Part(p.name, p.kind, moved(p.center), p.size, p.color) for p in raw_parts]
    return parts, {name: moved(point) for name, point in raw_markers.items()}
