"""The bob (spec 010g, T2): the cap of the short hair and a skirt of hair that falls to the
jaw all round the head except the face, in greys, in the collection ``Hair_bob``. Both
follow the bone ``head`` (the skirt stays above the shoulders, so it does not go through
them). Pure Python: the numbers; ``scene.py`` builds them in Blender."""
from common.parts import FurSpec, ellipsoid
from player.hair.hairstyle import HAIR_LIGHT, Hair, collection_name
from player.outfits.cloth import Cloth

ID = "bob"


def make(cloth: Cloth) -> Hair:
    skull = cloth.raw["Head"]
    scalp = cloth.moved(
        ellipsoid(
            "Scalp",
            (skull.center[0], skull.center[1] + 0.012, skull.center[2] + 0.02),
            (skull.size[0] + 0.008, skull.size[1] + 0.008, skull.size[2] - 0.005),
            HAIR_LIGHT,
        )
    )
    # Behind the face: its front is 0.04 tiles behind the plane of the face.
    skirt = cloth.moved(
        ellipsoid(
            "BobSkirt",
            (skull.center[0], skull.center[1] + 0.05, skull.center[2] - 0.095),
            (skull.size[0] + 0.03, skull.size[1] + 0.01, 0.085),
            HAIR_LIGHT,
        )
    )
    fur = [
        FurSpec("Scalp", 2000, 3, 0.05, (0.0, 0.3, 0.0), 1303),
        FurSpec("BobSkirt", 2600, 3, 0.055, (0.0, 0.15, -0.6), 1304),
    ]
    return Hair(ID, collection_name(ID), [scalp, skirt], {"head": ("Scalp", "BobSkirt")}, fur)
