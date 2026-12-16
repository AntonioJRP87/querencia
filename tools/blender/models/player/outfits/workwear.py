"""The work clothes (spec 010b2, T3): shirt with short sleeves, trousers and
boots wrapped over the body, in their final colour. Pure Python: the numbers
of the outfit; ``scene.py`` builds them in Blender."""
from player.outfits.cloth import MARGIN, Cloth, Outfit, collection_name

ID = "workwear"
SHIRT = (0.10, 0.22, 0.45)
TROUSERS = (0.14, 0.12, 0.10)
BOOT = (0.07, 0.04, 0.025)
# The darker tone of each colour (the patches that the denoiser does not flatten).
ALT = {
    SHIRT: (0.07, 0.16, 0.36),
    TROUSERS: (0.10, 0.085, 0.07),
    BOOT: (0.045, 0.025, 0.015),
}


def make(cloth: Cloth) -> Outfit:
    parts = [
        cloth.over("Torso", "ShirtTorso", SHIRT, MARGIN),
        cloth.over("UpperArmL", "ShirtSleeveL", SHIRT, MARGIN),
        cloth.over("UpperArmR", "ShirtSleeveR", SHIRT, MARGIN),
        cloth.over("Pelvis", "TrousersPelvis", TROUSERS, MARGIN),
        cloth.over("ThighL", "TrousersThighL", TROUSERS, MARGIN),
        cloth.over("ThighR", "TrousersThighR", TROUSERS, MARGIN),
        cloth.over("ShinL", "TrousersShinL", TROUSERS, MARGIN),
        cloth.over("ShinR", "TrousersShinR", TROUSERS, MARGIN),
        cloth.over("FootL", "BootL", BOOT, MARGIN, MARGIN),
        cloth.over("FootR", "BootR", BOOT, MARGIN, MARGIN),
    ]
    bones = {
        "body": ("ShirtTorso", "TrousersPelvis"),
        "arm_l": ("ShirtSleeveL",),
        "arm_r": ("ShirtSleeveR",),
        "leg_l": ("TrousersThighL", "TrousersShinL", "BootL"),
        "leg_r": ("TrousersThighR", "TrousersShinR", "BootR"),
    }
    return Outfit(ID, collection_name(ID), parts, bones)
