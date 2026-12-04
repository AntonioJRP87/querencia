"""MaxRects packing of frames into atlases (spec 006, RF-17, RF-27, RF-28).

The packer only works with sizes. Every frame gets a margin of ``margin``
pixels on each side (the atlas composer fills it by extruding the frame's
edge), frames are never rotated, and an atlas is never bigger than
``max_size``. When a frame does not fit in any open atlas a new one is opened,
so a model may use several atlases.

To use as few atlases as possible, the layout is built with every combination
of three placement heuristics and three orderings, and the best one wins: the
fewest atlases, then the smallest total area, then the first in the fixed list
of strategies. The result is deterministic for a given input.
"""
from __future__ import annotations

from dataclasses import dataclass
from typing import Iterable

from .errors import ExitCode, ExportError

# Placement heuristics: best short side fit, best area fit, bottom-left.
HEURISTICS = ("bssf", "baf", "bl")
# Orderings: biggest area first, tallest first, the order given.
ORDERS = ("area", "height", "input")

Rect = tuple[int, int, int, int]  # x, y, width, height


@dataclass(frozen=True)
class PackItem:
    """A frame to pack: its name and its trimmed size, without the margin."""

    key: str
    width: int
    height: int


@dataclass(frozen=True)
class Placement:
    """Where a frame went: the atlas and the top-left corner of the frame
    itself (the margin lies around it)."""

    atlas: int
    x: int
    y: int
    width: int
    height: int


@dataclass(frozen=True)
class AtlasSize:
    width: int
    height: int


@dataclass(frozen=True)
class PackResult:
    atlases: tuple[AtlasSize, ...]
    placements: dict[str, Placement]
    strategy: tuple[str, str]  # (heuristic, order) that won


def pack(items: Iterable[PackItem], max_size: int, margin: int) -> PackResult:
    """The best layout over all strategies."""
    items = list(items)
    _validate(items, max_size, margin)
    best: PackResult | None = None
    best_key: tuple[int, int, int] | None = None
    rank = 0
    for heuristic in HEURISTICS:
        for order in ORDERS:
            result = _pack(items, max_size, margin, heuristic, order)
            area = sum(a.width * a.height for a in result.atlases)
            key = (len(result.atlases), area, rank)
            if best_key is None or key < best_key:
                best, best_key = result, key
            rank += 1
    assert best is not None
    return best


def pack_once(
    items: Iterable[PackItem], max_size: int, margin: int, heuristic: str, order: str
) -> PackResult:
    """The layout of one strategy (used by ``pack`` and by tests)."""
    if heuristic not in HEURISTICS:
        raise ValueError(f"unknown heuristic {heuristic!r}")
    if order not in ORDERS:
        raise ValueError(f"unknown order {order!r}")
    items = list(items)
    _validate(items, max_size, margin)
    return _pack(items, max_size, margin, heuristic, order)


# ---- validation ----------------------------------------------------------------


def _is_int(value: object) -> bool:
    return isinstance(value, int) and not isinstance(value, bool)


def _validate(items: list[PackItem], max_size: int, margin: int) -> None:
    if not _is_int(max_size) or not _is_int(margin) or margin < 0 or 2 * margin >= max_size:
        raise ExportError(
            "packer.invalid_limits",
            "El tamaño máximo del atlas y el margen no son válidos.",
            exit_code=ExitCode.RENDER,
            max_size=max_size,
            margin=margin,
        )
    seen: set[str] = set()
    for item in items:
        if (
            not isinstance(item.key, str)
            or not item.key
            or not _is_int(item.width)
            or not _is_int(item.height)
            or item.width < 1
            or item.height < 1
        ):
            raise ExportError(
                "packer.invalid_item",
                "Un fotograma debe tener nombre y un tamaño de al menos 1 × 1 píxeles.",
                exit_code=ExitCode.RENDER,
                frame=item.key,
                width=item.width,
                height=item.height,
            )
        if item.key in seen:
            raise ExportError(
                "packer.invalid_item",
                "Hay dos fotogramas con el mismo nombre.",
                exit_code=ExitCode.RENDER,
                frame=item.key,
            )
        seen.add(item.key)
    for item in sorted(items, key=lambda i: i.key):
        if item.width + 2 * margin > max_size or item.height + 2 * margin > max_size:
            raise ExportError(
                "packer.frame_too_big",
                f"El fotograma, con su margen de {margin} px, no cabe en un atlas de "
                f"{max_size} × {max_size} px.",
                exit_code=ExitCode.RENDER,
                frame=item.key,
                size=f"{item.width}x{item.height}",
            )


# ---- one strategy --------------------------------------------------------------


def _ordered(items: list[PackItem], order: str, margin: int) -> list[PackItem]:
    if order == "area":
        return sorted(items, key=lambda i: (-(i.width * i.height), -i.height, i.key))
    if order == "height":
        return sorted(items, key=lambda i: (-i.height, -i.width, i.key))
    return list(items)


def _pack(
    items: list[PackItem], max_size: int, margin: int, heuristic: str, order: str
) -> PackResult:
    bins: list[_Bin] = []
    placements: dict[str, Placement] = {}
    for item in _ordered(items, order, margin):
        width = item.width + 2 * margin
        height = item.height + 2 * margin
        position = None
        index = -1
        for index, candidate in enumerate(bins):
            position = candidate.find(width, height, heuristic)
            if position is not None:
                break
        if position is None:
            bins.append(_Bin(max_size))
            index = len(bins) - 1
            position = bins[index].find(width, height, heuristic)
        assert position is not None  # a frame that passed validation always fits an empty atlas
        x, y = position
        bins[index].place(x, y, width, height)
        placements[item.key] = Placement(index, x + margin, y + margin, item.width, item.height)
    atlases = tuple(
        AtlasSize(
            min(max_size, _round_up_to_four(b.used_width)),
            min(max_size, _round_up_to_four(b.used_height)),
        )
        for b in bins
    )
    return PackResult(atlases, placements, (heuristic, order))


def _round_up_to_four(value: int) -> int:
    return (value + 3) // 4 * 4


class _Bin:
    """One atlas: the list of maximal free rectangles."""

    def __init__(self, size: int) -> None:
        self.free: list[Rect] = [(0, 0, size, size)]
        self.used_width = 0
        self.used_height = 0

    def find(self, width: int, height: int, heuristic: str) -> tuple[int, int] | None:
        """The best corner for a rectangle, or None when it does not fit."""
        best: tuple[tuple[int, int], int, int] | None = None
        for fx, fy, fw, fh in self.free:
            if width > fw or height > fh:
                continue
            leftover_w, leftover_h = fw - width, fh - height
            if heuristic == "bssf":
                score = (min(leftover_w, leftover_h), max(leftover_w, leftover_h))
            elif heuristic == "baf":
                score = (fw * fh - width * height, min(leftover_w, leftover_h))
            else:  # "bl"
                score = (fy + height, fx)
            candidate = (score, fy, fx)
            if best is None or candidate < best:
                best = candidate
        if best is None:
            return None
        return best[2], best[1]

    def place(self, x: int, y: int, width: int, height: int) -> None:
        """Take a rectangle out of the free space."""
        taken: Rect = (x, y, width, height)
        kept: list[Rect] = []
        fresh: list[Rect] = []
        for free in self.free:
            if _intersects(free, taken):
                fresh.extend(_split(free, taken))
            else:
                kept.append(free)
        fresh = list(dict.fromkeys(fresh))
        for piece in fresh:
            if any(_contains(other, piece) for other in kept):
                continue
            if any(other != piece and _contains(other, piece) for other in fresh):
                continue
            kept.append(piece)
        self.free = kept
        self.used_width = max(self.used_width, x + width)
        self.used_height = max(self.used_height, y + height)


def _intersects(a: Rect, b: Rect) -> bool:
    ax, ay, aw, ah = a
    bx, by, bw, bh = b
    return ax < bx + bw and bx < ax + aw and ay < by + bh and by < ay + ah


def _contains(outer: Rect, inner: Rect) -> bool:
    ox, oy, ow, oh = outer
    ix, iy, iw, ih = inner
    return ox <= ix and oy <= iy and ox + ow >= ix + iw and oy + oh >= iy + ih


def _split(free: Rect, taken: Rect) -> list[Rect]:
    """The maximal pieces of ``free`` left after taking ``taken`` out of it."""
    fx, fy, fw, fh = free
    tx, ty, tw, th = taken
    pieces: list[Rect] = []
    if tx > fx:
        pieces.append((fx, fy, tx - fx, fh))
    if tx + tw < fx + fw:
        pieces.append((tx + tw, fy, fx + fw - (tx + tw), fh))
    if ty > fy:
        pieces.append((fx, fy, fw, ty - fy))
    if ty + th < fy + fh:
        pieces.append((fx, ty + th, fw, fy + fh - (ty + th)))
    return pieces
