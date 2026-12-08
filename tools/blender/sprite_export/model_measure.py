"""Measurements of a generated model from the points the Blender script reads
(spec 007b, T11; RF-1, RF-3, RF-8, RF-9). Pure arithmetic: the script in
ci/model_checks.py only collects the points."""
from __future__ import annotations

import hashlib
import math
from typing import Mapping, Sequence

from .config import Config
from .quality import CheckResult, ratio_in_range

Point = tuple[float, float, float]
_HASH_DIGITS = 6  # a micro-tile: below it Blender and the platform may differ


def dog_measures(points: Mapping[str, Point], floor_z: float) -> dict[str, float]:
    """Height at the withers, head over trunk and elbow over withers height.

    ``points`` has ``withers``, ``chest``, ``rump``, ``nape``, ``nose`` and
    ``elbow``. The trunk is the distance from the chest to the rump and the
    head the one from the nape to the nose, both in three dimensions.
    """
    height = points["withers"][2] - floor_z
    if height <= 0:
        raise ValueError("La altura a la cruz debe ser positiva.")
    trunk = math.dist(points["chest"], points["rump"])
    if trunk <= 0:
        raise ValueError("El tronco debe tener longitud (pecho y grupa coinciden).")
    return {
        "height": height,
        "head_ratio": math.dist(points["nape"], points["nose"]) / trunk,
        "leg_ratio": (points["elbow"][2] - floor_z) / height,
    }


def origin_offset(low: Point, high: Point) -> float:
    """How far the origin is from the centre of the base on the floor: the
    worst of the centre of the bounding box in X and Y and its lowest Z."""
    return max(abs(low[0] + high[0]) / 2, abs(low[1] + high[1]) / 2, abs(low[2]))


def dog_checks(measures: Mapping[str, float], offset: float, config: Config) -> list[CheckResult]:
    """The checks of the dog against the ranges of the configuration."""
    quality = config.quality
    tolerance = quality.origin_tolerance_tiles
    return [
        ratio_in_range("dog_height", measures["height"], quality.dog_height_tiles),
        ratio_in_range("dog_head_ratio", measures["head_ratio"], quality.dog_head_ratio),
        ratio_in_range("dog_leg_ratio", measures["leg_ratio"], quality.dog_leg_ratio),
        CheckResult(
            "origin_offset",
            offset <= tolerance,
            offset,
            tolerance,
            ()
            if offset <= tolerance
            else (f"El origen está a {offset:.3g} tiles del centro de la base; el máximo es {tolerance}.",),
        ),
    ]


def geometry_hash(objects: Mapping[str, Sequence[Point]]) -> str:
    """A fingerprint of the geometry: object names and point positions rounded
    to a micro-tile, independent of the order of the objects."""
    digest = hashlib.sha256()
    for name in sorted(objects):
        digest.update(name.encode("utf-8") + b"\0")
        for point in objects[name]:
            digest.update(
                ",".join(f"{round(c, _HASH_DIGITS) + 0.0:.{_HASH_DIGITS}f}" for c in point).encode()
                + b";"
            )
    return digest.hexdigest()
