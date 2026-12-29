"""The basket: a wicker body in front of the hand and an arch handle that the hand holds
(spec 010g, T4), in the collection ``Tool_basket``, held by the right hand: every piece
follows the bone ``hand_r``. Pure Python: the numbers; ``scene.py`` builds them in Blender."""
from common.parts import cylinder, ellipsoid  # noqa: F401
from player.outfits.cloth import Cloth
from player.tools.tool import Tool, collection_name

ID = "basket"
WICKER = (0.38, 0.22, 0.08)
ALT = {WICKER: (0.26, 0.14, 0.05)}


def make(cloth: Cloth) -> Tool:
    hand = cloth.raw["HandR"]
    hx, hy, hz = hand.center
    parts = [
        cloth.moved(cylinder("BasketGrip", (hx, hy, hz), 0.014, 0.1, WICKER)),
        cloth.moved(ellipsoid("BasketArch", (hx, hy - 0.15, hz - 0.03), (0.012, 0.17, 0.09), WICKER)),
        cloth.moved(cylinder("BasketBody", (hx, hy - 0.17, hz - 0.16), 0.14, 0.2, WICKER)),
    ]
    return Tool(ID, collection_name(ID), parts, {"hand_r": ("BasketGrip", "BasketArch", "BasketBody")})
