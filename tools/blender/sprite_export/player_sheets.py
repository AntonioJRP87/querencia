"""Review sheets and GIF of the player (spec 010, RF-12).

The art director approves the player from these images:

- the sheet of hairstyles (each one in each hair colour, on each silhouette,
  with the first outfit), the sheet of outfits (each one on each silhouette,
  with the first hairstyle) and the sheet of skin tones (each one on each
  silhouette);
- the sheet of every layer: all its animations in the 8 directions;
- a GIF of the default look in every animation, facing ``s`` and ``ne``, on every
  silhouette (the default one is ``player_default_…``, the others ``player_<silhouette>_…``);
- the sheet of animations of each silhouette (every animation, 6 poses facing ``s``
  and 6 facing ``ne``) and the sheet that sets the silhouettes side by side.

Frames are composed with ``compose`` (the rule of the game) and tinted with
``ramp``. The canvas of the player is 1024 px, so every cell is cropped to a
window around the pivot. Layers or variants that are not exported yet (the
pilot has a few) are left blank and named in the list of what is missing.
"""
from __future__ import annotations

from dataclasses import dataclass, field, replace
from pathlib import Path
from typing import Mapping, Sequence

import numpy as np

from . import compose, gifs
from .errors import ExitCode, ExportError
from .exported import ExportedModel
from .player_index import FACINGS, Catalog
from .png_io import write_png
from .sheet import BACKGROUND

# The window of a cell, around the pivot: the player is 2 tiles (314 px) tall.
WINDOW_WIDTH = 320
WINDOW_ABOVE = 360
WINDOW_BELOW = 40
CELL_HEIGHT = WINDOW_ABOVE + WINDOW_BELOW

SHEET_ANIMATION = "idle"
SHEET_DIRECTION = "s"
GIF_DIRECTIONS = ("s", "ne")
# The animations in which the player is wider than a cell (lying down): the window is centred
# on the body instead of on the pivot, in the sheets and the GIF only (the game uses the pivot).
CENTRED_ANIMATIONS = ("sleep",)
SHEET_POSES = 6  # frames of an animation shown in the sheet of animations


@dataclass(frozen=True)
class Look:
    """A look: the options of the catalog that make a player."""

    silhouette: str
    skin_tone: str
    hairstyle: str
    hair_color: str
    outfit: str
    tool: str | None = None


@dataclass(frozen=True)
class Options:
    """What the sheets take from the catalog besides ``player_index.Catalog``:
    the ramps and the look by default."""

    skin_tones: Mapping[str, list]
    hair_colors: Mapping[str, list]
    default_look: Look


@dataclass
class Review:
    """The images of the review, by file name, and what is missing."""

    images: dict[str, np.ndarray] = field(default_factory=dict)
    gifs: dict[str, bytes] = field(default_factory=dict)
    missing: list[str] = field(default_factory=list)


def read_options(data: object) -> Options:
    """The ramps and the default look of a catalog that has passed
    ``player_index.parse_catalog``."""
    try:
        skin = {item["id"]: [_colour(c) for c in item["ramp"]] for item in data["skinTones"]}
        hair = {item["id"]: [_colour(c) for c in item["ramp"]] for item in data["hairColors"]}
        look = data["defaultLook"]
        default = Look(look["silhouette"], look["skinTone"], look["hairstyle"], look["hairColor"], look["outfit"])
    except (KeyError, TypeError, ValueError, IndexError) as error:
        raise ExportError(
            "player_sheets.catalog_invalid",
            f"El catálogo no tiene las rampas o el aspecto por defecto: {error!r}.",
            exit_code=ExitCode.USAGE,
        ) from error
    return Options(skin, hair, default)


def review(
    layers: Mapping[str, ExportedModel], catalog: Catalog, options: Options
) -> Review:
    """Every sheet and GIF that the exported ``layers`` (by model name) allow."""
    result = Review()
    session = _Session(layers, result)
    silhouettes = [s for s in catalog.silhouettes if f"player-body-{s}" in layers]
    for s in catalog.silhouettes:
        if s not in silhouettes:
            result.missing.append(f"falta la capa player-body-{s}")
    base = options.default_look

    if silhouettes:
        result.images["hairstyles_sheet.png"] = session.grid(
            [
                [
                    session.look_cell(
                        Look(s, base.skin_tone, hairstyle, color, catalog.outfits[0]), options
                    )
                    for s in silhouettes
                    for color in options.hair_colors
                ]
                for hairstyle in catalog.hairstyles
            ]
        )
        result.images["outfits_sheet.png"] = session.grid(
            [
                [
                    session.look_cell(
                        Look(s, base.skin_tone, catalog.hairstyles[0], base.hair_color, outfit), options
                    )
                    for outfit in catalog.outfits
                ]
                for s in silhouettes
            ]
        )
        result.images["skin_tones_sheet.png"] = session.grid(
            [
                [
                    session.look_cell(
                        Look(s, tone, catalog.hairstyles[0], base.hair_color, catalog.outfits[0]), options
                    )
                    for tone in options.skin_tones
                ]
                for s in silhouettes
            ]
        )
        for s in silhouettes:
            result.images[f"animations_{s}_sheet.png"] = session.animation_sheet(
                Look(s, base.skin_tone, base.hairstyle, base.hair_color, base.outfit), catalog, options
            )
        if len(silhouettes) > 1:
            result.images["silhouettes_sheet.png"] = session.silhouette_sheet(silhouettes, base, catalog, options)
    for model in layers.values():
        sheet = _layer_sheet(model)
        if sheet is not None:
            result.images[f"{model.name}_sheet.png"] = sheet
    for s in silhouettes:
        _gifs(session, catalog, options, result, s)
    result.missing = sorted(set(result.missing))
    return result


def write_review(result: Review, folder: Path | str) -> list[Path]:
    """Writes the images and the GIF of the review; returns the files."""
    folder = Path(folder)
    folder.mkdir(parents=True, exist_ok=True)
    written = []
    for name, image in sorted(result.images.items()):
        write_png(folder / name, image)
        written.append(folder / name)
    for name, data in sorted(result.gifs.items()):
        (folder / name).write_bytes(data)
        written.append(folder / name)
    return written


# ---- helpers ------------------------------------------------------------


class _Session:
    """Composes the cells of a look, noting what the layers lack."""

    def __init__(self, layers: Mapping[str, ExportedModel], result: Review) -> None:
        self.layers = layers
        self.result = result

    def look_cell(self, look: Look, options: Options, animation: str = SHEET_ANIMATION,
                  direction: str = SHEET_DIRECTION, index: int = 0) -> np.ndarray | None:
        """The look composed in a frame, cropped; None without its body."""
        body = f"player-body-{look.silhouette}"
        wanted = [
            ("body", body),
            ("features", f"player-features-{look.silhouette}"),
            ("outfit", f"player-outfit-{look.outfit}-{look.silhouette}"),
            ("hair", f"player-hair-{look.hairstyle}-{look.silhouette}"),
        ]
        if look.tool is not None:
            wanted.append(("tool", f"player-tool-{look.tool}"))
        found = [(kind, self.layers[name]) for kind, name in wanted if self._has(name, animation, direction)]
        if not any(kind == "body" for kind, _ in found):
            return None
        # The layers are cropped before they are composed: a canvas of 1024 px
        # per layer and cell would make the sheets very slow.
        pivot = found[0][1].pivot(animation, direction, index)
        if animation in CENTRED_ANIMATIONS:
            pivot = _centred(found[0][1].frame(animation, direction, index), pivot)
        pieces = [
            compose.Piece(kind, _crop(model.frame(animation, direction, index), pivot), model.depth(animation, direction, index))
            for kind, model in found
        ]
        ramps = {"body": options.skin_tones[look.skin_tone], "hair": options.hair_colors[look.hair_color]}
        return compose.compose(pieces, ramps=ramps, shape=(CELL_HEIGHT, WINDOW_WIDTH))

    def _has(self, name: str, animation: str, direction: str) -> bool:
        model = self.layers.get(name)
        if model is None:
            self.result.missing.append(f"falta la capa {name}")
            return False
        if direction not in model.animation_directions(animation):
            self.result.missing.append(f"{name}: falta {animation} en la dirección {direction}")
            return False
        return True

    def animation_sheet(self, look: Look, catalog: Catalog, options: Options) -> np.ndarray:
        """Every animation (a row) of a look: ``SHEET_POSES`` poses facing ``s``
        and as many facing ``ne``, from the first frame to the last."""
        body = self.layers[f"player-body-{look.silhouette}"]
        rows = []
        for spec in catalog.animations:
            with_tool = replace(look, tool=spec.tools[0] if spec.tools else None)
            row: list[np.ndarray | None] = []
            for direction in GIF_DIRECTIONS:
                count = body.frame_count(spec.name, direction) if direction in body.animation_directions(spec.name) else 0
                indexes = _poses(count)
                row += [self.look_cell(with_tool, options, spec.name, direction, i) for i in indexes]
                row += [None] * (SHEET_POSES - len(indexes))
            rows.append(row)
        return self.grid(rows)

    def silhouette_sheet(self, silhouettes: Sequence[str], base: Look, catalog: Catalog, options: Options) -> np.ndarray:
        """Every animation (a row) at its middle frame, the silhouettes side by
        side: ``s`` of each one and then ``ne`` of each one."""
        rows = []
        for spec in catalog.animations:
            row: list[np.ndarray | None] = []
            for direction in GIF_DIRECTIONS:
                for s in silhouettes:
                    body = self.layers[f"player-body-{s}"]
                    count = body.frame_count(spec.name, direction) if direction in body.animation_directions(spec.name) else 0
                    look = Look(s, base.skin_tone, base.hairstyle, base.hair_color, base.outfit, spec.tools[0] if spec.tools else None)
                    row.append(self.look_cell(look, options, spec.name, direction, count // 2) if count else None)
            rows.append(row)
        return self.grid(rows)

    @staticmethod
    def grid(rows: Sequence[Sequence[np.ndarray | None]]) -> np.ndarray:
        """The cells in rows and columns over the background; a blank cell is
        left as the background."""
        columns = max(len(row) for row in rows)
        image = np.empty((len(rows) * CELL_HEIGHT, columns * WINDOW_WIDTH, 4), dtype=np.uint8)
        image[:] = BACKGROUND
        for r, row in enumerate(rows):
            for c, cell in enumerate(row):
                if cell is not None:
                    y, x = r * CELL_HEIGHT, c * WINDOW_WIDTH
                    _blend(image[y : y + CELL_HEIGHT, x : x + WINDOW_WIDTH], cell)
        return image


def _layer_sheet(model: ExportedModel) -> np.ndarray | None:
    """Every animation of a layer (a row) in the 8 directions (a column)."""
    if not model.animations:
        return None
    rows = []
    for animation in model.animations:
        have = model.animation_directions(animation)
        row = []
        for direction in FACINGS:
            if direction in have and model.frame_count(animation, direction) > 0:
                frame = model.frame(animation, direction, 0)
                row.append(_crop(frame, model.pivot(animation, direction, 0)))
            else:
                row.append(None)
        rows.append(row)
    return _Session.grid(rows)


def _poses(count: int) -> list[int]:
    """``SHEET_POSES`` frames spread from the first to the last of ``count``
    (fewer if the animation has fewer frames)."""
    if count <= 0:
        return []
    if count <= SHEET_POSES:
        return list(range(count))
    return [round(i * (count - 1) / (SHEET_POSES - 1)) for i in range(SHEET_POSES)]


def _gifs(session: _Session, catalog: Catalog, options: Options, result: Review, silhouette: str) -> None:
    """A GIF per animation and direction (s, ne) of the default look on a silhouette."""
    base = options.default_look
    body = session.layers[f"player-body-{silhouette}"]
    prefix = "player_default" if silhouette == base.silhouette else f"player_{silhouette}"
    for spec in catalog.animations:
        for direction in GIF_DIRECTIONS:
            if direction not in body.animation_directions(spec.name):
                result.missing.append(f"player-body-{silhouette}: falta {spec.name} en la dirección {direction}")
                continue
            look = Look(silhouette, base.skin_tone, base.hairstyle, base.hair_color, base.outfit,
                        spec.tools[0] if spec.tools else None)
            frames = []
            for index in range(body.frame_count(spec.name, direction)):
                cell = session.look_cell(look, options, spec.name, direction, index)
                frames.append(_on_background(cell) if cell is not None else _on_background(None))
            result.gifs[f"{prefix}_{spec.name}_{direction}.gif"] = gifs.encode_gif(frames, catalog.fps)


def _on_background(cell: np.ndarray | None) -> np.ndarray:
    """A cell over the opaque background; ``None`` is a blank cell."""
    background = np.empty((CELL_HEIGHT, WINDOW_WIDTH, 4), dtype=np.uint8)
    background[:] = BACKGROUND
    if cell is not None:
        _blend(background, cell)
    return background


def _blend(target: np.ndarray, cell: np.ndarray) -> None:
    """Draws ``cell`` over the opaque ``target`` (a view), in place and only
    inside the box where the cell has something: the sheets have thousands of
    cells and most of each one is empty."""
    rows = np.flatnonzero(cell[..., 3].any(axis=1))
    columns = np.flatnonzero(cell[..., 3].any(axis=0))
    if rows.size == 0:
        return
    window = (slice(rows[0], rows[-1] + 1), slice(columns[0], columns[-1] + 1))
    top = cell[window]
    alpha = top[..., 3:4].astype(np.uint16)
    below = target[window][..., :3].astype(np.uint16)
    target[window][..., :3] = ((top[..., :3].astype(np.uint16) * alpha + below * (255 - alpha) + 127) // 255).astype(np.uint8)


def _centred(image: np.ndarray, pivot: tuple[float, float]) -> tuple[float, float]:
    """The pivot moved to where the window shows everything the frame draws: its
    middle sideways and its lowest point a few pixels above the bottom."""
    columns = np.flatnonzero(image[..., 3].any(axis=0))
    rows = np.flatnonzero(image[..., 3].any(axis=1))
    if columns.size == 0:
        return pivot
    bottom = rows[-1] + 1
    return ((columns[0] + columns[-1] + 1) / 2.0, max(pivot[1], bottom - (WINDOW_BELOW - 20)))


def _crop(image: np.ndarray, pivot: tuple[float, float]) -> np.ndarray:
    """The window of a cell around the pivot, with transparency where the
    window leaves the canvas."""
    x0 = int(round(pivot[0])) - WINDOW_WIDTH // 2
    y0 = int(round(pivot[1])) - WINDOW_ABOVE
    out = np.zeros((CELL_HEIGHT, WINDOW_WIDTH, 4), dtype=np.uint8)
    height, width = image.shape[:2]
    sx0, sy0 = max(x0, 0), max(y0, 0)
    sx1, sy1 = min(x0 + WINDOW_WIDTH, width), min(y0 + CELL_HEIGHT, height)
    if sx1 > sx0 and sy1 > sy0:
        out[sy0 - y0 : sy1 - y0, sx0 - x0 : sx1 - x0] = image[sy0:sy1, sx0:sx1]
    return out


def _colour(value: str) -> tuple[int, int, int]:
    if not (isinstance(value, str) and len(value) == 7 and value[0] == "#"):
        raise ValueError(value)
    number = int(value[1:], 16)
    return (number >> 16) & 255, (number >> 8) & 255, number & 255
