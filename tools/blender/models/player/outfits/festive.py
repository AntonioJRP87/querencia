"""The party clothes (spec 010f, T4): a cream shirt with a collar under a short night
blue jacket with a gold stripe and cuffs (the wheat of the style guide, #D9B24A),
dark trousers and shoes. Pure Python."""
from player.outfits import pieces
from player.outfits.cloth import Cloth, Outfit

ID = "festive"
SHIRT = (0.65, 0.62, 0.55)
JACKET = (0.02, 0.04, 0.14)
GOLD = (0.69, 0.445, 0.07)  # #D9B24A in linear values
TROUSERS = (0.03, 0.03, 0.06)
SHOE = (0.04, 0.03, 0.03)
ALT = {SHIRT: (0.50, 0.47, 0.40), JACKET: (0.012, 0.025, 0.10), GOLD: (0.52, 0.33, 0.05), TROUSERS: (0.018, 0.018, 0.04), SHOE: (0.025, 0.018, 0.018)}


def make(cloth: Cloth) -> Outfit:
    return pieces.assemble(
        ID,
        pieces.shirt(cloth, SHIRT, collar=True),
        pieces.jacket(cloth, JACKET, GOLD),
        pieces.trousers(cloth, TROUSERS),
        pieces.shoes(cloth, SHOE),
        loose=("JacketStripe",),
    )
