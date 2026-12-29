"""The shearing shears: a red handle and two blades one over the other
(spec 010g, T4), in the collection ``Tool_shears``, held by the right hand: every piece
follows the bone ``hand_r``. Pure Python: the numbers; ``scene.py`` builds them in Blender."""
from common.parts import cylinder, ellipsoid  # noqa: F401
from player.outfits.cloth import Cloth
from player.tools.tool import IRON, Tool, collection_name

ID = "shears"
RED = (0.28, 0.06, 0.05)
ALT = {RED: (0.18, 0.035, 0.03)}


def make(cloth: Cloth) -> Tool:
    hand = cloth.raw["HandR"]
    hx, hy, hz = hand.center
    parts = [
        cloth.moved(cylinder("ShearsGrip", (hx, hy, hz), 0.018, 0.12, RED)),
        cloth.moved(ellipsoid("ShearsBladeL", (hx - 0.012, hy - 0.13, hz), (0.01, 0.1, 0.012), IRON)),
        cloth.moved(ellipsoid("ShearsBladeR", (hx + 0.012, hy - 0.13, hz - 0.005), (0.01, 0.1, 0.012), IRON)),
    ]
    return Tool(ID, collection_name(ID), parts, {"hand_r": ("ShearsGrip", "ShearsBladeL", "ShearsBladeR")})
