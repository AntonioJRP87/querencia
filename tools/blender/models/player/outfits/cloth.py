"""What every outfit shares (spec 010f, T1). Pure Python: the pieces of cloth are
written over the raw body of a silhouette and moved by the same amount as the
body, so that they fit it. The outfit modules (``workwear.py``...) only hold
their numbers and use ``Cloth``; ``layout.outfit_of`` builds them per silhouette."""
from __future__ import annotations

from dataclasses import dataclass, replace

from common.parts import Part

MARGIN = 0.014  # tiles that a piece of cloth is thicker than the part it covers


@dataclass(frozen=True)
class Outfit:
    """One outfit on one silhouette: the collection of Blender, its pieces and
    the bone that each group of pieces follows."""

    id: str
    collection: str
    parts: list
    bones: dict


def collection_name(outfit_id: str) -> str:
    return f"Outfit_{outfit_id}"


class Cloth:
    """The raw body of a silhouette and the shift that puts it at the centre of
    its base: the pieces of cloth are made with ``over``."""

    def __init__(self, raw_body, shift):
        self.raw = {part.name: part for part in raw_body}
        self.shift = shift

    def moved(self, part: Part) -> Part:
        return replace(part, center=tuple(round(c + d, 9) for c, d in zip(part.center, self.shift)))

    def over(self, body_part: str, name: str, color, margin: float = MARGIN, lift: float = 0.0) -> Part:
        """A piece that wraps a part of the body, ``margin`` tiles thicker
        (``lift`` raises it, so that a sole does not go under the floor)."""
        raw = self.raw[body_part]
        center = (raw.center[0], raw.center[1], raw.center[2] + lift)
        return self.moved(Part(name, raw.kind, center, tuple(s + margin for s in raw.size), color))
