"""The garden clothes (spec 010f, T2): a green shirt with long sleeves, a light
denim bib over denim trousers and low brown boots. Pure Python."""
from player.outfits import pieces
from player.outfits.cloth import Cloth, Outfit

ID = "garden"
SHIRT = (0.07, 0.18, 0.06)
DENIM = (0.10, 0.18, 0.30)
BOOT = (0.10, 0.06, 0.03)
ALT = {SHIRT: (0.045, 0.12, 0.04), DENIM: (0.07, 0.12, 0.21), BOOT: (0.06, 0.035, 0.018)}


def make(cloth: Cloth) -> Outfit:
    return pieces.assemble(
        ID,
        pieces.shirt(cloth, SHIRT, long_sleeves=True),
        pieces.trousers(cloth, DENIM),
        pieces.bib(cloth, DENIM),
        pieces.boots(cloth, BOOT),
        loose=("BibPanel", "BibStrapL", "BibStrapR"),
    )
