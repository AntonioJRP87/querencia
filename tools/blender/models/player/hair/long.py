"""The long hair (spec 010g, T3): the cap, a curtain behind the head down to the nape that
follows ``head`` and a second curtain down the back, behind the torso, that follows ``body``
(so the hair does not go through the shoulders when the head turns), in greys, in the
collection ``Hair_long``. Pure Python: the numbers; ``scene.py`` builds them in Blender."""
from common.parts import FurSpec, ellipsoid
from player.hair.hairstyle import HAIR_LIGHT, Hair, collection_name
from player.outfits.cloth import Cloth

ID = "long"


def make(cloth: Cloth) -> Hair:
    skull = cloth.raw["Head"]
    torso = cloth.raw["Torso"]
    cx, cy, cz = skull.center
    back = torso.center[1] + torso.size[1]  # the back of the torso, +Y behind the figure
    scalp = cloth.moved(
        ellipsoid("Scalp", (cx, cy + 0.012, cz + 0.02), (skull.size[0] + 0.008, skull.size[1] + 0.008, skull.size[2] - 0.005), HAIR_LIGHT)
    )
    # Its front is 0.04 tiles behind the plane of the face and its foot above the shoulders.
    nape = cloth.moved(ellipsoid("LongNape", (cx, cy + 0.09, cz - 0.115), (skull.size[0] + 0.02, 0.055, 0.12), HAIR_LIGHT))
    # Behind the torso: it starts at the nape and goes down to the middle of the back.
    mantle = cloth.moved(ellipsoid("LongBack", (cx, back + 0.04, torso.center[2] + 0.13), (0.13, 0.04, 0.12), HAIR_LIGHT))
    fur = [
        FurSpec("Scalp", 2600, 3, 0.05, (0.0, 0.3, 0.0), 1306),
        FurSpec("LongNape", 2400, 3, 0.07, (0.0, 0.15, -0.6), 1307),
        FurSpec("LongBack", 3000, 3, 0.08, (0.0, 0.1, -0.6), 1308),
    ]
    bones = {"head": ("Scalp", "LongNape"), "body": ("LongBack",)}
    return Hair(ID, collection_name(ID), [scalp, nape, mantle], bones, fur)
