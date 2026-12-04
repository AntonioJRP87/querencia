"""The manifest of a model: what the artist writes to describe it (spec 006,
RF-1).

A manifest is a JSON file with these fields:

    model       identifier of the model (required)
    type        model type: player, dog, farm_animal, neighbor, wildlife (required)
    blend       path of the .blend file, relative to the manifest (required)
    source      {"collection": "<name>"} or {"object": "<name>"} (required)
    armature    name of the animated object; by default the only one (optional)
    front       axis the model's front looks at: +X, -X, +Y or -Y (default -Y)
    directions  8 or 4, as the type requires (required)
    canvas      canvas size in pixels, one of the configured (default: 512)
    shadow      whether a shadow pass is exported (default: true)
    animations  list of {name, action, start, end, loop} (required)

This module only reads and builds; ``validation`` checks the fields. A manifest
is built from data that has already been validated.
"""
from __future__ import annotations

import json
import os
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Mapping

from .config import Config
from .directions import DEFAULT_FRONT
from .errors import ExportError


@dataclass(frozen=True)
class AnimationSpec:
    """One animation: the action to play and the range of frames to export."""

    name: str
    action: str
    start: int
    end: int
    loop: bool


@dataclass(frozen=True)
class Manifest:
    model: str
    model_type: str
    blend: Path
    source_kind: str  # "collection" or "object"
    source_name: str
    armature: str | None
    front: str
    directions: int
    canvas: int
    shadow: bool
    animations: tuple[AnimationSpec, ...]
    path: Path | None


def read_manifest_data(path: Path | str) -> dict[str, Any]:
    """The JSON object of a manifest file."""
    try:
        text = Path(path).read_text(encoding="utf-8")
    except OSError as error:
        raise ExportError(
            "manifest.unreadable",
            f"No se puede leer el manifiesto {path}: {error.strerror or error}.",
            manifest=str(path),
        ) from error
    try:
        data = json.loads(text)
    except json.JSONDecodeError as error:
        raise ExportError(
            "manifest.malformed",
            f"El manifiesto {path} no es un JSON válido: {error}.",
            manifest=str(path),
        ) from error
    if not isinstance(data, dict):
        raise ExportError(
            "manifest.malformed",
            f"El manifiesto {path} debe ser un objeto JSON.",
            manifest=str(path),
        )
    return data


def build_manifest(
    data: Mapping[str, Any],
    base_dir: Path | str,
    config: Config,
    path: Path | None = None,
) -> Manifest:
    """Build a Manifest from validated data; ``blend`` is resolved against
    ``base_dir`` (the folder of the manifest file)."""
    (source_kind, source_name), = data["source"].items()
    return Manifest(
        model=data["model"],
        model_type=data["type"],
        blend=Path(os.path.normpath(Path(base_dir) / data["blend"])),
        source_kind=source_kind,
        source_name=source_name,
        armature=data.get("armature"),
        front=data.get("front", DEFAULT_FRONT),
        directions=data["directions"],
        canvas=data.get("canvas", config.canvas_default),
        shadow=data.get("shadow", True),
        animations=tuple(
            AnimationSpec(
                name=item["name"],
                action=item["action"],
                start=item["start"],
                end=item["end"],
                loop=item.get("loop", False),
            )
            for item in data["animations"]
        ),
        path=path,
    )
