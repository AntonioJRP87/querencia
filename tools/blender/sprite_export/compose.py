"""The neutral composition of the layers of a frame (spec 010, RF-13, RF-15).

Each layer of the player is exported apart; the game bakes them into one image
per frame. This module does the same in the tool, to compare it with the
reference render (RF-15) and to draw the review sheets (RF-12):

- the body first; then the other layers from the furthest to the nearest by
  the depth of the frame; on a tie, features < outfit < hair < tool; empty
  layers out. It is the rule of `LayerOrder` in the game;
- "over" with premultiplied alpha;
- optionally, the body and the hair tinted with a ramp (`ramp.tint`), only for
  the sheets: the comparison with the reference is neutral, in greys.

Images are RGBA uint8 with straight alpha, all of the size of the canvas.
"""
from __future__ import annotations

import functools
from dataclasses import dataclass
from typing import Mapping, Sequence

import numpy as np

from . import ramp
from .errors import ExitCode, ExportError
from .png_io import require_rgba

BODY = "body"
_RANK = {"features": 0, "outfit": 1, "hair": 2, "tool": 3}
_TINTED = ("body", "hair")


@dataclass(frozen=True)
class Piece:
    """One layer of a frame put back in its canvas, with its depth in tiles
    (None if it was exported without depth)."""

    kind: str
    image: np.ndarray
    depth: float | None


def order(pieces: Sequence[Piece]) -> list[Piece]:
    """The pieces in the order to draw them, without the empty ones."""
    for piece in pieces:
        if piece.kind != BODY and piece.kind not in _RANK:
            raise _invalid(f"la capa {piece.kind!r} no existe")
    visible = [piece for piece in pieces if piece.image[..., 3].any()]
    bodies = [piece for piece in visible if piece.kind == BODY]
    rest = sorted(
        (piece for piece in visible if piece.kind != BODY), key=functools.cmp_to_key(_compare)
    )
    return bodies + rest


def compose(
    pieces: Sequence[Piece],
    *,
    ramps: Mapping[str, Sequence[Sequence[int]]] | None = None,
    shape: tuple[int, int] | None = None,
) -> np.ndarray:
    """The pieces drawn one on top of the other. ``ramps`` tints the body and
    the hair (by kind); ``shape`` is (height, width) when there may be no
    pieces."""
    for piece in pieces:
        require_rgba(piece.image)
    sizes = {piece.image.shape[:2] for piece in pieces}
    if shape is not None:
        sizes.add(tuple(shape))
    if len(sizes) != 1:
        raise _invalid("las capas deben medir lo mismo que el lienzo")
    height, width = sizes.pop()
    out = np.zeros((height, width, 4), dtype=np.float64)  # premultiplied, 0 to 1
    for piece in order(pieces):
        image = piece.image
        if ramps is not None and piece.kind in _TINTED and piece.kind in ramps:
            image = ramp.tint(image, ramps[piece.kind])
        source = premultiplied(image)
        out = source + out * (1.0 - source[..., 3:4])
    return straight(out)


def pieces_of(layers: Sequence, animation: str, direction: str, index: int) -> list[Piece]:
    """The pieces of a frame from exported layers (`layers.LayerExport`); a
    layer without the animation (a tool) is left out."""
    found = []
    for layer in layers:
        model = layer.model
        if animation not in model.animations:
            continue
        found.append(
            Piece(layer.kind, model.frame(animation, direction, index), model.depth(animation, direction, index))
        )
    return found


def compose_layers(
    layers: Sequence,
    animation: str,
    direction: str,
    index: int,
    *,
    ramps: Mapping[str, Sequence[Sequence[int]]] | None = None,
) -> np.ndarray:
    """The frame of exported layers, composed."""
    shape = layers[0].model.canvas if layers else None
    return compose(pieces_of(layers, animation, direction, index), ramps=ramps, shape=shape)


def premultiplied(image: np.ndarray) -> np.ndarray:
    """An RGBA uint8 image (straight alpha) as premultiplied floats of 0 to 1."""
    values = image.astype(np.float64) / 255.0
    values[..., :3] *= values[..., 3:4]
    return values


def straight(values: np.ndarray) -> np.ndarray:
    """Premultiplied floats of 0 to 1 back to RGBA uint8 with straight alpha."""
    alpha = values[..., 3:4]
    rgb = np.divide(values[..., :3], alpha, out=np.zeros_like(values[..., :3]), where=alpha > 0)
    out = np.concatenate([rgb, alpha], axis=-1)
    return np.clip(np.rint(out * 255.0), 0, 255).astype(np.uint8)


def _compare(a: Piece, b: Piece) -> int:
    if a.depth is not None and b.depth is not None and a.depth != b.depth:
        return -1 if a.depth > b.depth else 1
    return _RANK[a.kind] - _RANK[b.kind]


def _invalid(reason: str) -> ExportError:
    return ExportError("compose.invalid", f"No se puede componer: {reason}.", exit_code=ExitCode.USAGE)
