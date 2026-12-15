"""Lossless WebP for the atlases of the player (spec 010d, T5).

The art of the catalogue is about 30 % smaller as lossless WebP than as PNG and
the render comparison (RF-15) gives the same figures; lossy WebP was ruled out
because it fails RF-15 (decision of the pilot gate). The encoder keeps the
colour under alpha 0 (``exact``) so that the result is the same pixels as the
PNG, and it is deterministic. Pillow does the work; the rest of the tool does
not depend on it.
"""
from __future__ import annotations

import io
from pathlib import Path

import numpy as np

from .errors import ExitCode, ExportError
from .png_io import require_rgba

_METHOD = 6  # the slowest and smallest search; the catalogue is exported once


def encode_lossless(image: np.ndarray) -> bytes:
    """The bytes of a lossless WebP of an RGBA array."""
    from PIL import Image

    require_rgba(image)
    buffer = io.BytesIO()
    Image.fromarray(image, "RGBA").save(buffer, "WEBP", lossless=True, exact=True, quality=100, method=_METHOD)
    return buffer.getvalue()


def read_webp(path: Path | str) -> np.ndarray:
    """Read a WebP file into an RGBA uint8 array."""
    from PIL import Image, UnidentifiedImageError

    try:
        data = Path(path).read_bytes()
    except OSError as error:
        raise ExportError(
            "webp.unreadable",
            f"No se puede leer {path}: {error.strerror or error}.",
            exit_code=ExitCode.RENDER,
        ) from error
    try:
        with Image.open(io.BytesIO(data)) as picture:
            if picture.format != "WEBP":
                raise UnidentifiedImageError("no es un WebP")
            return np.array(picture.convert("RGBA"), dtype=np.uint8)
    except (UnidentifiedImageError, OSError, ValueError) as error:
        raise ExportError(
            "webp.corrupt", f"El archivo {path} no es un WebP válido: {error}.", exit_code=ExitCode.RENDER
        ) from error
