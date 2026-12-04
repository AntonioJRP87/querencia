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
    shadow_margin_px: int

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
        shadow_alpha_floor=_alpha_floor(render),
        shadow_margin_px=_integer(render, "render.shadow_margin_px", "shadow_margin_px", minimum=0),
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


def _number(node: Mapping[str, Any], path: str, key: str) -> float:
    value = _require(node, key, path)
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        raise _invalid(path, "debe ser un número")
    if not math.isfinite(value):
        raise _invalid(path, "debe ser un número finito")
    if value < 0:
        raise _invalid(path, "no puede ser negativo")
    return value


def _alpha_floor(render: Mapping[str, Any]) -> float:
    path = "render.shadow_alpha_floor"
    value = _number(render, path, "shadow_alpha_floor")
    if value >= 1:
        raise _invalid(path, "debe ser menor que 1")
    return value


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
