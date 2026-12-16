"""The summer clothes (spec 010f, T2): an off-white T-shirt, light blue shorts and
sand sandals. Pure Python."""
from player.outfits import pieces
from player.outfits.cloth import Cloth, Outfit

ID = "summer"
TEE = (0.70, 0.68, 0.60)
SHORTS = (0.25, 0.45, 0.60)
SOLE = (0.45, 0.34, 0.20)
STRAP = (0.30, 0.18, 0.08)
ALT = {TEE: (0.55, 0.53, 0.46), SHORTS: (0.18, 0.34, 0.48), SOLE: (0.34, 0.25, 0.14), STRAP: (0.20, 0.12, 0.05)}


def make(cloth: Cloth) -> Outfit:
    return pieces.assemble(ID, pieces.shirt(cloth, TEE), pieces.shorts(cloth, SHORTS), pieces.sandals(cloth, SOLE, STRAP))
