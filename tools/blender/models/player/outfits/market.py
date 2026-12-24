"""The market clothes (spec 010f, T4): a beige shirt with rolled sleeves, a burgundy
waistcoat, light brown trousers and dark shoes. Pure Python."""
from player.outfits import pieces
from player.outfits.cloth import Cloth, Outfit

ID = "market"
SHIRT = (0.50, 0.42, 0.28)
VEST = (0.28, 0.05, 0.09)
TROUSERS = (0.30, 0.24, 0.15)
SHOE = (0.10, 0.07, 0.045)
ALT = {SHIRT: (0.38, 0.31, 0.20), VEST: (0.20, 0.035, 0.065), TROUSERS: (0.22, 0.17, 0.10), SHOE: (0.07, 0.048, 0.030)}


def make(cloth: Cloth) -> Outfit:
    return pieces.assemble(
        ID,
        pieces.shirt(cloth, SHIRT, rolled=True),
        pieces.vest(cloth, VEST),
        pieces.trousers(cloth, TROUSERS),
        pieces.shoes(cloth, SHOE),
    )
