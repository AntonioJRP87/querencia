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
    layer       for a layer of the player (spec 010): {kind, variant,
                silhouette}; kind is body, features, outfit, hair or tool
                (optional)
    holdout     collections that hide the model without being drawn, such as
                the body for the other layers (default: none)
    depth       whether each frame records its distance to the camera
                (default: false)
    render_box  whether to render only the box that holds the model (a border
                render; spec 010d), for the layers of the player, whose canvas is
                mostly empty (default: false, the whole canvas)
    atlas_group "model" packs all the frames together; "clip" packs each
                animation and direction apart (default: "model")
    only_directions
                a subset of the directions to render, for the reference renders
                of the player, which are compared in two of them (default: all)
    origin_check
                whether the origin must be the centre of the base of the model
                (default: true). A reference render of the player (a whole look
                in one collection) turns it off: its box is off-centre by what
                the clothes add on one side, and its pivot is still the origin
                of the body, as in the layers.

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
class LayerSpec:
    """Which layer of the player a model is (spec 010)."""

    kind: str  # body, features, outfit, hair or tool
    variant: str | None  # the outfit, hairstyle or tool; None for body and features
    silhouette: str | None  # None for a tool, the same for both silhouettes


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
    layer: LayerSpec | None = None
    holdout: tuple[str, ...] = ()
    depth: bool = False
    atlas_group: str = "model"
    render_box: bool = False
    only_directions: tuple[str, ...] = ()
    origin_check: bool = True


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
        layer=_layer(data.get("layer")),
        holdout=tuple(data.get("holdout", ())),
        depth=data.get("depth", False),
        atlas_group=data.get("atlas_group", "model"),
        render_box=data.get("render_box", False),
        only_directions=tuple(data.get("only_directions", ())),
        origin_check=data.get("origin_check", True),
    )


def _layer(data: Mapping[str, Any] | None) -> LayerSpec | None:
    if data is None:
        return None
    return LayerSpec(
        kind=data["kind"],
        variant=data.get("variant"),
        silhouette=data.get("silhouette"),
    )
