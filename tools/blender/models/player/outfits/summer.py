"""The summer clothes (spec 010f, T2): an off-white T-shirt, light blue shorts and
sand sandals. Pure Python."""
from player.outfits import pieces
from player.outfits.cloth import Cloth, Outfit

ID = "summer"
TEE = (0.52, 0.50, 0.44)
SHORTS = (0.25, 0.45, 0.60)
SOLE = (0.45, 0.34, 0.20)
STRAP = (0.38, 0.25, 0.12)
ALT = {TEE: (0.40, 0.38, 0.33), SHORTS: (0.18, 0.34, 0.48), SOLE: (0.34, 0.25, 0.14), STRAP: (0.27, 0.17, 0.08)}


def make(cloth: Cloth) -> Outfit:
    return pieces.assemble(ID, pieces.shirt(cloth, TEE), pieces.shorts(cloth, SHORTS), pieces.sandals(cloth, SOLE, STRAP))
