"""The coherence between the layers of the player (spec 010, RF-9).

The game draws the layers of a frame one on top of the other, so every layer
of an animation and direction must have the same number of frames, the same
duration (frames per second and loop), the same pivot and the same canvas.

The reference is the body; without it, the first layer that is not a tool. A
full layer (body, features, outfit, hair) has every animation of the
reference and no other; a tool only has the animations that use it, and is
compared in those.
"""
from __future__ import annotations

from dataclasses import dataclass
from typing import Sequence

from .exported import ExportedModel
from .quality import CheckResult

_TOOL = "tool"
_PIVOT_TOLERANCE = 1e-6
CHECK_NAME = "layer_coherence"


@dataclass(frozen=True)
class LayerExport:
    """An exported layer: its model name, its kind and the export itself."""

    name: str
    kind: str  # body, features, outfit, hair or tool
    model: ExportedModel


@dataclass(frozen=True)
class Incoherence:
    """One difference of a layer from the reference."""

    layer: str
    animation: str | None
    direction: str | None
    field: str  # canvas, fps, animation, loop, direction, frames or pivot
    expected: object
    found: object
    index: int | None = None

    def describe(self) -> str:
        where = "/".join(
            part
            for part in (self.animation, self.direction, None if self.index is None else str(self.index))
            if part is not None
        )
        place = f" en {where}" if where else ""
        return (
            f"{self.layer}{place}: {self.field} es {self.found!r} y en la referencia "
            f"{self.expected!r}"
        )


def check_layers(layers: Sequence[LayerExport]) -> list[Incoherence]:
    """Every difference of the layers from the reference, each apart."""
    if not layers:
        return []
    reference = _reference(layers)
    found: list[Incoherence] = []
    for layer in layers:
        if layer is not reference:
            found.extend(_compare(reference, layer))
    return found


def coherence_result(layers: Sequence[LayerExport]) -> CheckResult:
    """The check of RF-9: OK when there is no incoherence."""
    found = check_layers(layers)
    return CheckResult(
        name=CHECK_NAME,
        ok=not found,
        value=len(found),
        limit=0,
        details=tuple(item.describe() for item in found),
    )


def _reference(layers: Sequence[LayerExport]) -> LayerExport:
    """The body; without it, the first full layer; with only tools, the first."""
    bodies = [layer for layer in layers if layer.kind == "body"]
    full = [layer for layer in layers if layer.kind != _TOOL]
    return (bodies or full or list(layers))[0]


def _compare(reference: LayerExport, layer: LayerExport) -> list[Incoherence]:
    ref, other = reference.model, layer.model
    name = layer.name
    found: list[Incoherence] = []
    if other.canvas != ref.canvas:
        found.append(Incoherence(name, None, None, "canvas", ref.canvas, other.canvas))
    if other.fps != ref.fps:
        found.append(Incoherence(name, None, None, "fps", ref.fps, other.fps))

    ref_animations = set(ref.animations)
    partial = layer.kind == _TOOL and reference.kind != _TOOL
    if not partial:
        for animation in ref.animations:
            if animation not in other.animations:
                found.append(Incoherence(name, animation, None, "animation", "presente", "ausente"))
    for animation in other.animations:
        if animation not in ref_animations:
            found.append(Incoherence(name, animation, None, "animation", "ausente", "presente"))
            continue
        found.extend(_compare_animation(ref, other, name, animation))
    return found


def _compare_animation(
    ref: ExportedModel, other: ExportedModel, name: str, animation: str
) -> list[Incoherence]:
    found: list[Incoherence] = []
    if other.loops(animation) != ref.loops(animation):
        found.append(Incoherence(name, animation, None, "loop", ref.loops(animation), other.loops(animation)))
    other_directions = set(other.animation_directions(animation))
    for direction in ref.animation_directions(animation):
        if direction not in other_directions:
            found.append(Incoherence(name, animation, direction, "direction", "presente", "ausente"))
            continue
        expected = ref.frame_count(animation, direction)
        count = other.frame_count(animation, direction)
        if count != expected:
            found.append(Incoherence(name, animation, direction, "frames", expected, count))
            continue
        for index in range(count):
            if ref.is_empty(animation, direction, index) or other.is_empty(animation, direction, index):
                continue
            a = ref.pivot(animation, direction, index)
            b = other.pivot(animation, direction, index)
            if any(abs(x - y) > _PIVOT_TOLERANCE for x, y in zip(a, b)):
                found.append(Incoherence(name, animation, direction, "pivot", a, b, index=index))
                break
    return found
