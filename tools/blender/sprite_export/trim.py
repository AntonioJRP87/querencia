"""Trimming of rendered frames and the rules for the body and shadow passes
(spec 006, RF-13 to RF-16 and RF-24).

A frame is trimmed to the smallest rectangle that holds pixels with alpha > 0;
the offset of that rectangle in the canvas is kept so the frame can be put back
exactly where it was. The body and the shadow of a frame are trimmed
separately.
"""
from __future__ import annotations

from dataclasses import dataclass

import numpy as np

from .errors import ExitCode, ExportError
from .png_io import require_rgba


@dataclass(frozen=True, eq=False)
class TrimResult:
    """A trimmed frame and where it came from.

    ``pixels`` is a copy of the painted rectangle (shape (0, 0, 4) when
    ``empty``); ``offset`` is its top-left corner in the canvas;
    ``touches_border`` says whether painted pixels reach the canvas edge.
    """

    pixels: np.ndarray
    offset: tuple[int, int]
    canvas_size: tuple[int, int]
    empty: bool
    touches_border: bool

    @property
    def size(self) -> tuple[int, int]:
        """(width, height) of the trimmed pixels."""
        return self.pixels.shape[1], self.pixels.shape[0]


def alpha_box(image: np.ndarray) -> tuple[int, int, int, int] | None:
    """(x0, y0, x1, y1), end exclusive, of the pixels with alpha > 0, or None."""
    require_rgba(image)
    alpha = image[..., 3]
    rows = np.flatnonzero(alpha.any(axis=1))
    if rows.size == 0:
        return None
    columns = np.flatnonzero(alpha.any(axis=0))
    return int(columns[0]), int(rows[0]), int(columns[-1]) + 1, int(rows[-1]) + 1


def trim_image(image: np.ndarray) -> TrimResult:
    """Trim an RGBA canvas to its painted rectangle."""
    require_rgba(image)
    height, width = image.shape[:2]
    box = alpha_box(image)
    if box is None:
        return TrimResult(
            pixels=np.zeros((0, 0, 4), dtype=np.uint8),
            offset=(0, 0),
            canvas_size=(width, height),
            empty=True,
            touches_border=False,
        )
    x0, y0, x1, y1 = box
    return TrimResult(
        pixels=image[y0:y1, x0:x1].copy(),
        offset=(x0, y0),
        canvas_size=(width, height),
        empty=False,
        touches_border=x0 == 0 or y0 == 0 or x1 == width or y1 == height,
    )


def untrim(result: TrimResult) -> np.ndarray:
    """The full canvas a trimmed frame came from (transparent where trimmed)."""
    width, height = result.canvas_size
    canvas = np.zeros((height, width, 4), dtype=np.uint8)
    if not result.empty:
        x0, y0 = result.offset
        trimmed_width, trimmed_height = result.size
        canvas[y0 : y0 + trimmed_height, x0 : x0 + trimmed_width] = result.pixels
    return canvas


def clean_body(image: np.ndarray, alpha_floor: float) -> np.ndarray:
    """A body pass without alpha noise: alpha below ``alpha_floor`` (0 to 1) is
    render noise (the denoiser leaves faint alpha all over the canvas) and
    becomes fully transparent. The colour of the other pixels is untouched.
    Returns a new array."""
    require_rgba(image)
    noise = image[..., 3].astype(np.float64) / 255.0 < alpha_floor
    cleaned = image.copy()
    cleaned[noise] = 0
    return cleaned


def trim_body(image: np.ndarray, frame: str, alpha_floor: float = 0.0) -> TrimResult:
    """Clean and trim the body pass of a frame; an empty body or one cut by the
    canvas border is an error (RF-13, RF-14)."""
    result = trim_image(clean_body(image, alpha_floor))
    if result.empty:
        raise ExportError(
            "trim.empty_body",
            "El cuerpo del fotograma está vacío: el modelo no sale en el lienzo.",
            exit_code=ExitCode.RENDER,
            frame=frame,
        )
    if result.touches_border:
        raise ExportError(
            "trim.body_touches_border",
            "El cuerpo del fotograma toca el borde del lienzo y queda cortado: "
            "usa un lienzo mayor en el manifiesto o reduce el modelo.",
            exit_code=ExitCode.RENDER,
            frame=frame,
        )
    return result


def clean_shadow(image: np.ndarray, alpha_floor: float) -> np.ndarray:
    """A shadow pass as the game needs it: RGB black, and only the alpha
    carries the shadow. Alpha below ``alpha_floor`` (0 to 1) is render noise
    and becomes 0. Returns a new array."""
    require_rgba(image)
    alpha = image[..., 3]
    keep = alpha.astype(np.float64) / 255.0 >= alpha_floor
    cleaned = np.zeros_like(image)
    cleaned[..., 3] = np.where(keep, alpha, 0)
    return cleaned


def trim_shadow(
    image: np.ndarray, frame: str, alpha_floor: float
) -> tuple[TrimResult, str | None]:
    """Clean and trim the shadow pass of a frame.

    An empty shadow is allowed (RF-16); one cut by the canvas border is only a
    warning (RF-15), returned as the second value.
    """
    result = trim_image(clean_shadow(image, alpha_floor))
    warning = None
    if result.touches_border:
        warning = f"La sombra del fotograma {frame} toca el borde del lienzo y queda cortada."
    return result, warning
