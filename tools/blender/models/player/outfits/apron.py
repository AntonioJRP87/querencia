"""The apron (spec 010f, T2): a cream T-shirt, a long light blue apron with a bib over
dark brown trousers, and grey boots. Pure Python."""
from player.outfits import pieces
from player.outfits.cloth import Cloth, Outfit

ID = "apron"
TEE = (0.60, 0.54, 0.38)
APRON = (0.25, 0.40, 0.62)
TROUSERS = (0.08, 0.055, 0.04)
BOOT = (0.06, 0.05, 0.045)
ALT = {TEE: (0.45, 0.40, 0.28), APRON: (0.18, 0.30, 0.50), TROUSERS: (0.05, 0.035, 0.025), BOOT: (0.035, 0.03, 0.027)}


def make(cloth: Cloth) -> Outfit:
    return pieces.assemble(
        ID,
        pieces.shirt(cloth, TEE),
        pieces.trousers(cloth, TROUSERS),
        pieces.apron(cloth, APRON),
        pieces.boots(cloth, BOOT),
        loose=("ApronBib", "ApronWaist", "ApronSkirtL", "ApronSkirtR"),
    )
