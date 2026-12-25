"""The woodland clothes (spec 010f, T3): an olive waxed jacket to mid-thigh with ochre
pockets, brown trousers and boots. Pure Python."""
from player.outfits import pieces
from player.outfits.cloth import Cloth, Outfit

ID = "woodland"
JACKET = (0.10, 0.14, 0.04)
POCKET = (0.38, 0.24, 0.06)
TROUSERS = (0.12, 0.08, 0.05)
BOOT = (0.08, 0.05, 0.03)
ALT = {JACKET: (0.07, 0.10, 0.025), POCKET: (0.28, 0.17, 0.04), TROUSERS: (0.08, 0.055, 0.035), BOOT: (0.05, 0.03, 0.018)}


def make(cloth: Cloth) -> Outfit:
    return pieces.assemble(
        ID,
        pieces.coat(cloth, JACKET, length="thigh"),
        pieces.pockets(cloth, POCKET),
        pieces.trousers(cloth, TROUSERS),
        pieces.boots(cloth, BOOT),
        loose=("PocketL", "PocketR"),
    )
