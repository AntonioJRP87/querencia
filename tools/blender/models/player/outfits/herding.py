"""The herding clothes (spec 010f, T4): an unbleached long-sleeved shirt under a thick
muted red wool waistcoat, brown trousers and dark brown boots. Pure Python."""
from player.outfits import pieces
from player.outfits.cloth import Cloth, Outfit

ID = "herding"
SHIRT = (0.55, 0.47, 0.33)
VEST = (0.30, 0.07, 0.05)
TROUSERS = (0.14, 0.09, 0.055)
BOOT = (0.09, 0.055, 0.03)
ALT = {SHIRT: (0.42, 0.35, 0.24), VEST: (0.22, 0.05, 0.035), TROUSERS: (0.10, 0.065, 0.04), BOOT: (0.06, 0.035, 0.018)}


def make(cloth: Cloth) -> Outfit:
    return pieces.assemble(
        ID,
        pieces.shirt(cloth, SHIRT, long_sleeves=True),
        pieces.vest(cloth, VEST, margin=0.034),
        pieces.trousers(cloth, TROUSERS),
        pieces.boots(cloth, BOOT),
    )
