"""What every outfit shares (spec 010f, T1). Pure Python: the pieces of cloth are
written over the raw body of a silhouette and moved by the same amount as the
body, so that they fit it. The outfit modules (``workwear.py``...) only hold
their numbers and use ``Cloth``; ``layout.outfit_of`` builds them per silhouette."""
from __future__ import annotations

from dataclasses import dataclass, replace

from common.parts import Part

MARGIN = 0.014  # tiles that a piece of cloth is thicker than the part it covers


END_OVERSHOOT = 0.004  # tiles a section goes past the end of the limb it reaches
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


GRAIN_BASE = 0.3  # the patch contrast of the other materials of the player
GRAIN_CAP = 0.65  # the grain never darkens a piece more than this share
GRAIN_LUMA_STEP = 20.0  # levels of luminance that the grain must move a colour by


def grain_contrast(color, step: float = GRAIN_LUMA_STEP, base: float = GRAIN_BASE, cap: float = GRAIN_CAP) -> float:
    """How strongly the sharp grain of the material darkens ``color`` (a share between ``base`` and
    ``cap``): the least that moves its luminance by ``step`` levels. The grain multiplies the colour
    in linear light, so a dark red or blue moves its luminance much less than a yellow (the CI of
    the spec 010f, T6: coats and jackets came out as flat blocks)."""
    def moved(contrast):
        return luma(color) - luma(tuple(c * (1.0 - contrast) for c in color))

    if moved(base) >= step:
        return base
    if moved(cap) < step:
        return cap
    low, high = base, cap
    for _ in range(40):
        middle = (low + high) / 2
        if moved(middle) < step:
            low = middle
        else:
            high = middle
    return round(high, 4)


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
        # Where the piece reaches the end of the limb its cap would lie in the plane of the cap of
        # the body (a holdout): it flickers black. It goes a little past it instead.
        start = bottom + depth * low - (END_OVERSHOOT if low == 0.0 else 0.0)
        end = bottom + depth * high + (END_OVERSHOOT if high == 1.0 else 0.0)
        centre_z = (start + end) / 2
        size = (raw.size[0] + margin, raw.size[1] + margin, (end - start) / 2)
        return self.moved(Part(name, "cylinder", (raw.center[0], raw.center[1], centre_z), size, color))
