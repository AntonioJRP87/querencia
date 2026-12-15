"""The box of a frame that is worth rendering (spec 010, RNF-3).

A layer of the player fills a small part of its 1024 px canvas. Blender can
render only a rectangle of it (a border render), which is much cheaper, as long
as the rectangle holds everything the layer draws. The rectangle is worked out
without rendering: the points of the model are projected into the canvas and
the box that holds them, with a margin, is the box to render. These are the pure
rules; the projection of the points needs Blender (``blender_scene``).

Coordinates are pixels of the canvas with the origin at the top left; a box is
``[x0, x1)`` by ``[y0, y1)``, like ``trim.alpha_box``.
"""
from __future__ import annotations

import math
from dataclasses import dataclass
from typing import Iterable

import numpy as np

from .errors import ExportError
from .png_io import require_rgba


@dataclass(frozen=True)
class RenderBox:
    """A rectangle of the canvas, already cut to it."""

    x0: int
    y0: int
    x1: int
    y1: int
    canvas: int

    @property
    def width(self) -> int:
        return max(0, self.x1 - self.x0)

    @property
    def height(self) -> int:
        return max(0, self.y1 - self.y0)

    @property
    def empty(self) -> bool:
        return self.width == 0 or self.height == 0

    @property
    def area_fraction(self) -> float:
        """The part of the canvas the box covers (what is left to render)."""
        return self.width * self.height / (self.canvas * self.canvas)

    def border_fractions(self) -> tuple[float, float, float, float]:
        """(min_x, min_y, max_x, max_y) as Blender's border render wants them:
        fractions of the canvas with the origin at the BOTTOM left."""
        c = self.canvas
        return (self.x0 / c, 1.0 - self.y1 / c, self.x1 / c, 1.0 - self.y0 / c)

    def contains(self, alpha_box: tuple[int, int, int, int] | None) -> bool:
        """Whether the painted box of a frame (``trim.alpha_box``) is inside; an
        empty frame is inside any box."""
        return self.spill(alpha_box) == 0

    def spill(self, alpha_box: tuple[int, int, int, int] | None) -> int:
        """How many pixels the painted box leaves this box, at the worst side."""
        if alpha_box is None:
            return 0
        x0, y0, x1, y1 = alpha_box
        return max(0, self.x0 - x0, self.y0 - y0, x1 - self.x1, y1 - self.y1)


def clipped_sides(image: np.ndarray, box: RenderBox, alpha_floor: float) -> tuple[str, ...]:
    """The sides of ``box`` that cut the drawing: painted pixels (alpha at or above
    ``alpha_floor``, 0 to 1) on the outer row or column of the box, where the box
    is not the edge of the canvas. A border render leaves what is outside the box
    transparent, so a drawing that reaches the edge of the box was clipped."""
    require_rgba(image)
    if box.empty:
        return ()
    limit = alpha_floor * 255.0
    alpha = image[:, :, 3].astype(np.float64)

    def painted(rows: slice, columns: slice) -> bool:
        return bool((alpha[rows, columns] >= max(limit, 1.0)).any())

    found = []
    if box.y0 > 0 and painted(slice(box.y0, box.y0 + 1), slice(box.x0, box.x1)):
        found.append("top")
    if box.y1 < box.canvas and painted(slice(box.y1 - 1, box.y1), slice(box.x0, box.x1)):
        found.append("bottom")
    if box.x0 > 0 and painted(slice(box.y0, box.y1), slice(box.x0, box.x0 + 1)):
        found.append("left")
    if box.x1 < box.canvas and painted(slice(box.y0, box.y1), slice(box.x1 - 1, box.x1)):
        found.append("right")
    return tuple(found)


def box_from_points(points: Iterable[tuple[float, float]], *, canvas: int, margin: int) -> RenderBox:
    """The box that holds ``points`` (pixels of the canvas), ``margin`` pixels
    wider on every side and cut to the canvas. It is empty if nothing lands in
    the canvas."""
    if canvas < 1 or margin < 0:
        raise ExportError(
            "render_box.invalid",
            "El lienzo debe ser positivo y el margen no puede ser negativo.",
            canvas=canvas,
            margin=margin,
        )
    xs, ys = [], []
    for x, y in points:
        if not (math.isfinite(x) and math.isfinite(y)):
            raise ExportError("render_box.invalid", "Un punto proyectado no es un número finito.", x=x, y=y)
        xs.append(x)
        ys.append(y)
    if not xs:
        raise ExportError("render_box.no_points", "No hay puntos que proyectar: no se puede calcular el recuadro.")
    x0 = max(0, math.floor(min(xs)) - margin)
    y0 = max(0, math.floor(min(ys)) - margin)
    x1 = min(canvas, math.ceil(max(xs)) + margin)
    y1 = min(canvas, math.ceil(max(ys)) + margin)
    if x1 <= x0 or y1 <= y0:
        return RenderBox(0, 0, 0, 0, canvas)
    return RenderBox(x0, y0, x1, y1, canvas)
