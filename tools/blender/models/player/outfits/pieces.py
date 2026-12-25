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


def shirt(cloth: Cloth, color, *, long_sleeves: bool = False, rolled: bool = False, collar: bool = False) -> Group:
    """The shirt: trunk and sleeves (to the wrist if ``long_sleeves``). With
    ``rolled`` sleeves they stop at the elbow with a thicker roll; ``collar`` adds
    a collar round the neck (it follows the head)."""
    if long_sleeves and rolled:
        raise ValueError("una manga no puede ser larga y remangada")
    group = Group()
    group.add("body", cloth.over("Torso", "ShirtTorso", color))
    for suffix, side in SIDES:
        if rolled:
            group.add(f"arm_{side}", cloth.section(f"UpperArm{suffix}", f"ShirtSleeve{suffix}", color, 0.3, 1.0))
            group.add(f"arm_{side}", cloth.section(f"UpperArm{suffix}", f"ShirtRoll{suffix}", color, 0.0, 0.3, 0.028))
        else:
            group.add(f"arm_{side}", cloth.over(f"UpperArm{suffix}", f"ShirtSleeve{suffix}", color))
        if long_sleeves:
            group.add(f"arm_{side}", cloth.over(f"Forearm{suffix}", f"ShirtCuff{suffix}", color))
    if collar:
        group.add("head", cloth.section("Neck", "ShirtCollar", color, 0.0, 0.7, 0.02))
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


def boots(cloth: Cloth, color, *, shaft: float = 0.0) -> Group:
    """Boots: the foot, a little thicker and lifted off the floor. With a
    ``shaft`` (a share of the shin, from the ankle up) they are high boots."""
    group = Group()
    for suffix, side in SIDES:
        group.add(f"leg_{side}", cloth.over(f"Foot{suffix}", f"Boot{suffix}", color, MARGIN, MARGIN))
        if shaft:
            group.add(f"leg_{side}", cloth.section(f"Shin{suffix}", f"BootShaft{suffix}", color, 0.0, shaft, MARGIN * 1.8))
    return group


def shoes(cloth: Cloth, color) -> Group:
    """Low shoes: the foot, only a little thicker than the skin."""
    group = Group()
    for suffix, side in SIDES:
        group.add(f"leg_{side}", cloth.over(f"Foot{suffix}", f"Shoe{suffix}", color, 0.008, 0.008))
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


COAT_MARGIN = 0.03  # a coat is thicker than a shirt but still follows the body
COAT_LENGTHS = ("thigh", "knee", "calf")


def coat(cloth: Cloth, color, *, length: str = "knee", margin: float = COAT_MARGIN) -> Group:
    """A coat or a jacket: trunk, hips, long sleeves and a skirt split by leg
    that ends at the middle of the thigh (``thigh``), the knee or the calf."""
    if length not in COAT_LENGTHS:
        raise ValueError(f"largo de abrigo desconocido: {length}")
    group = Group()
    group.add("body", cloth.over("Torso", "CoatTorso", color, margin))
    group.add("body", cloth.over("Pelvis", "CoatPelvis", color, margin + 0.004))
    for suffix, side in SIDES:
        group.add(f"arm_{side}", cloth.over(f"UpperArm{suffix}", f"CoatSleeve{suffix}", color, margin - 0.004))
        group.add(f"arm_{side}", cloth.over(f"Forearm{suffix}", f"CoatCuff{suffix}", color, margin - 0.004))
        group.add(
            f"leg_{side}",
            cloth.section(f"Thigh{suffix}", f"CoatThigh{suffix}", color, 0.45 if length == "thigh" else 0.0, 1.0, margin),
        )
        if length == "calf":
            group.add(f"leg_{side}", cloth.section(f"Shin{suffix}", f"CoatShin{suffix}", color, 0.5, 1.0, margin))
    return group


def hood(cloth: Cloth, color) -> Group:
    """A hood let down: a mass on the shoulders behind the neck."""
    torso = cloth.raw["Torso"]
    tx, ty, tz = torso.size
    group = Group()
    group.add("body", cloth.custom("Torso", "Hood", color, "ellipsoid", (tx * 0.75, 0.075, 0.075), (0.0, ty * 0.7, tz * 0.95)))
    return group


def scarf(cloth: Cloth, color) -> Group:
    """A scarf round the neck (it follows the head) with an end hanging on the chest."""
    ty, tz = cloth.raw["Torso"].size[1:]
    group = Group()
    group.add("head", cloth.section("Neck", "ScarfNeck", color, 0.0, 1.0, 0.03))
    group.add(
        "body",
        cloth.custom("Torso", "ScarfEnd", color, "ellipsoid", (0.035, 0.02, 0.14), (-0.07, -(ty + COAT_MARGIN + 0.012), tz * 0.45)),
    )
    return group


def pockets(cloth: Cloth, color) -> Group:
    """Two patch pockets on the front of the hips."""
    pelvis = cloth.raw["Pelvis"]
    group = Group()
    for suffix, offset in (("L", -1.0), ("R", 1.0)):
        group.add(
            "body",
            cloth.custom(
                "Pelvis", f"Pocket{suffix}", color, "ellipsoid", (0.05, 0.015, 0.04),
                (offset * 0.085, -(pelvis.size[1] + COAT_MARGIN + 0.012), 0.0),
            ),
        )
    return group


KNIT_MARGIN = 0.024


def knit(cloth: Cloth, color) -> Group:
    """A thick jumper: trunk, hem over the hips, long sleeves and a high neck."""
    group = Group()
    group.add("body", cloth.over("Torso", "KnitTorso", color, KNIT_MARGIN))
    group.add("body", cloth.over("Pelvis", "KnitHem", color, KNIT_MARGIN + 0.002))
    for suffix, side in SIDES:
        group.add(f"arm_{side}", cloth.over(f"UpperArm{suffix}", f"KnitSleeve{suffix}", color, KNIT_MARGIN - 0.004))
        group.add(f"arm_{side}", cloth.over(f"Forearm{suffix}", f"KnitCuff{suffix}", color, KNIT_MARGIN - 0.004))
    group.add("head", cloth.section("Neck", "KnitNeck", color, 0.0, 1.0, 0.025))
    return group


def vest(cloth: Cloth, color, *, margin: float = 0.03) -> Group:
    """A sleeveless waistcoat: the trunk and a short hem over the hips."""
    group = Group()
    group.add("body", cloth.over("Torso", "VestTorso", color, margin))
    group.add("body", cloth.over("Pelvis", "VestHem", color, margin - 0.004))
    return group


def jacket(cloth: Cloth, color, trim) -> Group:
    """A short jacket (to the waist) with long sleeves, a front stripe and a
    band on each cuff in the colour of the ``trim``."""
    ty, tz = cloth.raw["Torso"].size[1:]
    group = Group()
    group.add("body", cloth.over("Torso", "JacketTorso", color, 0.028))
    for suffix, side in SIDES:
        group.add(f"arm_{side}", cloth.over(f"UpperArm{suffix}", f"JacketSleeve{suffix}", color, 0.024))
        group.add(f"arm_{side}", cloth.over(f"Forearm{suffix}", f"JacketCuff{suffix}", color, 0.024))
        group.add(f"arm_{side}", cloth.section(f"Forearm{suffix}", f"JacketBand{suffix}", trim, 0.0, 0.14, 0.032))
    group.add("body", cloth.custom("Torso", "JacketStripe", trim, "ellipsoid", (0.018, ty + 0.038, tz * 0.85), (0.0, 0.0, 0.0)))
    return group
