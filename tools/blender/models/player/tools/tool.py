"""What every tool shares (spec 010g, T1). Pure Python: the pieces of a tool are written
from the raw right hand of the body and moved by the same amount as the body. The tool
modules (``hoe.py``...) only hold their numbers; ``layout.tool_of`` builds them and
``scene.py`` builds them in Blender. A tool is common to both silhouettes."""
from __future__ import annotations

from dataclasses import dataclass, replace

# Colours that the tools share (linear, never pure black or white).
WOOD = (0.22, 0.11, 0.045)
IRON = (0.30, 0.31, 0.33)
# The darker tone of each colour (the patches that the denoiser does not flatten).
ALT = {
    WOOD: (0.15, 0.07, 0.03),
    IRON: (0.20, 0.21, 0.23),
}


@dataclass(frozen=True)
class Tool:
    """One tool: the collection of Blender, its pieces and the bones they follow (always the
    right hand, ``hand_r``)."""

    id: str
    collection: str
    parts: list
    bones: dict

    def in_scene(self) -> "Tool":
        """The same tool with every piece named ``<id>_<name>`` (one namespace in Blender)."""
        prefix = f"{self.id}_"
        return Tool(
            self.id,
            self.collection,
            [replace(p, name=prefix + p.name) for p in self.parts],
            {bone: tuple(prefix + n for n in names) for bone, names in self.bones.items()},
        )


def collection_name(tool_id: str) -> str:
    """``Tool_<id>`` with the hyphens of the id as underscores (``Tool_watering_can``), as the
    manifest of a layer asks for it (``player_index.collection_name``)."""
    return "Tool_" + tool_id.replace("-", "_")
