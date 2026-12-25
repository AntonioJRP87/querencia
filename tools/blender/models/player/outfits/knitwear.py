"""The knitwear (spec 010f, T3): a thick terracotta jumper with a high neck, grey
trousers and dark boots. Pure Python."""
from player.outfits import pieces
from player.outfits.cloth import Cloth, Outfit

ID = "knitwear"
JUMPER = (0.45, 0.14, 0.06)
TROUSERS = (0.21, 0.21, 0.22)
BOOT = (0.11, 0.08, 0.06)
ALT = {JUMPER: (0.34, 0.10, 0.04), TROUSERS: (0.15, 0.15, 0.16), BOOT: (0.075, 0.055, 0.04)}


def make(cloth: Cloth) -> Outfit:
    return pieces.assemble(
        ID, pieces.knit(cloth, JUMPER), pieces.trousers(cloth, TROUSERS), pieces.boots(cloth, BOOT)
    )
