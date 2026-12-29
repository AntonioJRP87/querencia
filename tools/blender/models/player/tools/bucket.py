"""The bucket: a zinc pail that hangs in front of the hand from a bail
(spec 010g, T4), in the collection ``Tool_bucket``, held by the right hand: every piece
follows the bone ``hand_r``. Pure Python: the numbers; ``scene.py`` builds them in Blender."""
from common.parts import cylinder, ellipsoid  # noqa: F401
from player.outfits.cloth import Cloth
from player.tools.tool import WOOD, Tool, collection_name

ID = "bucket"
ZINC = (0.36, 0.37, 0.38)
ALT = {ZINC: (0.24, 0.25, 0.26)}


def make(cloth: Cloth) -> Tool:
    hand = cloth.raw["HandR"]
    hx, hy, hz = hand.center
    parts = [
        cloth.moved(cylinder("BucketGrip", (hx, hy, hz), 0.014, 0.1, WOOD)),
        cloth.moved(ellipsoid("BucketBail", (hx, hy - 0.095, hz - 0.065), (0.012, 0.1, 0.014), ZINC)),
        cloth.moved(cylinder("BucketBody", (hx, hy - 0.19, hz - 0.22), 0.115, 0.28, ZINC)),
    ]
    return Tool(ID, collection_name(ID), parts, {"hand_r": ("BucketGrip", "BucketBail", "BucketBody")})
