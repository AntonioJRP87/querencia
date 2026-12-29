"""The ponytail (spec 010g, T3): the cap and a tail that hangs from the back of the head,
above the shoulders, in greys, in the collection ``Hair_ponytail``. Both follow ``head``.
Pure Python: the numbers; ``scene.py`` builds them in Blender."""
from common.parts import FurSpec, ellipsoid
from player.hair.hairstyle import HAIR_LIGHT, Hair, collection_name
from player.outfits.cloth import Cloth

ID = "ponytail"


def make(cloth: Cloth) -> Hair:
    skull = cloth.raw["Head"]
    cx, cy, cz = skull.center
    scalp = cloth.moved(
        ellipsoid("Scalp", (cx, cy + 0.012, cz + 0.02), (skull.size[0] + 0.008, skull.size[1] + 0.008, skull.size[2] - 0.005), HAIR_LIGHT)
    )
    tail = cloth.moved(ellipsoid("Tail", (cx, cy + 0.15, cz - 0.05), (0.04, 0.045, 0.14), HAIR_LIGHT))
    fur = [
        FurSpec("Scalp", 2200, 3, 0.05, (0.0, 0.3, 0.0), 1309),
        FurSpec("Tail", 2200, 3, 0.05, (0.0, 0.1, -0.6), 1310),
    ]
    return Hair(ID, collection_name(ID), [scalp, tail], {"head": ("Scalp", "Tail")}, fur)
