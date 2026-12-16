"""The winter clothes (spec 010f, T3): a long garnet coat to the calf, a grey scarf,
dark trousers and boots. Pure Python."""
from player.outfits import pieces
from player.outfits.cloth import Cloth, Outfit

ID = "winter"
COAT = (0.25, 0.025, 0.04)
SCARF = (0.20, 0.20, 0.22)
TROUSERS = (0.07, 0.07, 0.08)
BOOT = (0.05, 0.035, 0.03)
ALT = {COAT: (0.18, 0.015, 0.028), SCARF: (0.13, 0.13, 0.15), TROUSERS: (0.045, 0.045, 0.055), BOOT: (0.03, 0.02, 0.018)}


def make(cloth: Cloth) -> Outfit:
    return pieces.assemble(
        ID,
        pieces.coat(cloth, COAT, length="calf"),
        pieces.scarf(cloth, SCARF),
        pieces.trousers(cloth, TROUSERS),
        pieces.boots(cloth, BOOT),
        loose=("ScarfEnd",),
    )
