"""The overalls (spec 010f, T2): a mustard T-shirt under dark denim dungarees with
a chest pocket, and brown boots. Pure Python."""
from player.outfits import pieces
from player.outfits.cloth import Cloth, Outfit

ID = "overalls"
TEE = (0.50, 0.32, 0.03)
DENIM = (0.05, 0.09, 0.17)
POCKET = (0.09, 0.15, 0.26)
BOOT = (0.14, 0.08, 0.04)
ALT = {TEE: (0.38, 0.23, 0.02), DENIM: (0.035, 0.06, 0.12), POCKET: (0.06, 0.10, 0.18), BOOT: (0.09, 0.05, 0.025)}


def make(cloth: Cloth) -> Outfit:
    return pieces.assemble(
        ID,
        pieces.shirt(cloth, TEE),
        pieces.trousers(cloth, DENIM),
        pieces.bib(cloth, DENIM, pocket=POCKET),
        pieces.boots(cloth, BOOT),
        loose=("BibPanel", "BibStrapL", "BibStrapR", "BibPocket"),
    )
