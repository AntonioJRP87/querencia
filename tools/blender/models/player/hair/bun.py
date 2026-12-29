"""The bun (spec 010g, T3): the cap and a round knot of hair on the top of the head, in greys,
in the collection ``Hair_bun``. Both follow ``head``. Pure Python: the numbers; ``scene.py``
builds them in Blender."""
from common.parts import FurSpec, ellipsoid
from player.hair.hairstyle import HAIR_LIGHT, Hair, collection_name
from player.outfits.cloth import Cloth

ID = "bun"


def make(cloth: Cloth) -> Hair:
    skull = cloth.raw["Head"]
    cx, cy, cz = skull.center
    scalp = cloth.moved(
        ellipsoid("Scalp", (cx, cy + 0.012, cz + 0.02), (skull.size[0] + 0.008, skull.size[1] + 0.008, skull.size[2] - 0.005), HAIR_LIGHT)
    )
    knot = cloth.moved(ellipsoid("Bun", (cx, cy + 0.03, cz + skull.size[2] + 0.025), (0.055, 0.055, 0.05), HAIR_LIGHT))
    fur = [
        FurSpec("Scalp", 2200, 3, 0.045, (0.0, 0.3, 0.0), 1311),
        FurSpec("Bun", 1500, 3, 0.04, (0.0, 0.2, 0.2), 1312),
    ]
    return Hair(ID, collection_name(ID), [scalp, knot], {"head": ("Scalp", "Bun")}, fur)
