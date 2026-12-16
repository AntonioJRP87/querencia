"""The knitwear (spec 010f, T3): a thick terracotta jumper with a high neck, grey
trousers and dark boots. Pure Python."""
from player.outfits import pieces
from player.outfits.cloth import Cloth, Outfit

ID = "knitwear"
JUMPER = (0.45, 0.14, 0.06)
TROUSERS = (0.14, 0.14, 0.15)
BOOT = (0.06, 0.045, 0.035)
ALT = {JUMPER: (0.34, 0.10, 0.04), TROUSERS: (0.10, 0.10, 0.11), BOOT: (0.04, 0.03, 0.022)}


def make(cloth: Cloth) -> Outfit:
    return pieces.assemble(
        ID, pieces.knit(cloth, JUMPER), pieces.trousers(cloth, TROUSERS), pieces.boots(cloth, BOOT)
    )
