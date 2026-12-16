"""The garments that the outfits share (spec 010f, T2). Pure Python: each one
returns a ``Group`` (pieces and the bone that each follows) written over the
body with ``Cloth``; ``assemble`` joins the groups of an outfit. The pieces are
rigid: a long garment is split by bone (trunk and one piece per leg) so that it
does not cross the legs when they swing."""
from __future__ import annotations

from dataclasses import dataclass, field

from player.outfits.cloth import MARGIN, Cloth, Outfit, collection_name

SIDES = (("L", "l"), ("R", "r"))
OVER = MARGIN * 2  # a garment worn over another one (a bib over a shirt)


@dataclass
class Group:
    parts: list = field(default_factory=list)
    bones: dict = field(default_factory=dict)

    def add(self, bone: str, part) -> None:
        self.parts.append(part)
        self.bones[bone] = self.bones.get(bone, ()) + (part.name,)


def assemble(outfit_id: str, *groups: Group, loose=()) -> Outfit:
    parts, bones = [], {}
    for group in groups:
        parts += group.parts
        for bone, names in group.bones.items():
            bones[bone] = bones.get(bone, ()) + names
    names = [p.name for p in parts]
    if len(set(names)) != len(names):
        raise ValueError(f"{outfit_id}: hay piezas con el mismo nombre")
    return Outfit(outfit_id, collection_name(outfit_id), parts, bones, tuple(loose))


def shirt(cloth: Cloth, color, *, long_sleeves: bool = False) -> Group:
    """The shirt: trunk and sleeves (to the wrist if ``long_sleeves``)."""
    group = Group()
    group.add("body", cloth.over("Torso", "ShirtTorso", color))
    for suffix, side in SIDES:
        group.add(f"arm_{side}", cloth.over(f"UpperArm{suffix}", f"ShirtSleeve{suffix}", color))
        if long_sleeves:
            group.add(f"arm_{side}", cloth.over(f"Forearm{suffix}", f"ShirtCuff{suffix}", color))
    return group


def trousers(cloth: Cloth, color) -> Group:
    group = Group()
    group.add("body", cloth.over("Pelvis", "TrousersPelvis", color))
    for suffix, side in SIDES:
        group.add(f"leg_{side}", cloth.over(f"Thigh{suffix}", f"TrousersThigh{suffix}", color))
        group.add(f"leg_{side}", cloth.over(f"Shin{suffix}", f"TrousersShin{suffix}", color))
    return group


def shorts(cloth: Cloth, color) -> Group:
    """Short trousers: the pelvis and the thighs down to the knee."""
    group = Group()
    group.add("body", cloth.over("Pelvis", "ShortsPelvis", color))
    for suffix, side in SIDES:
        group.add(f"leg_{side}", cloth.section(f"Thigh{suffix}", f"ShortsLeg{suffix}", color, 0.0, 1.0))
    return group


def boots(cloth: Cloth, color) -> Group:
    """Low boots: the foot, a little thicker and lifted off the floor."""
    group = Group()
    for suffix, side in SIDES:
        group.add(f"leg_{side}", cloth.over(f"Foot{suffix}", f"Boot{suffix}", color, MARGIN, MARGIN))
    return group


def sandals(cloth: Cloth, sole, strap) -> Group:
    """A flat sole under each foot and a band across the instep."""
    group = Group()
    for suffix, side in SIDES:
        foot = cloth.raw[f"Foot{suffix}"]
        group.add(
            f"leg_{side}",
            cloth.custom(
                f"Foot{suffix}", f"Sole{suffix}", sole, "ellipsoid",
                (foot.size[0] + 0.008, foot.size[1] + 0.008, 0.018), (0.0, 0.0, -foot.size[2] + 0.018),
            ),
        )
        group.add(
            f"leg_{side}",
            cloth.custom(
                f"Foot{suffix}", f"Strap{suffix}", strap, "ellipsoid",
                (foot.size[0] + 0.006, 0.03, foot.size[2] + 0.006), (0.0, -0.01, 0.006),
            ),
        )
    return group


def bib(cloth: Cloth, color, *, pocket=None) -> Group:
    """A bib on the chest with two straps over the shoulders (and a pocket)."""
    torso = cloth.raw["Torso"]
    tx, ty, tz = torso.size
    group = Group()
    group.add(
        "body",
        cloth.custom("Torso", "BibPanel", color, "ellipsoid", (tx * 0.62, ty + OVER + 0.008, tz * 0.72), (0.0, -0.016, 0.03)),
    )
    for suffix, offset in (("L", -1.0), ("R", 1.0)):
        group.add(
            "body",
            cloth.custom(
                "Torso", f"BibStrap{suffix}", color, "ellipsoid", (0.03, ty + OVER, tz * 0.95), (offset * tx * 0.45, 0.0, 0.02)
            ),
        )
    if pocket is not None:
        group.add(
            "body",
            cloth.custom("Torso", "BibPocket", pocket, "ellipsoid", (0.05, 0.012, 0.04), (0.0, -(ty + OVER + 0.02), 0.06)),
        )
    return group


def apron(cloth: Cloth, color) -> Group:
    """A long apron: a bib and a waist band on the trunk and a front panel on
    each leg (split by bone), open at the back."""
    torso, pelvis = cloth.raw["Torso"], cloth.raw["Pelvis"]
    group = Group()
    group.add(
        "body",
        cloth.custom("Torso", "ApronBib", color, "ellipsoid", (torso.size[0] * 0.6, torso.size[1] + OVER + 0.008, torso.size[2] * 0.7), (0.0, -0.016, 0.02)),
    )
    group.add(
        "body",
        cloth.custom("Pelvis", "ApronWaist", color, "ellipsoid", (pelvis.size[0] + OVER, pelvis.size[1] + OVER, 0.05), (0.0, -0.01, 0.045)),
    )
    for suffix, side in SIDES:
        thigh = cloth.raw[f"Thigh{suffix}"]
        group.add(
            f"leg_{side}",
            cloth.custom(
                f"Thigh{suffix}", f"ApronSkirt{suffix}", color, "ellipsoid",
                (thigh.size[0] + 0.02, 0.022, 0.30), (0.0, -(thigh.size[0] + 0.004), -0.10),
            ),
        )
    return group
