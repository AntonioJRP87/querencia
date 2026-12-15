"""Checks of a whole export for the vertical slice (spec 007a, RF-19, RF-20,
RF-23, RF-24): every frame goes through the image checks and every looping
animation through the loop check; the results are one line per check."""
from __future__ import annotations

from dataclasses import dataclass, replace
from pathlib import Path
from typing import Mapping, Sequence

from . import naming, timing
from .config import Config
from .errors import ExportError
from .exported import ExportedModel
from .quality import (
    CheckResult,
    dark_outline,
    edge_margin,
    flat_blocks,
    has_opaque_block,
    loop_check,
    pure_pixels,
)
from .validation import load_and_validate

_PER_FRAME = (edge_margin, pure_pixels)
_FIRST_FRAME = (flat_blocks, dark_outline)  # plan 007, section 1: first frame of each animation
_PIVOT_TOLERANCE = 0.01
_LOWER_IS_WORSE = {"edge_margin"}
# Layers of the player that may not be seen in a frame (spec 010, D-9).
HIDEABLE_LAYERS = ("features", "hair", "tool")
_NOT_APPLICABLE = ("flat_blocks", "dark_outline")
_MIB = 1024 * 1024


@dataclass(frozen=True)
class Expectations:
    """What the manifest promises: every frame name and which animations loop."""

    names: frozenset[str]
    loops: Mapping[str, bool]


def expectations(manifest_path: Path | str, config: Config, source_fps: float) -> Expectations:
    """The expectations of a manifest. Raises ValueError with every error if
    the manifest is not valid."""
    manifest, report = load_and_validate(Path(manifest_path), config)
    if manifest is None:
        raise ValueError("; ".join(f"{e.code}: {e.message}" for e in report.errors))
    directions = config.directions_for_type(manifest.model_type)
    if manifest.only_directions:
        directions = tuple(name for name in directions if name in manifest.only_directions)
    names = set()
    for animation in manifest.animations:
        count = timing.frame_count(animation.start, animation.end, source_fps, config.fps)
        for direction in directions:
            for index in range(count):
                names.add(naming.frame_name(manifest.model, animation.name, direction, index))
    loops = {a.name: a.loop for a in manifest.animations}
    return Expectations(frozenset(names), loops)


def check_export(
    model: ExportedModel,
    config: Config,
    expected: Expectations,
    *,
    layer_kind: str | None = None,
) -> list[CheckResult]:
    """Every check over every frame; each result is the worst one found.

    For a layer of the player (``layer_kind``, spec 010, D-9):
    - empty frames are not measured; they are allowed only in the features,
      the hair and the tools, and the check ``empty_frames`` says how many;
    - the pure black or white pixels allowed are those of ``layer_pure_pixels_max``
      (the denoiser of a border render leaves the odd one in a dark crease);
    - flat blocks and outline are "not applicable" (OK) in a frame without
      any opaque block to measure, such as the eyes or a thin tool.
    """
    if layer_kind is not None:  # the cloth of the layers has its own limit for the dark edge
        quality = replace(
            config.quality,
            outline_max_fraction=config.quality.layer_outline_max_fraction,
            pure_pixels_max=config.quality.layer_pure_pixels_max,
        )
        config = replace(config, quality=quality)
    present = set(model.frame_names())
    missing = sorted(expected.names - present)
    extra = sorted(present - expected.names)
    details = []
    if missing:
        details.append(f"Faltan {len(missing)} fotogramas; el primero es {missing[0]}.")
    if extra:
        details.append(f"Sobran {len(extra)} fotogramas; el primero es {extra[0]}.")
    results = [
        CheckResult("frames_expected", not details, len(missing) + len(extra), 0, tuple(details))
    ]

    per_check: dict[str, list[tuple[str, CheckResult]]] = {}
    not_applicable: dict[str, int] = {}
    empty: list[str] = []
    total = 0
    jumps: list[tuple[str, CheckResult]] = []
    for animation in model.animations:
        for direction in model.directions:
            frames = []
            for index in range(model.frame_count(animation, direction)):
                image = model.frame(animation, direction, index)
                frames.append(image)
                total += 1
                label = naming.frame_name(model.name, animation, direction, index)
                if layer_kind is not None and model.is_empty(animation, direction, index):
                    empty.append(label)
                    continue
                for check in _PER_FRAME + (_FIRST_FRAME if index == 0 else ()):
                    if (
                        layer_kind is not None
                        and check.__name__ in _NOT_APPLICABLE
                        and not has_opaque_block(image, config.quality)
                    ):
                        not_applicable[check.__name__] = not_applicable.get(check.__name__, 0) + 1
                        continue
                    result = _measure(check, image, config)
                    per_check.setdefault(result.name, []).append((label, result))
                per_check.setdefault("pivot_center", []).append(
                    (label, _pivot_center(model, animation, direction, index))
                )
            if expected.loops.get(animation, False) and frames:
                jumps.append((f"{animation}/{direction}", loop_check(frames, config.quality)))
    for name in ("edge_margin", "pure_pixels", "flat_blocks", "dark_outline", "pivot_center"):
        result = _worst(name, per_check.get(name, []))
        if name in not_applicable:
            result = _with_not_applicable(result, not_applicable[name], config)
        results.append(result)
    results.append(_worst("loop_jump", jumps))
    if layer_kind is not None:
        results.append(_empty_frames(layer_kind, empty, total))
    return results


def _with_not_applicable(result: CheckResult, frames: int, config: Config) -> CheckResult:
    size = config.quality.flat_block_px
    note = (
        f"no aplica en {frames} fotograma(s): la capa no tiene ningún bloque opaco de "
        f"{size} × {size} px que medir"
    )
    return CheckResult(result.name, result.ok, result.value, result.limit, result.details + (note,))


def _empty_frames(layer_kind: str, empty: Sequence[str], total: int) -> CheckResult:
    """Empty frames are allowed only in the layers that may not be seen, and
    even those must be seen in some frame: a layer with all its frames empty
    is what a wrong holdout leaves."""
    if layer_kind in HIDEABLE_LAYERS:
        if total and len(empty) == total:
            return CheckResult(
                "empty_frames",
                False,
                len(empty),
                total - 1,
                (f"La capa {layer_kind} tiene vacíos sus {total} fotogramas: no se ve en ninguno.",),
            )
        return CheckResult("empty_frames", True, len(empty), len(empty))
    details = (
        (f"La capa {layer_kind} no puede tener fotogramas vacíos y tiene {len(empty)}; "
         f"el primero es {empty[0]}.",)
        if empty
        else ()
    )
    return CheckResult("empty_frames", not empty, len(empty), 0, details)


def _measure(check, image, config) -> CheckResult:
    """A check; a frame too small to measure is a failure, not a crash, so the
    other results and the review files are still produced."""
    try:
        return check(image, config.quality)
    except ExportError as error:
        return CheckResult(check.__name__, False, 0, 0, (str(error),))


def _pivot_center(model: ExportedModel, animation: str, direction: str, index: int) -> CheckResult:
    """The pivot is the centre of the canvas (RF-19)."""
    height, width = model.canvas
    x, y = model.pivot(animation, direction, index)
    distance = max(abs(x - width / 2), abs(y - height / 2))
    ok = distance <= _PIVOT_TOLERANCE
    details = () if ok else (f"El pivote está a {distance:.3g} px del centro del lienzo.",)
    return CheckResult("pivot_center", ok, distance, _PIVOT_TOLERANCE, details)


def _worst(name: str, found: Sequence[tuple[str, CheckResult]]) -> CheckResult:
    if not found:
        return CheckResult(name, True, 0, 0)
    failing = [(label, r) for label, r in found if not r.ok]
    pick = min if name in _LOWER_IS_WORSE else max
    label, shown = pick(failing or found, key=lambda item: item[1].value)
    details = tuple(f"{label}: {text}" for label, r in failing for text in r.details[:1])
    return CheckResult(name, not failing, shown.value, shown.limit, details[:5])


def summary(model: ExportedModel, results: Sequence[CheckResult]) -> str:
    """A Markdown summary: thresholds against measured values and atlas sizes."""
    lines = [f"## Comprobaciones de {model.name}", "", "| Comprobación | Estado | Valor | Límite |", "|---|---|---|---|"]
    for r in results:
        lines.append(f"| {r.name} | {'OK' if r.ok else 'FAIL'} | {r.value:.4g} | {r.limit:.4g} |")
    failures = [r for r in results if not r.ok]
    if failures:
        lines += ["", "### Fallos", ""]
        for r in failures:
            lines += [f"- **{r.name}**: {text}" for text in r.details]
    lines += ["", "### Atlas", "", "| Atlas | Pasada | Tamaño | Peso |", "|---|---|---|---|"]
    total = 0
    for atlas in model.atlases:
        total += atlas["bytes"]
        lines.append(
            f"| {atlas['name']} | {atlas['pass']} | {atlas['width']} × {atlas['height']} px "
            f"| {atlas['bytes'] / _MIB:.2f} MiB |"
        )
    lines += ["", f"Total de atlas: {total / _MIB:.2f} MiB.", ""]
    return "\n".join(lines)
