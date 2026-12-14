"""Naming convention of the exported files (spec 006, RF-19 to RF-21).

Identifiers (model, animation) are lowercase ASCII letters, digits and hyphens.
The underscore is never part of an identifier: it only separates the parts of a
compound name, so a name can always be split back.

    frame:  <model>_<animation>_<direction>_<NNN>     cow_walk_sw_000
    atlas:  <model>_<pass>_<NN>                       cow_body_00
    atlas of a clip (atlas_group "clip", spec 010):
            <model>_<animation>_<direction>_<pass>_<NN>
                                                      player-body-s1_walk_ne_body_00
    json:   <model>                                   cow.json
"""
from __future__ import annotations

import re

from .config import Config
from .errors import ExportError

BODY = "body"
SHADOW = "shadow"
PASSES = (BODY, SHADOW)

_IDENTIFIER = re.compile(r"[a-z0-9-]+")
_MAX_FRAME_INDEX = 999  # three digits
_MAX_ATLAS_NUMBER = 99  # two digits


def check_identifier(value: object, config: Config, field: str) -> ExportError | None:
    """The error for an invalid model or animation identifier, or None."""
    if (
        not isinstance(value, str)
        or not _IDENTIFIER.fullmatch(value)
        or len(value) > config.identifier_max_length
    ):
        return ExportError(
            "naming.invalid_identifier",
            "El identificador solo admite minúsculas sin acentos, dígitos y guiones "
            f"(sin guion bajo), con un máximo de {config.identifier_max_length} caracteres.",
            field=field,
            value=value,
        )
    return None


def frame_name(model: str, animation: str, direction: str, index: int) -> str:
    """Name of one frame; it is the same for the body and the shadow pass."""
    if not _is_int(index) or not 0 <= index <= _MAX_FRAME_INDEX:
        raise ExportError(
            "naming.index_out_of_range",
            f"El índice de fotograma debe estar entre 0 y {_MAX_FRAME_INDEX}.",
            index=index,
        )
    return f"{model}_{animation}_{direction}_{index:03d}"


def check_frame_count(count: int, config: Config, animation: str) -> ExportError | None:
    """The error when an animation has more frames per direction than allowed."""
    if count > config.max_frames_per_direction:
        return ExportError(
            "naming.too_many_frames",
            f"La animación tiene más de {config.max_frames_per_direction} fotogramas "
            "por dirección; acorta el rango o baja el tamaño de la animación.",
            animation=animation,
            frames=count,
        )
    return None


def atlas_name(model: str, pass_name: str, number: int) -> str:
    """Name (without extension) of one atlas of a pass."""
    return f"{model}_{_pass_part(pass_name, number)}"


def clip_atlas_name(model: str, animation: str, direction: str, pass_name: str, number: int) -> str:
    """Name (without extension) of one atlas of a clip, when each animation and
    direction is packed apart (spec 010)."""
    return f"{model}_{animation}_{direction}_{_pass_part(pass_name, number)}"


def _pass_part(pass_name: str, number: int) -> str:
    if pass_name not in PASSES:
        raise ExportError(
            "naming.unknown_pass",
            "La pasada debe ser «body» o «shadow».",
            **{"pass": pass_name},
        )
    if not _is_int(number) or not 0 <= number <= _MAX_ATLAS_NUMBER:
        raise ExportError(
            "naming.index_out_of_range",
            f"El número de atlas debe estar entre 0 y {_MAX_ATLAS_NUMBER}.",
            number=number,
        )
    return f"{pass_name}_{number:02d}"


def clip_atlas_image_filename(
    model: str, animation: str, direction: str, pass_name: str, number: int
) -> str:
    return f"{clip_atlas_name(model, animation, direction, pass_name, number)}.png"


def check_atlas_count(count: int, config: Config, pass_name: str) -> ExportError | None:
    """The error when a pass needs more atlases than allowed."""
    if count > config.max_atlases_per_pass:
        return ExportError(
            "naming.too_many_atlases",
            f"El modelo necesita {count} atlas en la pasada «{pass_name}» y el máximo es "
            f"{config.max_atlases_per_pass}; reduce los fotogramas o el lienzo.",
            atlases=count,
            **{"pass": pass_name},
        )
    return None


def atlas_image_filename(model: str, pass_name: str, number: int) -> str:
    return f"{atlas_name(model, pass_name, number)}.png"


def model_json_filename(model: str) -> str:
    return f"{model}.json"


def _is_int(value: object) -> bool:
    return isinstance(value, int) and not isinstance(value, bool)


def raw_filename(frame: str, pass_name: str) -> str:
    """Name of the untrimmed render of one pass of a frame (RF-33)."""
    if pass_name not in PASSES:
        raise ExportError(
            "naming.unknown_pass",
            "La pasada debe ser «body» o «shadow».",
            **{"pass": pass_name},
        )
    return f"{frame}_{pass_name}.png"
