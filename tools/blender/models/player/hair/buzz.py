"""The buzz cut (spec 010g, T2): a thin cap hugging the skull with very short strands, in
greys, in the collection ``Hair_buzz``. Follows the bone ``head``. Pure Python: the numbers;
``scene.py`` builds them in Blender."""
from common.parts import FurSpec, ellipsoid
from player.hair.hairstyle import HAIR_LIGHT, Hair, collection_name
from player.outfits.cloth import Cloth

ID = "buzz"


def make(cloth: Cloth) -> Hair:
    skull = cloth.raw["Head"]
    scalp = cloth.moved(
        ellipsoid(
            "Scalp",
            (skull.center[0], skull.center[1] + 0.012, skull.center[2] + 0.015),
            (skull.size[0] + 0.004, skull.size[1] + 0.004, skull.size[2] - 0.004),
            HAIR_LIGHT,
        )
    )
    fur = [FurSpec("Scalp", 1800, 2, 0.012, (0.0, 0.3, 0.0), 1302)]
    return Hair(ID, collection_name(ID), [scalp], {"head": ("Scalp",)}, fur)
