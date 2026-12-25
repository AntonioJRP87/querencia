"""The rain clothes (spec 010f, T3): a yellow raincoat to mid-thigh with the hood
let down, dark trousers and high green rubber boots. Pure Python."""
from player.outfits import pieces
from player.outfits.cloth import Cloth, Outfit

ID = "rain"
COAT = (0.62, 0.45, 0.02)
TROUSERS = (0.06, 0.08, 0.11)
BOOT = (0.03, 0.12, 0.06)
ALT = {COAT: (0.47, 0.33, 0.015), TROUSERS: (0.04, 0.055, 0.08), BOOT: (0.02, 0.08, 0.04)}


def make(cloth: Cloth) -> Outfit:
    return pieces.assemble(
        ID,
        pieces.coat(cloth, COAT, length="thigh"),
        pieces.hood(cloth, COAT),
        pieces.trousers(cloth, TROUSERS),
        pieces.boots(cloth, BOOT, shaft=0.5),
        loose=("Hood",),
    )
