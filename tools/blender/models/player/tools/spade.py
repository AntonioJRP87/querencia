"""The spade: a handle and a flat blade, turned to the front (-Y)
(spec 010g, T4), in the collection ``Tool_spade``, held by the right hand: every piece
follows the bone ``hand_r``. Pure Python: the numbers; ``scene.py`` builds them in Blender."""
from common.parts import cylinder, ellipsoid  # noqa: F401
from player.outfits.cloth import Cloth
from player.tools.tool import IRON, WOOD, Tool, collection_name

ID = "spade"


def make(cloth: Cloth) -> Tool:
    hand = cloth.raw["HandR"]
    hx, hy, hz = hand.center
    parts = [
        cloth.moved(cylinder("SpadeHandle", (hx, hy, hz - 0.05), 0.017, 0.9, WOOD)),
        cloth.moved(ellipsoid("SpadeBlade", (hx, hy, hz - 0.55), (0.065, 0.012, 0.09), IRON)),
    ]
    return Tool(ID, collection_name(ID), parts, {"hand_r": ("SpadeHandle", "SpadeBlade")})
