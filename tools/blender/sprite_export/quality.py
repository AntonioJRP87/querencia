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
from .errors import ExitCode, ExportError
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


def flat_blocks(image: np.ndarray, thresholds: QualityConfig) -> CheckResult:
    """No body surface is a flat fill (guide: nothing is resolved with a plain
    colour).

    The canvas is cut in square blocks of ``flat_block_px``; only blocks whose
    pixels are all opaque (alpha at or above ``flat_block_alpha_min``) are
    measured, and the incomplete blocks at the right and bottom are ignored. A
    block is flat when the standard deviation of its luminance is under
    ``flat_block_std_min``. The value is the fraction of flat blocks.
    """
    require_rgba(image)
    size = thresholds.flat_block_px
    rows, columns = image.shape[0] // size, image.shape[1] // size
    luminance = _luminance(image)
    opaque = image[:, :, 3] >= thresholds.flat_block_alpha_min
    measured = flat = 0
    first_flat: tuple[int, int] | None = None
    for row in range(rows):
        for column in range(columns):
            window = (slice(row * size, (row + 1) * size), slice(column * size, (column + 1) * size))
            if not opaque[window].all():
                continue
            measured += 1
            if luminance[window].std() < thresholds.flat_block_std_min:
                flat += 1
                if first_flat is None:
                    first_flat = (column * size, row * size)
    if measured == 0:
        raise ExportError(
            "quality.no_opaque_blocks",
            f"No hay ningún bloque de {size} × {size} px totalmente opaco: el modelo es demasiado "
            "pequeño para medir si hay superficies lisas.",
            exit_code=ExitCode.USAGE,
        )
    value = flat / measured
    limit = thresholds.flat_blocks_max_fraction
    ok = value <= limit
    details: tuple[str, ...] = ()
    if not ok:
        assert first_flat is not None
        details = (
            f"{flat} de {measured} bloques son lisos ({value:.0%}; el máximo es {limit:.0%}); "
            f"el primero empieza en ({first_flat[0]}, {first_flat[1]}).",
        )
    return CheckResult("flat_blocks", ok, value, limit, details)


def dark_outline(image: np.ndarray, thresholds: QualityConfig) -> CheckResult:
    """The edge of the body has no dark outline (guide: no black line; the edge
    is the fur or the feather itself).

    Edge pixels are those with alpha between ``outline_alpha_min`` and
    ``outline_alpha_max`` that touch an opaque pixel (alpha at or above
    ``outline_interior_alpha_min``). One is dark when its luminance is under
    ``outline_luminance_ratio`` times the mean luminance of the opaque pixels
    within 3 px. The value is the fraction of dark edge pixels.
    """
    require_rgba(image)
    alpha = image[:, :, 3]
    luminance = _luminance(image)
    opaque = alpha >= thresholds.outline_interior_alpha_min
    touches_opaque = _window_sum(opaque.astype(np.float64), 1) > 0
    edge = (
        (alpha >= thresholds.outline_alpha_min)
        & (alpha <= thresholds.outline_alpha_max)
        & ~opaque
        & touches_opaque
    )
    total = int(edge.sum())
    if total == 0:
        return CheckResult("dark_outline", True, 0.0, thresholds.outline_max_fraction)
    count = _window_sum(opaque.astype(np.float64), 3)
    mean = _window_sum(np.where(opaque, luminance, 0.0), 3)[edge] / count[edge]
    dark = int((luminance[edge] < thresholds.outline_luminance_ratio * mean).sum())
    value = dark / total
    limit = thresholds.outline_max_fraction
    ok = value <= limit
    details: tuple[str, ...] = ()
    if not ok:
        details = (
            f"{dark} de {total} píxeles de borde son más oscuros que "
            f"{thresholds.outline_luminance_ratio:.0%} de su entorno ({value:.0%}; el máximo es {limit:.0%}).",
        )
    return CheckResult("dark_outline", ok, value, limit, details)


# ---- helpers ------------------------------------------------------------


def _luminance(image: np.ndarray) -> np.ndarray:
    """Luminance (Rec. 709 weights, 0 to 255) of the RGB of every pixel."""
    rgb = image[:, :, :3].astype(np.float64)
    return rgb @ np.array([0.2126, 0.7152, 0.0722])


def _window_sum(values: np.ndarray, radius: int) -> np.ndarray:
    """Sum of ``values`` over the (2 * radius + 1) square around every pixel
    (zero outside the image)."""
    height, width = values.shape
    padded = np.zeros((height + 2 * radius + 1, width + 2 * radius + 1))
    padded[radius + 1 : radius + 1 + height, radius + 1 : radius + 1 + width] = values
    table = padded.cumsum(axis=0).cumsum(axis=1)
    span = 2 * radius + 1
    return (
        table[span : span + height, span : span + width]
        - table[0:height, span : span + width]
        - table[span : span + height, 0:width]
        + table[0:height, 0:width]
    )
