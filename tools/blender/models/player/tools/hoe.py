"""The hoe (spec 010b2, T3; 010g, T1): a handle and a blade in the collection ``Tool_hoe``,
held by the right hand: both follow the bone ``hand_r``. Pure Python: the numbers;
``scene.py`` builds them in Blender."""
from common.parts import cylinder, ellipsoid
from player.outfits.cloth import Cloth
from player.tools.tool import ALT, IRON, WOOD, Tool, collection_name  # noqa: F401 (ALT: the colours' dark tones)

ID = "hoe"


def make(cloth: Cloth) -> Tool:
    # The handle upright through the fist and the blade at its foot, turned to the front (-Y).
    hand = cloth.raw["HandR"]
    parts = [
        cloth.moved(cylinder("HoeHandle", (hand.center[0], hand.center[1], hand.center[2] - 0.05), 0.017, 1.10, WOOD)),
        cloth.moved(ellipsoid("HoeBlade", (hand.center[0], hand.center[1] - 0.07, hand.center[2] - 0.60), (0.055, 0.075, 0.012), IRON)),
    ]
    return Tool(ID, collection_name(ID), parts, {"hand_r": ("HoeHandle", "HoeBlade")})
