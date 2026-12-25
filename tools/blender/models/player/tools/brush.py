"""The brush: a wooden back with a block of bristles under it
(spec 010g, T4), in the collection ``Tool_brush``, held by the right hand: every piece
follows the bone ``hand_r``. Pure Python: the numbers; ``scene.py`` builds them in Blender."""
from common.parts import cylinder, ellipsoid  # noqa: F401
from player.outfits.cloth import Cloth
from player.tools.tool import WOOD, Tool, collection_name

ID = "brush"
BRISTLE = (0.45, 0.36, 0.22)
ALT = {BRISTLE: (0.32, 0.25, 0.15)}


def make(cloth: Cloth) -> Tool:
    hand = cloth.raw["HandR"]
    hx, hy, hz = hand.center
    parts = [
        cloth.moved(ellipsoid("BrushBack", (hx, hy - 0.07, hz + 0.02), (0.04, 0.11, 0.018), WOOD)),
        cloth.moved(ellipsoid("BrushBristles", (hx, hy - 0.07, hz - 0.015), (0.04, 0.1, 0.025), BRISTLE)),
    ]
    return Tool(ID, collection_name(ID), parts, {"hand_r": ("BrushBack", "BrushBristles")})
