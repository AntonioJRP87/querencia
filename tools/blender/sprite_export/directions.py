"""Directions of a sprite and the turn the model needs to face each one
(spec 006, RF-2, RF-3 and RF-8).

Directions are screen directions: ``s`` is towards the camera (down on the
screen) and the eight go clockwise seen from above: s, sw, w, nw, n, ne, e, se.
The four directions of wildlife are the diagonals (sw, nw, ne, se), which
follow the axes of the isometric map.

World angles are counter-clockwise degrees from +X seen from above (the right
hand rule around +Z). The template camera sits on the (+1, -1) side, looks
towards (-1, +1), and its right is (+1, +1); that fixes the table below.
"""
from __future__ import annotations

from .config import Config
from .errors import ExportError

# Angle of the world direction that each screen direction points to.
WORLD_ANGLE = {
    "s": -45,
    "sw": -90,
    "w": -135,
    "nw": 180,
    "n": 135,
    "ne": 90,
    "e": 45,
    "se": 0,
}

# Axis a model's front can look at in its own rest pose (Blender world axes).
FRONTS = ("+X", "-X", "+Y", "-Y")
DEFAULT_FRONT = "-Y"
FRONT_ANGLE = {"+X": 0, "+Y": 90, "-X": 180, "-Y": -90}


def directions_for_count(config: Config, count: object) -> tuple[str, ...]:
    """The ordered direction names for 8 or 4 directions."""
    if type(count) is not int or count not in (8, 4):
        raise ExportError(
            "directions.invalid_count",
            "El número de direcciones debe ser 8 o 4.",
            directions=count,
        )
    return config.directions_eight if count == 8 else config.directions_four


def resolve_directions(config: Config, model_type: str, count: object) -> tuple[str, ...]:
    """The directions of a model, checking them against the table of its type."""
    names = directions_for_count(config, count)
    expected = config.directions_for_type(model_type)
    if names != expected:
        raise ExportError(
            "directions.mismatch_type",
            f"El tipo «{model_type}» debe exportarse con {len(expected)} direcciones, "
            f"no con {count}.",
            type=model_type,
            directions=count,
        )
    return names


def check_front(front: object) -> ExportError | None:
    """The error for a front that is not one of the four admitted axes."""
    if not isinstance(front, str) or front not in FRONT_ANGLE:
        return ExportError(
            "directions.unknown_front",
            "El frente debe ser uno de +X, -X, +Y o -Y.",
            front=front,
        )
    return None


def yaw_degrees(direction: str, front: str) -> int:
    """Degrees (counter-clockwise around +Z, in (-180, 180]) to turn a model
    whose front looks at ``front`` so that it faces ``direction``."""
    if direction not in WORLD_ANGLE:
        raise ExportError(
            "directions.unknown_direction",
            "La dirección no existe.",
            direction=direction,
        )
    error = check_front(front)
    if error is not None:
        raise error
    angle = (WORLD_ANGLE[direction] - FRONT_ANGLE[front]) % 360
    return angle - 360 if angle > 180 else angle
