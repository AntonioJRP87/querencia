"""The sickle: a short handle and a blade that curves up and forwards, flat in the plane of the arm
(spec 010g, T4), in the collection ``Tool_sickle``, held by the right hand: every piece
follows the bone ``hand_r``. Pure Python: the numbers; ``scene.py`` builds them in Blender."""
from common.parts import cylinder, ellipsoid  # noqa: F401
from player.outfits.cloth import Cloth
from player.tools.tool import IRON, WOOD, Tool, collection_name

ID = "sickle"


def make(cloth: Cloth) -> Tool:
    hand = cloth.raw["HandR"]
    hx, hy, hz = hand.center
    parts = [
        cloth.moved(cylinder("SickleHandle", (hx, hy, hz), 0.016, 0.2, WOOD)),
        cloth.moved(ellipsoid("SickleBlade1", (hx, hy - 0.05, hz + 0.14), (0.008, 0.05, 0.02), IRON)),
        cloth.moved(ellipsoid("SickleBlade2", (hx, hy - 0.16, hz + 0.22), (0.008, 0.07, 0.02), IRON)),
        cloth.moved(ellipsoid("SickleBlade3", (hx, hy - 0.28, hz + 0.21), (0.008, 0.06, 0.02), IRON)),
        cloth.moved(ellipsoid("SickleBlade4", (hx, hy - 0.34, hz + 0.14), (0.008, 0.025, 0.06), IRON)),
    ]
    return Tool(ID, collection_name(ID), parts, {"hand_r": ("SickleHandle", "SickleBlade1", "SickleBlade2", "SickleBlade3", "SickleBlade4")})
