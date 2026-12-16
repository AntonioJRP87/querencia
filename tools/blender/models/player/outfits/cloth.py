"""What every outfit shares (spec 010f, T1). Pure Python: the pieces of cloth are
written over the raw body of a silhouette and moved by the same amount as the
body, so that they fit it. The outfit modules (``workwear.py``...) only hold
their numbers and use ``Cloth``; ``layout.outfit_of`` builds them per silhouette."""
from __future__ import annotations

from dataclasses import dataclass, replace

from common.parts import Part

MARGIN = 0.014  # tiles that a piece of cloth is thicker than the part it covers


MIN_LUMA_GAP = 22.0  # levels (0-255) between a colour and its darker tone, see ``with_gap``


def _srgb(value: float) -> float:
    return 255 * (12.92 * value if value <= 0.0031308 else 1.055 * value ** (1 / 2.4) - 0.055)


def luma(color) -> float:
    """The luminance (0-255, Rec. 709 weights on the sRGB value) of a linear colour: the same
    measure as the quality check of the flat blocks."""
    r, g, b = (_srgb(c) for c in color)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def with_gap(color, alt, gap: float = MIN_LUMA_GAP):
    """The darker tone ``alt`` of a colour, darkened if needed until it is ``gap`` levels of
    luminance below ``color``. The denoiser flattens the fine grain, so the patches of the
    second tone are what keeps a large dark surface from coming out flat (CI of the spec 010f,
    T6: coats and jackets of 12 levels failed the check of the flat blocks, a yellow one of 22
    passed)."""
    target = luma(color) - gap
    if target <= 0:
        raise ValueError("el color es demasiado oscuro para el contraste pedido")
    if luma(alt) <= target:
        return tuple(alt)
    low, high = 0.0, 1.0  # the factor that scales ``alt``
    for _ in range(40):
        middle = (low + high) / 2
        if luma(tuple(c * middle for c in alt)) > target:
            high = middle
        else:
            low = middle
    return tuple(round(c * low, 5) for c in alt)


@dataclass(frozen=True)
class Outfit:
    """One outfit on one silhouette: the collection of Blender, its pieces and
    the bone that each group of pieces follows."""

    id: str
    collection: str
    parts: list
    bones: dict
    loose: tuple = ()  # pieces that may stand further from the body (bibs, aprons, coats)

    def in_scene(self) -> "Outfit":
        """The same outfit with every piece named ``<id>_<name>``: the objects of
        Blender share one namespace, and two outfits have a ``ShirtTorso`` each."""
        prefix = f"{self.id}_"
        return Outfit(
            self.id,
            self.collection,
            [replace(p, name=prefix + p.name) for p in self.parts],
            {bone: tuple(prefix + n for n in names) for bone, names in self.bones.items()},
            tuple(prefix + n for n in self.loose),
        )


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

    def custom(self, body_part: str, name: str, color, kind: str, size, offset=(0.0, 0.0, 0.0)) -> Part:
        """A piece of any shape placed from the centre of a part of the body."""
        raw = self.raw[body_part]
        center = tuple(c + o for c, o in zip(raw.center, offset))
        return self.moved(Part(name, kind, center, tuple(size), color))

    def section(self, body_part: str, name: str, color, low: float, high: float, margin: float = MARGIN) -> Part:
        """The piece of a cylinder (a limb) between the fractions ``low`` and
        ``high`` of its length, from the bottom (0) to the top (1)."""
        raw = self.raw[body_part]
        if raw.kind != "cylinder":
            raise ValueError(f"{body_part} no es un cilindro")
        if not 0.0 <= low < high <= 1.0:
            raise ValueError("la sección va de 0 a 1 de abajo arriba")
        depth = 2 * raw.size[2]
        bottom = raw.center[2] - raw.size[2]
        centre_z = bottom + depth * (low + high) / 2
        size = (raw.size[0] + margin, raw.size[1] + margin, depth * (high - low) / 2)
        return self.moved(Part(name, "cylinder", (raw.center[0], raw.center[1], centre_z), size, color))
