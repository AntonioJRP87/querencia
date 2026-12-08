"""Checks of a whole export for the vertical slice (spec 007a, RF-19, RF-20,
RF-23, RF-24): every frame goes through the image checks and every looping
animation through the loop check; the results are one line per check."""
from __future__ import annotations

from dataclasses import dataclass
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
    loop_check,
    pure_pixels,
)
from .validation import load_and_validate

_PER_FRAME = (edge_margin, pure_pixels)
_FIRST_FRAME = (flat_blocks, dark_outline)  # plan 007, section 1: first frame of each animation
_PIVOT_TOLERANCE = 0.01
_LOWER_IS_WORSE = {"edge_margin"}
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
    names = set()
    for animation in manifest.animations:
        count = timing.frame_count(animation.start, animation.end, source_fps, config.fps)
        for direction in directions:
            for index in range(count):
                names.add(naming.frame_name(manifest.model, animation.name, direction, index))
    loops = {a.name: a.loop for a in manifest.animations}
    return Expectations(frozenset(names), loops)


def check_export(model: ExportedModel, config: Config, expected: Expectations) -> list[CheckResult]:
    """Every check over every frame; each result is the worst one found."""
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
    jumps: list[tuple[str, CheckResult]] = []
    for animation in model.animations:
        for direction in model.directions:
            frames = []
            for index in range(model.frame_count(animation, direction)):
                image = model.frame(animation, direction, index)
                frames.append(image)
                label = naming.frame_name(model.name, animation, direction, index)
                for check in _PER_FRAME + (_FIRST_FRAME if index == 0 else ()):
                    result = _measure(check, image, config)
                    per_check.setdefault(result.name, []).append((label, result))
                per_check.setdefault("pivot_center", []).append(
                    (label, _pivot_center(model, animation, direction, index))
                )
            if expected.loops.get(animation, False) and frames:
                jumps.append((f"{animation}/{direction}", loop_check(frames, config.quality)))
    for name in ("edge_margin", "pure_pixels", "flat_blocks", "dark_outline", "pivot_center"):
        results.append(_worst(name, per_check.get(name, [])))
    results.append(_worst("loop_jump", jumps))
    return results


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
