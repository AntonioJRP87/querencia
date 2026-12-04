"""Validations that run before rendering (spec 006, RF-3, RF-4).

Every check collects its errors in a ValidationReport instead of stopping at
the first one, so the artist can fix everything before a long render. Checks
that need Blender (the model, its actions, its origin) live in the Blender
adapter; the 999-frame limit needs the frame rate of the artist's file, which
the adapter provides, so it has its own function.
"""
from __future__ import annotations

from pathlib import Path
from typing import Any

from . import directions, naming, timing
from .config import Config
from .errors import ExportError, ValidationReport
from .manifest import Manifest, build_manifest, read_manifest_data

_TOP_FIELDS = (
    "model",
    "type",
    "blend",
    "source",
    "armature",
    "front",
    "directions",
    "canvas",
    "shadow",
    "animations",
)
_REQUIRED = ("model", "type", "blend", "source", "directions", "animations")
_ANIMATION_FIELDS = ("name", "action", "start", "end", "loop")
_ANIMATION_REQUIRED = ("name", "action", "start", "end")
_SOURCE_KINDS = ("collection", "object")


def load_and_validate(
    path: Path | str, config: Config
) -> tuple[Manifest | None, ValidationReport]:
    """Read a manifest file and validate it; the manifest is None when there
    is any error."""
    report = ValidationReport()
    try:
        data = read_manifest_data(path)
    except ExportError as error:
        report.add_error(error)
        return None, report
    report.merge(validate_manifest_data(data, config))
    if not report.ok:
        return None, report
    manifest = build_manifest(data, Path(path).parent, config, path=Path(path))
    return manifest, report


def validate_manifest_data(data: Any, config: Config) -> ValidationReport:
    """Check every field of a manifest dict. Returns all the errors found."""
    report = ValidationReport()
    if not isinstance(data, dict):
        report.add_error(ExportError("manifest.malformed", "El manifiesto debe ser un objeto JSON."))
        return report
    check = _Check(report, data.get("model") if isinstance(data.get("model"), str) else None)

    for key in data:
        if key not in _TOP_FIELDS:
            check.error("manifest.unknown_field", "El campo no existe en un manifiesto.", key)
    for key in _REQUIRED:
        if key not in data:
            check.error("manifest.missing_field", "Falta un campo obligatorio.", key)

    if "model" in data:
        check.existing(naming.check_identifier(data["model"], config, "model"))

    type_is_valid = False
    if "type" in data:
        value = data["type"]
        type_is_valid = isinstance(value, str) and value in config.direction_count_by_type
        if not type_is_valid:
            check.error(
                "manifest.unknown_type",
                "El tipo de modelo no existe en la configuración.",
                "type",
                type=value,
            )

    if "blend" in data:
        value = data["blend"]
        if not isinstance(value, str) or not value.endswith(".blend"):
            check.error(
                "manifest.invalid_field",
                "Debe ser la ruta de un archivo .blend.",
                "blend",
            )

    if "source" in data:
        _check_source(check, data["source"])

    if "armature" in data and not _is_name(data["armature"]):
        check.error("manifest.invalid_field", "Debe ser el nombre de un objeto.", "armature")

    if "front" in data:
        check.existing(directions.check_front(data["front"]), field="front")

    if "directions" in data:
        _check_directions(check, config, data, type_is_valid)

    if "canvas" in data:
        value = data["canvas"]
        if not _is_int(value) or value not in config.canvas_allowed:
            check.error(
                "manifest.invalid_field",
                f"El lienzo debe ser uno de {list(config.canvas_allowed)}.",
                "canvas",
                value=value,
            )

    if "shadow" in data and not isinstance(data["shadow"], bool):
        check.error("manifest.invalid_field", "Debe ser true o false.", "shadow")

    if "animations" in data:
        _check_animations(check, config, data["animations"])
    return report


def check_blend_exists(manifest: Manifest) -> ExportError | None:
    """The error when the model's .blend file is not there."""
    if manifest.blend.is_file():
        return None
    return ExportError(
        "manifest.blend_missing",
        "No existe el archivo .blend del modelo.",
        model=manifest.model,
        blend=str(manifest.blend),
    )


def check_frame_counts(manifest: Manifest, source_fps: object, config: Config) -> ValidationReport:
    """Report the animations with more frames per direction than allowed,
    given the frame rate of the artist's file."""
    report = ValidationReport()
    check = _Check(report, manifest.model)
    for animation in manifest.animations:
        try:
            count = timing.frame_count(animation.start, animation.end, source_fps, config.fps)  # type: ignore[arg-type]
        except ExportError as error:
            check.existing(error)
            break  # the frame rate is wrong for every animation: say it once
        check.existing(naming.check_frame_count(count, config, animation.name))
    return report


# ---- field checks --------------------------------------------------------------------------


def _check_source(check: _Check, value: object) -> None:
    valid = (
        isinstance(value, dict)
        and len(value) == 1
        and next(iter(value)) in _SOURCE_KINDS
        and _is_name(next(iter(value.values())))
    )
    if not valid:
        check.error(
            "manifest.invalid_field",
            'Debe ser {"collection": "<nombre>"} o {"object": "<nombre>"}.',
            "source",
        )


def _check_directions(check: _Check, config: Config, data: dict, type_is_valid: bool) -> None:
    value = data["directions"]
    try:
        if type_is_valid:
            directions.resolve_directions(config, data["type"], value)
        else:
            directions.directions_for_count(config, value)
    except ExportError as error:
        check.existing(error, field="directions")


def _check_animations(check: _Check, config: Config, animations: object) -> None:
    if not isinstance(animations, list):
        check.error("manifest.invalid_field", "Debe ser una lista de animaciones.", "animations")
        return
    if not animations:
        check.error(
            "manifest.no_animations",
            "El manifiesto debe tener al menos una animación.",
            "animations",
        )
        return
    seen: set[str] = set()
    for index, item in enumerate(animations):
        prefix = f"animations[{index}]"
        if not isinstance(item, dict):
            check.error("manifest.invalid_field", "Cada animación debe ser un objeto.", prefix)
            continue
        for key in item:
            if key not in _ANIMATION_FIELDS:
                check.error(
                    "manifest.unknown_field",
                    "El campo no existe en una animación.",
                    f"{prefix}.{key}",
                )
        for key in _ANIMATION_REQUIRED:
            if key not in item:
                check.error("manifest.missing_field", "Falta un campo obligatorio.", f"{prefix}.{key}")

        name = item.get("name")
        if "name" in item:
            problem = naming.check_identifier(name, config, f"{prefix}.name")
            check.existing(problem)
            if problem is None:
                if name in seen:
                    check.error(
                        "manifest.duplicate_animation",
                        "Hay dos animaciones con el mismo nombre.",
                        f"{prefix}.name",
                        animation=name,
                    )
                seen.add(name)
        if "action" in item and not _is_name(item["action"]):
            check.error(
                "manifest.invalid_field",
                "Debe ser el nombre de una acción.",
                f"{prefix}.action",
            )
        starts_ok = ends_ok = True
        for key in ("start", "end"):
            if key in item and not _is_int(item[key]):
                check.error(
                    "manifest.invalid_field",
                    "Debe ser un número entero de fotograma.",
                    f"{prefix}.{key}",
                )
                if key == "start":
                    starts_ok = False
                else:
                    ends_ok = False
        if (
            starts_ok
            and ends_ok
            and "start" in item
            and "end" in item
            and item["start"] > item["end"]
        ):
            check.error(
                "manifest.invalid_range",
                "El fotograma inicial no puede ser posterior al final.",
                prefix,
                animation=name,
                start=item["start"],
                end=item["end"],
            )
        if "loop" in item and not isinstance(item["loop"], bool):
            check.error("manifest.invalid_field", "Debe ser true o false.", f"{prefix}.loop")


# ---- helpers --------------------------------------------------------------------------------


class _Check:
    """Adds errors to a report with the model name in their context."""

    def __init__(self, report: ValidationReport, model: str | None) -> None:
        self.report = report
        self.model = model

    def error(self, code: str, message: str, field: str, **context: object) -> None:
        self.existing(ExportError(code, message, field=field, **context))

    def existing(self, error: ExportError | None, field: str | None = None) -> None:
        if error is None:
            return
        if field is not None:
            error.context.setdefault("field", field)
        if self.model is not None:
            error.context.setdefault("model", self.model)
        self.report.add_error(error)


def _is_int(value: object) -> bool:
    return isinstance(value, int) and not isinstance(value, bool)


def _is_name(value: object) -> bool:
    return isinstance(value, str) and bool(value)
