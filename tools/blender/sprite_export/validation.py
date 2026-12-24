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
    "layer",
    "holdout",
    "depth",
    "render_box",
    "atlas_group",
    "only_directions",
    "origin_check",
)
_REQUIRED = ("model", "type", "blend", "source", "directions", "animations")
_ANIMATION_FIELDS = ("name", "action", "start", "end", "loop")
_ANIMATION_REQUIRED = ("name", "action", "start", "end")
_SOURCE_KINDS = ("collection", "object")
_ATLAS_GROUPS = ("model", "clip")
_LAYER_FIELDS = ("kind", "variant", "silhouette")
# Whether each kind of layer has a variant and a silhouette (spec 010, RF-5).
_LAYER_KINDS = {
    "body": (False, True),
    "features": (False, True),
    "outfit": (True, True),
    "hair": (True, True),
    "tool": (True, False),
}
_PLAYER_TYPE = "player"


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

    kind = _check_layer(check, data) if "layer" in data else None
    if "holdout" in data:
        _check_holdout(check, data, kind)
    if "depth" in data and not isinstance(data["depth"], bool):
        check.error("manifest.invalid_field", "Debe ser true o false.", "depth")
    if "render_box" in data and not isinstance(data["render_box"], bool):
        check.error("manifest.invalid_field", "Debe ser true o false.", "render_box")
    if "origin_check" in data and not isinstance(data["origin_check"], bool):
        check.error("manifest.invalid_field", "Debe ser true o false.", "origin_check")
    elif data.get("origin_check") is False and "layer" in data:
        check.error(
            "manifest.layer_origin_check",
            "Una capa del jugador comprueba siempre su origen: origin_check false es solo para las referencias.",
            "origin_check",
        )
    if "atlas_group" in data and data["atlas_group"] not in _ATLAS_GROUPS:
        check.error(
            "manifest.unknown_atlas_group",
            f"La agrupación de los atlas debe ser una de {list(_ATLAS_GROUPS)}.",
            "atlas_group",
            value=data["atlas_group"],
        )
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
        return
    if "only_directions" in data:
        _check_only_directions(check, config, data, type_is_valid)


def _check_only_directions(check: _Check, config: Config, data: dict, type_is_valid: bool) -> None:
    value = data["only_directions"]
    names = (
        directions.resolve_directions(config, data["type"], data["directions"])
        if type_is_valid
        else directions.directions_for_count(config, data["directions"])
    )
    valid = (
        isinstance(value, list)
        and bool(value)
        and all(isinstance(item, str) and item in names for item in value)
        and len(set(value)) == len(value)
    )
    if not valid:
        check.error(
            "manifest.invalid_field",
            f"Debe ser una lista no vacía de direcciones distintas entre {', '.join(names)}.",
            "only_directions",
        )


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


def _check_layer(check: _Check, data: dict) -> str | None:
    """Check the field layer and what it asks of the rest of the manifest;
    the kind of layer when it is a known one."""
    layer = data["layer"]
    if not isinstance(layer, dict):
        check.error("manifest.invalid_field", "Debe ser un objeto {kind, variant, silhouette}.", "layer")
        return None
    if data.get("type") != _PLAYER_TYPE:
        check.error(
            "manifest.layer_not_player",
            "Solo un modelo de tipo player puede ser una capa.",
            "layer",
            type=data.get("type"),
        )
    if data.get("shadow", True) is not False:
        check.error(
            "manifest.layer_shadow",
            "Una capa del jugador no tiene sombra: debe llevar shadow false.",
            "shadow",
        )
    for key in layer:
        if key not in _LAYER_FIELDS:
            check.error("manifest.unknown_field", "El campo no existe en una capa.", f"layer.{key}")
    if "kind" not in layer:
        check.error("manifest.missing_field", "Falta un campo obligatorio.", "layer.kind")
        return None
    kind = layer["kind"]
    if not isinstance(kind, str) or kind not in _LAYER_KINDS:
        check.error(
            "manifest.unknown_layer_kind",
            f"El tipo de capa debe ser uno de {list(_LAYER_KINDS)}.",
            "layer.kind",
            value=kind,
        )
        return None
    for key, wanted in zip(("variant", "silhouette"), _LAYER_KINDS[kind]):
        field = f"layer.{key}"
        if not wanted:
            if key in layer:
                check.error("manifest.invalid_field", f"Una capa {kind} no tiene {key}.", field)
        elif key not in layer:
            check.error("manifest.missing_field", "Falta un campo obligatorio.", field)
        elif not _is_name(layer[key]):
            check.error("manifest.invalid_field", "Debe ser un nombre.", field)
    return kind


def _check_holdout(check: _Check, data: dict, kind: str | None) -> None:
    value = data["holdout"]
    if kind == "body":
        check.error(
            "manifest.holdout_on_body",
            "El cuerpo es la capa que tapa a las demás: no puede tener holdout.",
            "holdout",
        )
        return
    source = data.get("source")
    source_name = (
        next(iter(source.values())) if isinstance(source, dict) and len(source) == 1 else None
    )
    valid = (
        isinstance(value, list)
        and bool(value)
        and all(_is_name(name) for name in value)
        and len(set(value)) == len(value)
        and source_name not in value
    )
    if not valid:
        check.error(
            "manifest.invalid_field",
            "Debe ser una lista de colecciones distintas, sin la del modelo.",
            "holdout",
        )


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
