"""Review sheets of the vertical slice (spec 007, RF-25 and RF-26).

A sheet shows the first frame of every animation of a model in every
direction, at the size the sprites are rendered (256 px per tile of width,
no scaling), next to a bar as tall as the player (2 tiles). A soft elliptical
shadow is drawn under each animal because the exported sprites have no shadow
of their own (the game draws one): it only lets the reviewer see whether the
feet float. The joint sheet puts the models one under another to compare their
size.
"""
from __future__ import annotations

import math
from pathlib import Path
from typing import Sequence

import numpy as np

from .errors import ExitCode, ExportError
from .exported import ExportedModel
from .png_io import write_png

# One tile of height in pixels. A tile of width is the diagonal of the diamond
# (256 px, GDD section 13), so one world unit measures 256 / sqrt(2) px along
# the camera axes, and the elevation of 30° shortens a vertical unit by its
# cosine. The 1-tile cube of the template measures 128 px of diamond plus
# 157 px of height, which is this number.
TILE_HEIGHT_PX = 256 / math.sqrt(2) * math.cos(math.radians(30))
PLAYER_TILES = 2
PLAYER_HEIGHT_PX = round(PLAYER_TILES * TILE_HEIGHT_PX)

BACKGROUND = (214, 210, 196, 255)
BAR_COLOR = (60, 60, 60, 255)
# Winter-neutral tint of the shadows in the style guide (#24301A, spring):
# a shadow is never pure black.
SHADOW_TINT = (36, 48, 26)
SHADOW_ALPHA = 110
SHADOW_WIDTH_RATIO = 0.45  # semi-axis of the ellipse over the width of the body

MARGIN = 48  # left column with the reference bar
BAR_X = 20
BAR_WIDTH = 8
TICK_X = 12
TICK_END = MARGIN - 8


def ground_shadow(
    canvas: tuple[int, int], pivot: tuple[float, float], body_width: int
) -> np.ndarray:
    """A provisional soft ellipse under the pivot (RGBA, ``canvas`` = (height,
    width)). Its half-width is 45 % of the width of the body and its half-height
    half of that, as a circle on the ground looks in the isometric view; the
    alpha fades from the centre to the edge."""
    height, width = canvas
    layer = np.zeros((height, width, 4), dtype=np.uint8)
    layer[..., :3] = SHADOW_TINT
    radius_x = SHADOW_WIDTH_RATIO * body_width
    radius_y = radius_x / 2
    ys, xs = np.mgrid[0:height, 0:width]
    squared = ((xs + 0.5 - pivot[0]) / radius_x) ** 2 + ((ys + 0.5 - pivot[1]) / radius_y) ** 2
    layer[..., 3] = (SHADOW_ALPHA * np.clip(1.0 - squared, 0.0, 1.0)).astype(np.uint8)
    return layer


def composite(base: np.ndarray, top: np.ndarray) -> np.ndarray:
    """``top`` over ``base``, both RGBA with straight alpha; the result keeps the
    alpha of ``base`` combined with the one of ``top``."""
    top_alpha = top[..., 3:4].astype(np.float64) / 255.0
    base_alpha = base[..., 3:4].astype(np.float64) / 255.0
    out_alpha = top_alpha + base_alpha * (1.0 - top_alpha)
    weight = np.where(out_alpha > 0, 1.0 / np.where(out_alpha > 0, out_alpha, 1.0), 0.0)
    rgb = (
        top[..., :3] * top_alpha + base[..., :3] * base_alpha * (1.0 - top_alpha)
    ) * weight
    result = np.empty_like(base)
    result[..., :3] = np.rint(rgb).astype(np.uint8)
    result[..., 3] = np.rint(out_alpha[..., 0] * 255.0).astype(np.uint8)
    return result


def review_sheet(model: ExportedModel) -> np.ndarray:
    """The sheet of a model: a row per animation, a column per direction."""
    if not model.animations:
        raise _empty()
    rows = [(model, animation) for animation in model.animations]
    return _sheet(rows, model.directions)


def joint_sheet(models: Sequence[ExportedModel]) -> np.ndarray:
    """The models one under another (the first animation of each), with the
    directions of the first model; a direction a model lacks stays blank."""
    if not models or any(not model.animations for model in models):
        raise _empty()
    rows = [(model, model.animations[0]) for model in models]
    return _sheet(rows, models[0].directions)


def write_sheets(models: Sequence[ExportedModel], folder: Path | str) -> list[Path]:
    """Write the sheet of every model and, with more than one, the joint sheet.
    Returns the files written."""
    folder = Path(folder)
    folder.mkdir(parents=True, exist_ok=True)
    written = []
    for model in models:
        path = folder / f"{model.name}_sheet.png"
        write_png(path, review_sheet(model))
        written.append(path)
    if len(models) > 1:
        path = folder / "joint_sheet.png"
        write_png(path, joint_sheet(models))
        written.append(path)
    return written


# ---- helpers ------------------------------------------------------------


def _sheet(rows: list[tuple[ExportedModel, str]], directions: tuple[str, ...]) -> np.ndarray:
    # Models may have canvases of different sizes (512 for the animals, 1024 for
    # the player): every cell is as big as the biggest one and the smaller canvases
    # sit in its middle, where their pivot is, so that the ground line is shared.
    height = max(model.canvas[0] for model, _ in rows)
    width = max(model.canvas[1] for model, _ in rows)
    grounds = [
        _ground_line(model, animation, directions) + (height - model.canvas[0]) // 2
        for model, animation in rows
    ]
    # The pivot is at the centre of the canvas and the player is taller than the
    # half canvas above it, so every row gets headroom for the bar.
    headroom = max(0, PLAYER_HEIGHT_PX - min(grounds))
    row_height = headroom + height
    image = np.empty((len(rows) * row_height, MARGIN + len(directions) * width, 4), dtype=np.uint8)
    image[:] = BACKGROUND
    for row, ((model, animation), ground) in enumerate(zip(rows, grounds)):
        top = row * row_height + headroom
        _draw_bar(image, top, ground)
        for column, direction in enumerate(directions):
            if direction not in model.directions:
                continue
            left = MARGIN + column * width
            cell = _cell(model, animation, direction)
            high, wide = cell.shape[:2]
            y, x = top + (height - high) // 2, left + (width - wide) // 2
            image[y : y + high, x : x + wide] = cell
    return image


def _cell(model: ExportedModel, animation: str, direction: str) -> np.ndarray:
    height, width = model.canvas
    cell = np.empty((height, width, 4), dtype=np.uint8)
    cell[:] = BACKGROUND
    shadow = ground_shadow(
        (height, width),
        model.pivot(animation, direction, 0),
        model.body_width(animation, direction, 0),
    )
    return composite(composite(cell, shadow), model.frame(animation, direction, 0))


def _ground_line(model: ExportedModel, animation: str, directions: tuple[str, ...]) -> int:
    """Row, inside the cell, where the ground is: the pivot of the first
    direction the model has."""
    direction = next((d for d in directions if d in model.directions), model.directions[0])
    return int(round(model.pivot(animation, direction, 0)[1]))


def _draw_bar(image: np.ndarray, top: int, ground: int) -> None:
    """A vertical bar of the player's height standing on the ground line of the
    cell that starts at row ``top``, with a tick at every tile."""
    base = top + ground
    bar_top = base - PLAYER_HEIGHT_PX
    image[bar_top : base + 1, BAR_X : BAR_X + BAR_WIDTH] = BAR_COLOR
    for tile in range(PLAYER_TILES + 1):
        y = base - round(tile * TILE_HEIGHT_PX)
        image[y, TICK_X:TICK_END] = BAR_COLOR


def _empty() -> ExportError:
    return ExportError(
        "sheet.empty_model",
        "No hay ninguna animación de la que hacer una lámina.",
        exit_code=ExitCode.USAGE,
    )
