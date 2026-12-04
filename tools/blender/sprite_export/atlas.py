"""Composes an atlas image from packed frames (spec 006, RF-26, RF-28).

Each frame is pasted at its inner rectangle and surrounded by a margin made of
the frame's own edge pixels (an extrusion), so that bilinear sampling never
mixes a frame with its neighbours. The pixels outside every frame and margin
stay fully transparent.
"""
from __future__ import annotations

from dataclasses import dataclass

import numpy as np

from .errors import ExitCode, ExportError
from .packer import AtlasSize
from .png_io import require_rgba


@dataclass(frozen=True, eq=False)
class AtlasFrame:
    """A trimmed frame and the top-left corner of its inner rectangle."""

    pixels: np.ndarray
    x: int
    y: int


def compose_atlas(size: AtlasSize, frames: list[AtlasFrame], margin: int) -> np.ndarray:
    """The RGBA pixels of one atlas, shape (height, width, 4).

    Raises when a frame (with its margin) leaves the atlas or overlaps another.
    The input frames are not modified.
    """
    if (
        not _is_int(size.width)
        or not _is_int(size.height)
        or size.width < 1
        or size.height < 1
        or not _is_int(margin)
        or margin < 0
    ):
        raise ExportError(
            "atlas.invalid_size",
            "El tamaño del atlas y el margen no son válidos.",
            exit_code=ExitCode.RENDER,
            width=size.width,
            height=size.height,
            margin=margin,
        )
    atlas = np.zeros((size.height, size.width, 4), dtype=np.uint8)
    occupied = np.zeros((size.height, size.width), dtype=bool)
    for frame in frames:
        pixels = require_rgba(frame.pixels)
        height, width = pixels.shape[:2]
        x0, y0 = frame.x - margin, frame.y - margin
        x1, y1 = frame.x + width + margin, frame.y + height + margin
        if x0 < 0 or y0 < 0 or x1 > size.width or y1 > size.height:
            raise ExportError(
                "atlas.out_of_bounds",
                "Un fotograma, con su margen, se sale del atlas.",
                exit_code=ExitCode.RENDER,
                x=frame.x,
                y=frame.y,
                size=f"{width}x{height}",
            )
        if occupied[y0:y1, x0:x1].any():
            raise ExportError(
                "atlas.overlap",
                "Dos fotogramas, con sus márgenes, se solapan en el atlas.",
                exit_code=ExitCode.RENDER,
                x=frame.x,
                y=frame.y,
            )
        occupied[y0:y1, x0:x1] = True
        if margin > 0:
            atlas[y0:y1, x0:x1] = np.pad(pixels, ((margin, margin), (margin, margin), (0, 0)), mode="edge")
        else:
            atlas[y0:y1, x0:x1] = pixels
    return atlas


def _is_int(value: object) -> bool:
    return isinstance(value, int) and not isinstance(value, bool)
