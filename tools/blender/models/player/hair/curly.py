"""The curly hair (spec 010g, T2): a fuller cap than the short one, with long, curled strands,
in greys, in the collection ``Hair_curly``. Follows the bone ``head``. Pure Python: the
numbers; ``scene.py`` builds them in Blender."""
from common.parts import FurSpec, ellipsoid
from player.hair.hairstyle import HAIR_LIGHT, Hair, collection_name
from player.outfits.cloth import Cloth

ID = "curly"


def make(cloth: Cloth) -> Hair:
    skull = cloth.raw["Head"]
    # Volume above and to the sides; its front stays 0.015 tiles behind the plane of the face.
    scalp = cloth.moved(
        ellipsoid(
            "Scalp",
            (skull.center[0], skull.center[1] + 0.03, skull.center[2] + 0.03),
            (skull.size[0] + 0.03, skull.size[1] + 0.015, skull.size[2] + 0.015),
            HAIR_LIGHT,
        )
    )
    fur = [FurSpec("Scalp", 4200, 4, 0.07, (0.0, 0.1, 0.2), 1305)]
    strand = {"radius_scale": 0.005, "clump_factor": 0.1, "roughness": 0.12, "end_roughness": 0.14}
    return Hair(ID, collection_name(ID), [scalp], {"head": ("Scalp",)}, fur, strand)
