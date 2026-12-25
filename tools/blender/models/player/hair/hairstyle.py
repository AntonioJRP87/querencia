"""What every hairstyle shares (spec 010g, T1). Pure Python: the pieces of a hairstyle are
written over the raw body of a silhouette (its skull) with ``Cloth`` and moved by the same
amount as the body. The hairstyle modules (``short.py``...) only hold their numbers;
``layout.hair_of`` builds them per silhouette and ``scene.py`` builds them in Blender.
The hair goes in greys (RF-6): the game tints it with the ramp of the hair colour."""
from __future__ import annotations

from dataclasses import dataclass, field, replace

# The two greys of the hair (linear): the tint ramp goes from black to white.
HAIR_LIGHT = (0.85, 0.85, 0.85)
HAIR_DARK = (0.10, 0.10, 0.10)


@dataclass(frozen=True)
class Hair:
    """One hairstyle on one silhouette: the collection of Blender, its pieces, the bone
    that each group of pieces follows and the strands that grow on them."""

    id: str
    collection: str
    parts: list
    bones: dict
    fur: list
    strand: dict = field(default_factory=dict)  # options of ``common.fur.add_hair`` (thickness, curl)

    def in_scene(self) -> "Hair":
        """The same hairstyle with every piece named ``<id>_<name>``: the objects of Blender
        share one namespace, and two hairstyles have a ``Scalp`` each."""
        prefix = f"{self.id}_"
        return Hair(
            self.id,
            self.collection,
            [replace(p, name=prefix + p.name) for p in self.parts],
            {bone: tuple(prefix + n for n in names) for bone, names in self.bones.items()},
            [replace(f, part=prefix + f.part) for f in self.fur],
            dict(self.strand),
        )


def collection_name(hair_id: str) -> str:
    return f"Hair_{hair_id}"
