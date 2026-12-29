"""The braid (spec 010g, T3): the cap and a braid down the back in three segments: the first
follows ``head`` and the other two follow ``body`` (behind the torso, so the braid does not
go through the shoulders when the head turns), in greys, in the collection ``Hair_braid``.
Pure Python: the numbers; ``scene.py`` builds them in Blender."""
from common.parts import FurSpec, ellipsoid
from player.hair.hairstyle import HAIR_LIGHT, Hair, collection_name
from player.outfits.cloth import Cloth

ID = "braid"


def make(cloth: Cloth) -> Hair:
    skull = cloth.raw["Head"]
    torso = cloth.raw["Torso"]
    cx, cy, cz = skull.center
    back = torso.center[1] + torso.size[1]
    scalp = cloth.moved(
        ellipsoid("Scalp", (cx, cy + 0.012, cz + 0.02), (skull.size[0] + 0.008, skull.size[1] + 0.008, skull.size[2] - 0.005), HAIR_LIGHT)
    )
    top = cloth.moved(ellipsoid("BraidTop", (cx, cy + 0.14, cz - 0.12), (0.035, 0.04, 0.095), HAIR_LIGHT))
    middle = cloth.moved(ellipsoid("BraidMid", (cx, back + 0.04, torso.center[2] + 0.18), (0.035, 0.04, 0.09), HAIR_LIGHT))
    end = cloth.moved(ellipsoid("BraidEnd", (cx, back + 0.04, torso.center[2] + 0.02), (0.033, 0.038, 0.08), HAIR_LIGHT))
    fur = [
        FurSpec("Scalp", 2200, 3, 0.05, (0.0, 0.3, 0.0), 1313),
        FurSpec("BraidTop", 1400, 3, 0.03, (0.0, 0.1, -0.6), 1314),
        FurSpec("BraidMid", 1400, 3, 0.03, (0.0, 0.1, -0.6), 1315),
        FurSpec("BraidEnd", 1400, 3, 0.03, (0.0, 0.1, -0.6), 1316),
    ]
    bones = {"head": ("Scalp", "BraidTop"), "body": ("BraidMid", "BraidEnd")}
    strand = {"clump_factor": 0.4, "roughness": 0.02, "end_roughness": 0.02}
    return Hair(ID, collection_name(ID), [scalp, top, middle, end], bones, fur, strand)
