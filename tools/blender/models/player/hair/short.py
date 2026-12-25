"""The short hair (spec 010b2, T3; 010g, T1): a cap on the skull and strands that grow on
it, in greys, in the collection ``Hair_short``. The cap follows the bone ``head`` and the
strands are added after the armature modifier, so that they follow the deformed mesh. A
fixed seed makes two generations give the same hair. Pure Python: the numbers;
``scene.py`` builds them in Blender."""
from common.parts import FurSpec, ellipsoid
from player.hair.hairstyle import HAIR_LIGHT, Hair, collection_name
from player.outfits.cloth import Cloth

ID = "short"


def make(cloth: Cloth) -> Hair:
    skull = cloth.raw["Head"]
    # A cap over the top and the back of the skull where the strands grow.
    scalp = cloth.moved(
        ellipsoid(
            "Scalp",
            (skull.center[0], skull.center[1] + 0.012, skull.center[2] + 0.02),
            (skull.size[0] + 0.008, skull.size[1] + 0.008, skull.size[2] - 0.005),
            HAIR_LIGHT,
        )
    )
    return Hair(ID, collection_name(ID), [scalp], {"head": ("Scalp",)}, [FurSpec("Scalp", 2400, 3, 0.045, (0.0, 0.3, 0.0), 1301)])
