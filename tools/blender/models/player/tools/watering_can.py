"""The watering can: a body in front of the hand with a handle over it, a spout and a rose
(spec 010g, T4), in the collection ``Tool_watering_can``, held by the right hand: every piece
follows the bone ``hand_r``. Pure Python: the numbers; ``scene.py`` builds them in Blender."""
from common.parts import cylinder, ellipsoid  # noqa: F401
from player.outfits.cloth import Cloth
from player.tools.tool import Tool, collection_name

ID = "watering-can"
BLUE_METAL = (0.12, 0.17, 0.22)
ALT = {BLUE_METAL: (0.08, 0.11, 0.15)}


def make(cloth: Cloth) -> Tool:
    hand = cloth.raw["HandR"]
    hx, hy, hz = hand.center
    parts = [
        cloth.moved(cylinder("CanGrip", (hx, hy, hz), 0.014, 0.1, BLUE_METAL)),
        cloth.moved(ellipsoid("CanHandle", (hx, hy - 0.085, hz + 0.03), (0.012, 0.09, 0.014), BLUE_METAL)),
        cloth.moved(cylinder("CanBody", (hx, hy - 0.17, hz - 0.08), 0.085, 0.2, BLUE_METAL)),
        cloth.moved(ellipsoid("CanSpout", (hx, hy - 0.31, hz - 0.03), (0.016, 0.12, 0.016), BLUE_METAL)),
        cloth.moved(ellipsoid("CanRose", (hx, hy - 0.43, hz - 0.03), (0.04, 0.012, 0.04), BLUE_METAL)),
    ]
    return Tool(ID, collection_name(ID), parts, {"hand_r": ("CanGrip", "CanHandle", "CanBody", "CanSpout", "CanRose")})
