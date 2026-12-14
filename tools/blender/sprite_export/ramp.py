"""The ramp of a tinted layer of the player (spec 010, RF-14).

The body and the hair are exported in greys; the game tints them with a ramp
of 3 to 5 colours: the skin tone for the body and the hair colour for the
hair. The colours of a ramp are evenly spaced from black (luminance 0) to white
(1), and the colour between two of them is their straight mix.

This is the rule of `RampSampler` in the game and of its shader; the review
sheets use it here. The vector `test/fixtures/player/ramp_vector.json`, shared
with the tests of Dart, keeps them the same.
"""
from __future__ import annotations

import math
from typing import Sequence

import numpy as np

from .errors import ExitCode, ExportError
from .png_io import require_rgba

Colour = Sequence[int]


def color_at(luminance: float, colors: Sequence[Colour]) -> tuple[float, float, float]:
    """The colour of the ramp ``colors`` at ``luminance`` (0 to 1; outside, it
    is clamped), with each channel from 0 to 255 and not rounded."""
    table = _table(colors)
    if not isinstance(luminance, (int, float)) or not math.isfinite(luminance):
        raise _invalid(f"la luminancia {luminance!r} no es un número")
    level = min(max(float(luminance), 0.0), 1.0)
    x = level * (len(table) - 1)
    i = min(math.floor(x), len(table) - 2)
    t = x - i
    low, high = table[i], table[i + 1]
    return tuple(float(a + (b - a) * t) for a, b in zip(low, high))  # type: ignore[return-value]


def tint(image: np.ndarray, colors: Sequence[Colour]) -> np.ndarray:
    """A grey RGBA image (straight alpha) tinted with the ramp: each pixel
    takes the colour of its grey and keeps its alpha; a transparent pixel
    stays (0, 0, 0, 0). Returns a new image.

    The shader of the game reads premultiplied pixels and takes the luminance
    as red / alpha, which is the grey of the straight pixel: both give the
    same colour."""
    require_rgba(image)
    table = np.array(_table(colors), dtype=np.float64)
    level = image[..., 0].astype(np.float64) / 255.0
    x = level * (len(table) - 1)
    i = np.minimum(np.floor(x).astype(np.int64), len(table) - 2)
    t = (x - i)[..., None]
    rgb = table[i] + (table[i + 1] - table[i]) * t
    out = np.empty_like(image)
    out[..., :3] = np.clip(np.rint(rgb), 0, 255).astype(np.uint8)
    out[..., 3] = image[..., 3]
    out[image[..., 3] == 0] = 0
    return out


def _table(colors: Sequence[Colour]) -> list[tuple[int, int, int]]:
    if not isinstance(colors, Sequence) or len(colors) < 2:
        raise _invalid("una rampa necesita al menos 2 colores")
    table = []
    for colour in colors:
        if (
            not isinstance(colour, Sequence)
            or len(colour) != 3
            or not all(isinstance(c, int) and not isinstance(c, bool) and 0 <= c <= 255 for c in colour)
        ):
            raise _invalid(f"el color {colour!r} no es (r, g, b) de 0 a 255")
        table.append((colour[0], colour[1], colour[2]))
    return table


def _invalid(reason: str) -> ExportError:
    return ExportError("ramp.invalid", f"La rampa no es válida: {reason}.", exit_code=ExitCode.USAGE)
