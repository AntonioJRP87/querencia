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
from .png_io import read_png, require_rgba

_METHOD = 6  # the slowest and smallest search; the catalogue is exported once


def encode_lossless(image: np.ndarray) -> bytes:
    """The bytes of a lossless WebP of an RGBA array."""
    from PIL import Image

    require_rgba(image)
    buffer = io.BytesIO()
    Image.fromarray(image, "RGBA").save(buffer, "WEBP", lossless=True, exact=True, quality=100, method=_METHOD)
    return buffer.getvalue()


def encode_file(task: tuple[Path, Path]):
    """Reads the PNG ``task[0]`` and writes it as lossless WebP in ``task[1]``. It runs in worker
    processes (a module function, so that it can be pickled); a failure comes back as a tuple
    ``(code, message, exit code, context)`` and not as an exception, because ``ExportError`` takes
    keyword-only arguments and cannot cross the process boundary. ``None`` means it went well."""
    source, target = task
    try:
        Path(target).write_bytes(encode_lossless(read_png(source)))
    except ExportError as error:
        return error.code, error.message, int(error.exit_code), error.context
    return None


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
