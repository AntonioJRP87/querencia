"""The JSON that describes an exported model (spec 006, RF-22, RF-23).

One JSON per model lists, per animation and direction, every frame with where
its body and shadow went in the atlases, the trim offset and the pivot (both in
canvas coordinates and in the trimmed frame's). Coordinates are in pixels with
the origin at the top-left corner and x to the right, y downwards; the pivot may
have decimals.

The output is deterministic: animations keep the manifest order, directions
keep the model's order, frames go by index, and the keys have a fixed order.
"""
from __future__ import annotations

import json
from dataclasses import dataclass
from typing import Any, Mapping, Sequence

from . import naming
from .config import Config
from .errors import ExitCode, ExportError


@dataclass(frozen=True)
class ModelInfo:
    model: str
    model_type: str
    canvas: int
    directions: tuple[str, ...]
    has_shadow: bool
    pivot_canvas: tuple[float, float]
    empty_body: bool = False  # a layer that can be hidden (spec 010): empty bodies allowed


@dataclass(frozen=True)
class AtlasInfo:
    name: str
    width: int
    height: int


@dataclass(frozen=True)
class AnimationInfo:
    name: str
    loop: bool


@dataclass(frozen=True)
class PassEntry:
    """Where one pass (body or shadow) of a frame went.

    ``atlas`` is the number of the atlas in its pass, ``rect`` is
    (x, y, width, height) of the frame in that atlas, ``offset`` is the
    top-left corner of the trimmed frame in the canvas. An empty shadow has
    none of them.
    """

    empty: bool
    atlas: int | None
    rect: tuple[int, int, int, int] | None
    offset: tuple[int, int] | None


@dataclass(frozen=True)
class FrameRecord:
    animation: str
    direction: str
    index: int
    body: PassEntry
    shadow: PassEntry | None
    depth: float | None = None  # distance to the camera, in tiles (spec 010)


def build_model_json(
    model: ModelInfo,
    atlases: Mapping[str, Sequence[AtlasInfo]],
    animations: Sequence[AnimationInfo],
    records: Sequence[FrameRecord],
    config: Config,
) -> dict[str, Any]:
    """The JSON document of a model as a dict with a fixed key order."""
    passes = _passes(model, atlases)
    by_key = _index_records(model, animations, records)

    out_animations = []
    for animation in animations:
        counts = {}
        for direction in model.directions:
            indexes = sorted(i for (a, d, i) in by_key if a == animation.name and d == direction)
            if not indexes or indexes != list(range(len(indexes))):
                raise _incomplete(animation.name, direction)
            counts[direction] = len(indexes)
        if len(set(counts.values())) != 1:
            raise _incomplete(animation.name, None)
        frames = next(iter(counts.values()))
        directions = {
            direction: [
                _frame(model, atlases, animation.name, direction, index,
                       by_key[(animation.name, direction, index)])
                for index in range(frames)
            ]
            for direction in model.directions
        }
        out_animations.append(
            {
                "name": animation.name,
                "loop": animation.loop,
                "frames": frames,
                "directions": directions,
            }
        )

    return {
        "format": config.format_version,
        "unit": "px",
        "fps": config.fps,
        "model": model.model,
        "type": model.model_type,
        "canvas": {"width": model.canvas, "height": model.canvas},
        "directions": list(model.directions),
        "passes": passes,
        "animations": out_animations,
    }


def dumps(data: Mapping[str, Any]) -> str:
    """The text of the JSON file: indented, keys in insertion order, with a
    final newline."""
    return json.dumps(data, indent=2, ensure_ascii=False) + "\n"


# ---- pieces ----------------------------------------------------------------------


def _passes(model: ModelInfo, atlases: Mapping[str, Sequence[AtlasInfo]]) -> dict[str, Any]:
    wanted = [naming.BODY] + ([naming.SHADOW] if model.has_shadow else [])
    passes: dict[str, Any] = {}
    for pass_name in wanted:
        if pass_name not in atlases:
            raise ExportError(
                "json.incomplete",
                f"Faltan los atlas de la pasada «{pass_name}».",
                exit_code=ExitCode.RENDER,
                **{"pass": pass_name},
            )
        passes[pass_name] = {
            "atlases": [
                {
                    "name": a.name,
                    "file": f"{a.name}.png",
                    "width": a.width,
                    "height": a.height,
                }
                for a in atlases[pass_name]
            ]
        }
    return passes


def _index_records(
    model: ModelInfo,
    animations: Sequence[AnimationInfo],
    records: Sequence[FrameRecord],
) -> dict[tuple[str, str, int], FrameRecord]:
    known_animations = {a.name for a in animations}
    known_directions = set(model.directions)
    by_key: dict[tuple[str, str, int], FrameRecord] = {}
    for record in records:
        key = (record.animation, record.direction, record.index)
        if (
            record.animation not in known_animations
            or record.direction not in known_directions
            or key in by_key
        ):
            raise ExportError(
                "json.unknown_record",
                "Hay un fotograma de una animación o dirección que no existe, o repetido.",
                exit_code=ExitCode.RENDER,
                animation=record.animation,
                direction=record.direction,
                index=record.index,
            )
        by_key[key] = record
    return by_key


def _incomplete(animation: str, direction: str | None) -> ExportError:
    context: dict[str, object] = {"animation": animation}
    if direction is not None:
        context["direction"] = direction
    return ExportError(
        "json.incomplete",
        "A la animación le faltan fotogramas, o no tiene los mismos en todas las direcciones.",
        exit_code=ExitCode.RENDER,
        **context,
    )


def _frame(
    model: ModelInfo,
    atlases: Mapping[str, Sequence[AtlasInfo]],
    animation: str,
    direction: str,
    index: int,
    record: FrameRecord,
) -> dict[str, Any]:
    name = naming.frame_name(model.model, animation, direction, index)
    frame: dict[str, Any] = {"name": name, "index": index}
    if record.depth is not None:
        frame["depth"] = record.depth
    frame["body"] = _entry(
        record.body, atlases[naming.BODY], model.pivot_canvas, name,
        shadow=False, empty_allowed=model.empty_body,
    )
    if model.has_shadow:
        if record.shadow is None:
            raise _invalid_entry(name, "falta la sombra")
        frame["shadow"] = _entry(
            record.shadow, atlases[naming.SHADOW], model.pivot_canvas, name,
            shadow=True, empty_allowed=True,
        )
    elif record.shadow is not None:
        raise _invalid_entry(name, "el modelo no lleva sombra")
    return frame


def _entry(
    entry: PassEntry,
    pass_atlases: Sequence[AtlasInfo],
    pivot_canvas: tuple[float, float],
    frame: str,
    *,
    shadow: bool,
    empty_allowed: bool,
) -> dict[str, Any]:
    if entry.empty:
        if not empty_allowed:
            raise _invalid_entry(frame, "el cuerpo no puede estar vacío")
        return {"empty": True}
    if (
        not _is_index(entry.atlas, len(pass_atlases))
        or not _is_rect(entry.rect)
        or not _is_offset(entry.offset)
    ):
        raise _invalid_entry(frame, "el atlas, el rectángulo o el desplazamiento no son válidos")
    x, y, w, h = entry.rect  # type: ignore[misc]
    ox, oy = entry.offset  # type: ignore[misc]
    out: dict[str, Any] = {}
    if shadow:
        out["empty"] = False
    out.update(
        {
            "atlas": pass_atlases[entry.atlas].name,  # type: ignore[index]
            "rect": {"x": x, "y": y, "w": w, "h": h},
            "offset": {"x": ox, "y": oy},
            "pivot_canvas": {"x": pivot_canvas[0], "y": pivot_canvas[1]},
            "pivot_trimmed": {"x": pivot_canvas[0] - ox, "y": pivot_canvas[1] - oy},
        }
    )
    return out


def _invalid_entry(frame: str, reason: str) -> ExportError:
    return ExportError(
        "json.invalid_entry",
        f"El fotograma no se puede describir: {reason}.",
        exit_code=ExitCode.RENDER,
        frame=frame,
    )


def _is_int(value: object) -> bool:
    return isinstance(value, int) and not isinstance(value, bool)


def _is_index(value: object, count: int) -> bool:
    return _is_int(value) and 0 <= value < count  # type: ignore[operator]


def _is_rect(value: object) -> bool:
    return (
        isinstance(value, tuple)
        and len(value) == 4
        and all(_is_int(v) for v in value)
        and value[0] >= 0
        and value[1] >= 0
        and value[2] >= 1
        and value[3] >= 1
    )


def _is_offset(value: object) -> bool:
    return (
        isinstance(value, tuple)
        and len(value) == 2
        and all(_is_int(v) for v in value)
        and value[0] >= 0
        and value[1] >= 0
    )
