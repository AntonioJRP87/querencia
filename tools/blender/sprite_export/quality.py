"""Image checks of the vertical slice models (spec 007, RF-5 to RF-7, RF-10,
RF-19 and RF-20).

Every check works on an RGBA uint8 array and returns a CheckResult with the
measured value next to its limit, so the CI summary can show the numbers and
the thresholds can be tuned after the first render. The thresholds come from
the ``quality`` section of export_config.json.
"""
from __future__ import annotations

from dataclasses import dataclass

import numpy as np

from .config import QualityConfig
from .png_io import require_rgba


@dataclass(frozen=True)
class CheckResult:
    """Outcome of one check: what was measured, the limit and the failures."""

    name: str
    ok: bool
    value: float
    limit: float
    details: tuple[str, ...] = ()


def edge_margin(image: np.ndarray, thresholds: QualityConfig) -> CheckResult:
    """The painted pixels (alpha > 0) keep at least ``edge_margin_px`` pixels
    away from every edge of the canvas.

    The value is the distance from the closest painted pixel to the closest
    edge; an empty frame has the widest possible margin.
    """
    require_rgba(image)
    height, width = image.shape[:2]
    painted = np.argwhere(image[:, :, 3] > 0)
    if painted.size == 0:
        value = min(width, height) // 2
    else:
        top, left = painted.min(axis=0)
        bottom, right = painted.max(axis=0)
        value = int(min(left, top, width - 1 - right, height - 1 - bottom))
    limit = thresholds.edge_margin_px
    ok = value >= limit
    details = (
        ()
        if ok
        else (f"Los píxeles pintados llegan a {value} px del borde y se piden al menos {limit}.",)
    )
    return CheckResult("edge_margin", ok, value, limit, details)


def pure_pixels(image: np.ndarray, thresholds: QualityConfig) -> CheckResult:
    """No pixel of the body is pure black (0, 0, 0) or pure white (255, 255, 255).

    Only pixels with alpha at or above ``pure_pixel_alpha_min`` count: the soft
    edge of a body can blend with a transparent black background.
    """
    require_rgba(image)
    body = image[:, :, 3] >= thresholds.pure_pixel_alpha_min
    rgb = image[:, :, :3]
    pure = body & (np.all(rgb == 0, axis=2) | np.all(rgb == 255, axis=2))
    count = int(pure.sum())
    details: tuple[str, ...] = ()
    if count:
        first_y, first_x = np.argwhere(pure)[0]
        details = (
            f"{count} píxeles del cuerpo son negro o blanco puro; el primero, en ({first_x}, {first_y}).",
        )
    return CheckResult("pure_pixels", count == 0, count, 0, details)
