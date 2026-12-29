"""Loads and validates export_config.json.

The figures of GDD section 13 (fps, directions, atlas size, canvases) live in
that file, not in the code (spec 006, RNF-7). Only numpy APIs available in
numpy 2.3.4 may be used elsewhere in the tool; this module needs none.
"""
from __future__ import annotations

import json
import math
import re
from dataclasses import dataclass
from pathlib import Path
from types import MappingProxyType
from typing import Any, Mapping

from .errors import ExitCode, ExportError

DEFAULT_CONFIG_PATH = Path(__file__).resolve().parent.parent / "export_config.json"

_TYPE_NAME = re.compile(r"^[a-z][a-z0-9_]*$")
_DIRECTION_NAME = re.compile(r"^[a-z]+$")


@dataclass(frozen=True)
class QualityConfig:
    """Thresholds of the image checks of the vertical slice (spec 007).

    Several are starting values to be tuned with the first real render.
    """

    edge_margin_px: int
    pure_pixel_alpha_min: int
    pure_pixels_max: int  # pure black or white pixels allowed in a frame
    layer_pure_pixels_max: int  # the same for a layer of the player (border render; spec 010d)
    flat_block_px: int
    flat_block_alpha_min: int
    flat_block_std_min: float
    flat_blocks_max_fraction: float
    outline_alpha_min: int
    outline_alpha_max: int
    outline_interior_alpha_min: int
    outline_luminance_ratio: float
    outline_max_fraction: float
    # The same limit for the layers of the player (spec 010b2, T5): the dark edge of the
    # cloth against its surroundings is larger than the fur's.
    layer_outline_max_fraction: float
    loop_jump_ratio: float
    loop_jump_floor: float
    stance_height_tiles: float
    stride_speed_tolerance: float
    duration_tolerance_frames: float
    plumage_hue_degrees: float
    # The neutral composition of the layers against the reference render
    # (spec 010, RF-15), in levels of 0 to 255.
    reference_mean_max: float
    reference_far_level: int
    reference_far_max_fraction: float
    reference_hair_mean_max: float
    reference_hair_far_max_fraction: float
    reference_loose_hair_mean_max: float
    reference_loose_hair_far_max_fraction: float
    dog_height_tiles: tuple[float, float]
    hen_height_tiles: tuple[float, float]
    player_height_tiles: tuple[float, float]
    player_heads: float  # the proportion of the player in heads (spec 010, RF-7: only informs)
    dog_head_ratio: tuple[float, float]
    dog_leg_ratio: tuple[float, float]


@dataclass(frozen=True)
class Config:
    """Validated, immutable export configuration."""

    format_version: str
    fps: int
    atlas_max_size: int
    atlas_margin: int
    max_atlases_per_pass: int
    canvas_default: int
    canvas_allowed: tuple[int, ...]
    directions_eight: tuple[str, ...]
    directions_four: tuple[str, ...]
    direction_count_by_type: Mapping[str, int]
    origin_tolerance_tiles: float
    in_place_tolerance_tiles: float
    identifier_max_length: int
    max_frames_per_direction: int
    render_samples_body: int
    render_samples_shadow: int
    render_seed: int
    shadow_alpha_floor: float
    body_alpha_floor: float
    render_denoise: bool
    render_sample_clamp: float
    render_box_margin_px: int  # margin of the box of a border render (spec 010, RNF-3)
    quality: QualityConfig

    def directions_for_type(self, model_type: str) -> tuple[str, ...]:
        """The directions the GDD assigns to a model type."""
        count = self.direction_count_by_type.get(model_type)
        if count is None:
            raise ExportError(
                "config.unknown_type",
                "El tipo de modelo no existe en la configuración.",
                type=model_type,
            )
        return self.directions_eight if count == 8 else self.directions_four


def load_config(path: Path | str = DEFAULT_CONFIG_PATH) -> Config:
    """Read and validate the configuration file."""
    try:
        text = Path(path).read_text(encoding="utf-8")
    except OSError as error:
        raise ExportError(
            "config.unreadable",
            f"No se puede leer la configuración {path}: {error.strerror or error}.",
            exit_code=ExitCode.USAGE,
        ) from error
    try:
        data = json.loads(text)
    except json.JSONDecodeError as error:
        raise ExportError(
            "config.malformed",
            f"La configuración {path} no es un JSON válido: {error}.",
            exit_code=ExitCode.USAGE,
        ) from error
    if not isinstance(data, dict):
        raise ExportError(
            "config.malformed",
            f"La configuración {path} debe ser un objeto JSON.",
            exit_code=ExitCode.USAGE,
        )
    return parse_config(data)


def parse_config(data: Mapping[str, Any]) -> Config:
    """Validate a configuration dict and build a Config."""
    atlas = _section(data, "atlas")
    canvas = _section(data, "canvas")
    directions = _section(data, "directions")
    tolerances = _section(data, "tolerances")
    names = _section(data, "names")
    render = _section(data, "render")

    format_version = _require(data, "format_version")
    if not isinstance(format_version, str) or not format_version:
        raise _invalid("format_version", "debe ser un texto no vacío")

    atlas_max_size = _integer(atlas, "atlas.max_size", "max_size", minimum=1)
    atlas_margin = _integer(atlas, "atlas.margin", "margin", minimum=0)
    if 2 * atlas_margin >= atlas_max_size:
        raise _invalid("atlas.margin", "no deja sitio en el atlas")

    canvas_allowed = _canvas_allowed(canvas, atlas_max_size)
    canvas_default = _integer(canvas, "canvas.default", "default", minimum=1)
    if canvas_default not in canvas_allowed:
        raise _invalid("canvas.default", "debe estar entre los lienzos permitidos")

    eight = _direction_names(directions, "eight", 8)
    four = _direction_names(directions, "four", 4)
    if not set(four) <= set(eight):
        raise _invalid("directions.four", "debe ser parte de las 8 direcciones")

    return Config(
        format_version=format_version,
        fps=_integer(data, "fps", "fps", minimum=1),
        atlas_max_size=atlas_max_size,
        atlas_margin=atlas_margin,
        max_atlases_per_pass=_integer(atlas, "atlas.max_per_pass", "max_per_pass", minimum=1),
        canvas_default=canvas_default,
        canvas_allowed=canvas_allowed,
        directions_eight=eight,
        directions_four=four,
        direction_count_by_type=_counts_by_type(directions),
        origin_tolerance_tiles=_number(tolerances, "tolerances.origin_tiles", "origin_tiles"),
        in_place_tolerance_tiles=_number(
            tolerances, "tolerances.in_place_tiles", "in_place_tiles"
        ),
        identifier_max_length=_integer(names, "names.max_length", "max_length", minimum=1),
        max_frames_per_direction=_integer(
            names, "names.max_frames_per_direction", "max_frames_per_direction", minimum=1
        ),
        render_samples_body=_integer(render, "render.samples_body", "samples_body", minimum=1),
        render_samples_shadow=_integer(
            render, "render.samples_shadow", "samples_shadow", minimum=1
        ),
        render_seed=_integer(render, "render.seed", "seed", minimum=0),
        shadow_alpha_floor=_alpha_floor(render, "shadow_alpha_floor"),
        body_alpha_floor=_alpha_floor(render, "body_alpha_floor"),
        render_denoise=_boolean(render, "render.denoise", "denoise"),
        render_sample_clamp=_number(render, "render.sample_clamp", "sample_clamp"),
        render_box_margin_px=_integer(render, "render.box_margin_px", "box_margin_px", minimum=0),
        quality=_quality(_section(data, "quality")),
    )


# ---- helpers ------------------------------------------------------------


def _invalid(path: str, reason: str) -> ExportError:
    return ExportError(
        "config.invalid",
        f"Configuración no válida: «{path}» {reason}.",
        exit_code=ExitCode.USAGE,
    )


def _require(node: Mapping[str, Any], key: str, path: str | None = None) -> Any:
    if key not in node:
        raise _invalid(path or key, "falta")
    return node[key]


def _section(data: Mapping[str, Any], name: str) -> Mapping[str, Any]:
    value = _require(data, name)
    if not isinstance(value, dict):
        raise _invalid(name, "debe ser un objeto")
    return value


def _integer(node: Mapping[str, Any], path: str, key: str, *, minimum: int) -> int:
    value = _require(node, key, path)
    if isinstance(value, bool) or not isinstance(value, int):
        raise _invalid(path, "debe ser un número entero")
    if value < minimum:
        raise _invalid(path, f"debe ser como mínimo {minimum}")
    return value


def _boolean(node: Mapping[str, Any], path: str, key: str) -> bool:
    value = _require(node, key, path)
    if not isinstance(value, bool):
        raise _invalid(path, "debe ser true o false")
    return value


def _number(node: Mapping[str, Any], path: str, key: str) -> float:
    value = _require(node, key, path)
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        raise _invalid(path, "debe ser un número")
    if not math.isfinite(value):
        raise _invalid(path, "debe ser un número finito")
    if value < 0:
        raise _invalid(path, "no puede ser negativo")
    return value


def _alpha_floor(render: Mapping[str, Any], key: str) -> float:
    path = f"render.{key}"
    value = _number(render, path, key)
    if value >= 1:
        raise _invalid(path, "debe ser menor que 1")
    return value


def _quality(node: Mapping[str, Any]) -> QualityConfig:
    def whole(key: str, *, minimum: int = 0, maximum: int | None = None) -> int:
        path = f"quality.{key}"
        value = _integer(node, path, key, minimum=minimum)
        if maximum is not None and value > maximum:
            raise _invalid(path, f"debe ser como máximo {maximum}")
        return value

    def fraction(key: str, *, minimum: float = 0.0, exclusive_min: bool = False) -> float:
        path = f"quality.{key}"
        value = _number(node, path, key)
        if value > 1 or value < minimum or (exclusive_min and value == minimum):
            raise _invalid(path, "debe estar entre 0 y 1")
        return value

    alpha_min = whole("outline_alpha_min", maximum=255)
    alpha_max = whole("outline_alpha_max", maximum=255)
    if alpha_min > alpha_max:
        raise _invalid("quality.outline_alpha_min", "no puede superar outline_alpha_max")
    loop_ratio = _number(node, "quality.loop_jump_ratio", "loop_jump_ratio")
    if loop_ratio < 1:
        raise _invalid("quality.loop_jump_ratio", "debe ser como mínimo 1")
    hue_tolerance = _number(node, "quality.plumage_hue_degrees", "plumage_hue_degrees")
    if hue_tolerance > 180:
        raise _invalid("quality.plumage_hue_degrees", "no puede superar 180 grados")
    return QualityConfig(
        edge_margin_px=whole("edge_margin_px"),
        pure_pixel_alpha_min=whole("pure_pixel_alpha_min", maximum=255),
        pure_pixels_max=whole("pure_pixels_max"),
        layer_pure_pixels_max=whole("layer_pure_pixels_max"),
        flat_block_px=whole("flat_block_px", minimum=1),
        flat_block_alpha_min=whole("flat_block_alpha_min", maximum=255),
        flat_block_std_min=_number(node, "quality.flat_block_std_min", "flat_block_std_min"),
        flat_blocks_max_fraction=fraction("flat_blocks_max_fraction"),
        outline_alpha_min=alpha_min,
        outline_alpha_max=alpha_max,
        outline_interior_alpha_min=whole("outline_interior_alpha_min", maximum=255),
        outline_luminance_ratio=fraction("outline_luminance_ratio", exclusive_min=True),
        outline_max_fraction=fraction("outline_max_fraction"),
        layer_outline_max_fraction=fraction("layer_outline_max_fraction"),
        loop_jump_ratio=loop_ratio,
        loop_jump_floor=_number(node, "quality.loop_jump_floor", "loop_jump_floor"),
        stance_height_tiles=_number(node, "quality.stance_height_tiles", "stance_height_tiles"),
        stride_speed_tolerance=fraction("stride_speed_tolerance"),
        duration_tolerance_frames=_number(
            node, "quality.duration_tolerance_frames", "duration_tolerance_frames"
        ),
        plumage_hue_degrees=hue_tolerance,
        reference_mean_max=_level(node, "reference_mean_max"),
        reference_far_level=whole("reference_far_level", maximum=255),
        reference_far_max_fraction=fraction("reference_far_max_fraction"),
        reference_hair_mean_max=_level(node, "reference_hair_mean_max"),
        reference_hair_far_max_fraction=fraction("reference_hair_far_max_fraction"),
        reference_loose_hair_mean_max=_level(node, "reference_loose_hair_mean_max"),
        reference_loose_hair_far_max_fraction=fraction("reference_loose_hair_far_max_fraction"),
        dog_height_tiles=_range(node, "dog_height_tiles"),
        hen_height_tiles=_range(node, "hen_height_tiles"),
        player_height_tiles=_range(node, "player_height_tiles"),
        player_heads=_positive(node, "player_heads"),
        dog_head_ratio=_range(node, "dog_head_ratio"),
        dog_leg_ratio=_range(node, "dog_leg_ratio"),
    )


def _positive(node: Mapping[str, Any], key: str) -> float:
    path = f"quality.{key}"
    value = _number(node, path, key)
    if value <= 0:
        raise _invalid(path, "debe ser mayor que 0")
    return value


def _level(node: Mapping[str, Any], key: str) -> float:
    """A level of colour from 0 to 255, decimals allowed."""
    path = f"quality.{key}"
    value = _number(node, path, key)
    if not 0 <= value <= 255:
        raise _invalid(path, "debe estar entre 0 y 255")
    return value


def _range(node: Mapping[str, Any], key: str) -> tuple[float, float]:
    path = f"quality.{key}"
    value = _require(node, key, path)
    if not isinstance(value, list) or len(value) != 2:
        raise _invalid(path, "debe ser una lista [mínimo, máximo]")
    low, high = (_number({"v": bound}, path, "v") for bound in value)
    if low > high:
        raise _invalid(path, "el mínimo no puede superar el máximo")
    return (low, high)


def _canvas_allowed(canvas: Mapping[str, Any], atlas_max_size: int) -> tuple[int, ...]:
    path = "canvas.allowed"
    value = _require(canvas, "allowed", path)
    if not isinstance(value, list) or not value:
        raise _invalid(path, "debe ser una lista con al menos un lienzo")
    for size in value:
        if isinstance(size, bool) or not isinstance(size, int) or size < 1:
            raise _invalid(path, "solo admite enteros positivos")
        if size > atlas_max_size:
            raise _invalid(path, "no puede superar el tamaño máximo del atlas")
    if len(set(value)) != len(value):
        raise _invalid(path, "no puede repetir lienzos")
    return tuple(value)


def _direction_names(directions: Mapping[str, Any], key: str, count: int) -> tuple[str, ...]:
    path = f"directions.{key}"
    value = _require(directions, key, path)
    if not isinstance(value, list) or len(value) != count:
        raise _invalid(path, f"debe tener {count} direcciones")
    for name in value:
        if not isinstance(name, str) or not _DIRECTION_NAME.match(name):
            raise _invalid(path, "solo admite nombres en minúsculas")
    if len(set(value)) != count:
        raise _invalid(path, "no puede repetir direcciones")
    return tuple(value)


def _counts_by_type(directions: Mapping[str, Any]) -> Mapping[str, int]:
    path = "directions.by_type"
    value = _require(directions, "by_type", path)
    if not isinstance(value, dict) or not value:
        raise _invalid(path, "debe tener al menos un tipo de modelo")
    for name, count in value.items():
        if not _TYPE_NAME.match(name):
            raise _invalid(path, f"el tipo «{name}» no tiene un nombre válido")
        if isinstance(count, bool) or count not in (4, 8):
            raise _invalid(path, f"el tipo «{name}» debe tener 4 u 8 direcciones")
    return MappingProxyType(dict(value))
