"""The whole export, from a manifest to the committed output (spec 006,
RF-1, RF-4, RF-12 to RF-17, RF-29, RF-33).

The pipeline only talks to Blender through the ``Renderer`` interface, so it
runs unchanged against a fake renderer in the tests.
"""
from __future__ import annotations

import math
import shutil
import tempfile
from dataclasses import dataclass, field
from pathlib import Path
from typing import Protocol

import numpy as np

from . import atlas_json, naming, timing
from .atlas import AtlasFrame, compose_atlas
from .atlas_json import AnimationInfo, AtlasInfo, FrameRecord, ModelInfo, PassEntry
from .config import Config
from .directions import resolve_directions
from .errors import ExitCode, ExportError, ValidationReport
from .manifest import AnimationSpec, Manifest
from .output import OutputSession
from .packer import AtlasSize, PackItem, pack
from .png_io import encode_png, read_png
from .progress import Progress
from .trim import trim_body, trim_shadow

# Layers of the player that may not be seen in a frame, such as the features
# from the back (spec 010, plan 3.1): their empty frames are written as such.
_HIDEABLE_LAYERS = ("features", "hair", "tool")
_DEPTH_DECIMALS = 3
from .validation import check_blend_exists, check_frame_counts, load_and_validate


@dataclass(frozen=True)
class FramePlan:
    """One frame to render."""

    animation: AnimationSpec
    direction: str
    index: int
    source_frame: int
    name: str


@dataclass(frozen=True)
class SceneInfo:
    """What the renderer learns when it prepares the scene: the frame rate of
    the artist's file, the pivot (projection of the model origin, in canvas
    pixels) and the problems it found."""

    source_fps: float
    pivot: tuple[float, float]
    errors: tuple[ExportError, ...] = ()
    warnings: tuple[str, ...] = ()


@dataclass(frozen=True)
class RenderedPaths:
    """PNG files of one rendered frame; ``shadow`` is None without shadow.
    ``depth`` is the distance of the model to the camera in tiles, which a
    manifest with ``depth`` needs (spec 010)."""

    body: Path
    shadow: Path | None
    depth: float | None = None


class Renderer(Protocol):
    def prepare(self, manifest: Manifest) -> SceneInfo: ...

    def render(self, plan: FramePlan, manifest: Manifest, raw_dir: Path) -> RenderedPaths: ...


class ValidationFailed(ExportError):
    """The manifest or the scene is wrong; ``report`` has every problem."""

    def __init__(self, report: ValidationReport) -> None:
        super().__init__(
            "validation.failed",
            f"La validación ha encontrado {len(report.errors)} error(es); no se ha escrito nada.",
            exit_code=ExitCode.VALIDATION,
        )
        self.report = report


@dataclass(frozen=True)
class ExportSummary:
    model: str
    out_dir: Path
    directions: tuple[str, ...]
    animations: int
    frames: int
    atlases: dict[str, tuple[AtlasInfo, ...]]
    total_bytes: int
    files: tuple[str, ...]
    warnings: tuple[str, ...] = field(default_factory=tuple)


@dataclass
class _Frame:
    """What is kept in memory of a rendered frame."""

    plan: FramePlan
    pieces: dict[str, tuple[tuple[int, int], tuple[int, int], Path] | None]  # pass → (size, offset, file)
    depth: float | None = None


@dataclass(frozen=True)
class _Placed:
    """Where a frame went: the number of its atlas among all the atlases of
    the pass, and its inner rectangle."""

    atlas: int
    x: int
    y: int
    width: int
    height: int


@dataclass
class _PassPack:
    """The atlases of a pass and where each frame went."""

    atlases: list[tuple[str, AtlasSize]]
    placements: dict[str, _Placed]


def run(
    manifest_path: Path | str,
    config: Config,
    renderer: Renderer,
    out_dir: Path | str,
    *,
    progress: Progress | None = None,
    keep_raw: Path | str | None = None,
    work_dir: Path | str | None = None,
) -> ExportSummary:
    """Export a model. On any error or interruption the previous output of the
    folder is left as it was."""
    progress = progress or Progress()
    manifest, report = load_and_validate(manifest_path, config)
    if manifest is not None:
        missing = check_blend_exists(manifest)
        if missing is not None:
            report.add_error(missing)
    if manifest is None or not report.ok:
        raise ValidationFailed(report)
    directions = resolve_directions(config, manifest.model_type, manifest.directions)
    if manifest.only_directions:  # keep the order of the type, not the one of the manifest
        directions = tuple(name for name in directions if name in manifest.only_directions)

    with OutputSession(out_dir) as session:
        scene = renderer.prepare(manifest)
        report.merge(_scene_report(manifest, scene, config))
        if not report.ok:
            raise ValidationFailed(report)
        warnings = list(scene.warnings)
        for text in scene.warnings:
            progress.warning(text)

        own_work = work_dir is None
        work = Path(tempfile.mkdtemp(prefix="querencia_export_")) if own_work else Path(work_dir)
        try:
            progress.info(
                f"Exportando {manifest.model} ({manifest.model_type}, {len(directions)} direcciones) "
                f"en {session.out}"
            )
            frames = _render_all(
                manifest, config, renderer, scene, directions, work, progress, warnings, keep_raw
            )
            atlases, packs = _pack_all(manifest, config, frames)
            files = _write_atlases(session, manifest, config, frames, packs, atlases)
            records = _records(manifest, frames, packs)
            document = atlas_json.build_model_json(
                ModelInfo(
                    model=manifest.model,
                    model_type=manifest.model_type,
                    canvas=manifest.canvas,
                    directions=directions,
                    has_shadow=manifest.shadow,
                    pivot_canvas=scene.pivot,
                    empty_body=_hideable(manifest),
                ),
                atlases,
                [AnimationInfo(a.name, a.loop) for a in manifest.animations],
                records,
                config,
            )
            json_name = naming.model_json_filename(manifest.model)
            text = atlas_json.dumps(document).encode("utf-8")
            files[json_name] = len(text)
            session.write_bytes(json_name, text)
            session.commit()
        finally:
            if own_work:
                shutil.rmtree(work, ignore_errors=True)

    return ExportSummary(
        model=manifest.model,
        out_dir=session.out,
        directions=directions,
        animations=len(manifest.animations),
        frames=len(frames),
        atlases={name: tuple(items) for name, items in atlases.items()},
        total_bytes=sum(files.values()),
        files=tuple(sorted(files)),
        warnings=tuple(warnings),
    )


# ---- steps ----------------------------------------------------------------------------


def _scene_report(manifest: Manifest, scene: SceneInfo, config: Config) -> ValidationReport:
    report = ValidationReport()
    for error in scene.errors:
        report.add_error(error)
    for warning in scene.warnings:
        report.add_warning(warning)
    if not scene.errors:
        report.merge(check_frame_counts(manifest, scene.source_fps, config))
    return report


def _plan(
    manifest: Manifest, config: Config, scene: SceneInfo, directions: tuple[str, ...]
) -> list[FramePlan]:
    plans: list[FramePlan] = []
    for animation in manifest.animations:
        sources = timing.source_frames(
            animation.start, animation.end, scene.source_fps, loop=animation.loop, fps=config.fps
        )
        for direction in directions:
            for index, source in enumerate(sources):
                plans.append(
                    FramePlan(
                        animation=animation,
                        direction=direction,
                        index=index,
                        source_frame=source,
                        name=naming.frame_name(manifest.model, animation.name, direction, index),
                    )
                )
    return plans


def _render_all(
    manifest: Manifest,
    config: Config,
    renderer: Renderer,
    scene: SceneInfo,
    directions: tuple[str, ...],
    work: Path,
    progress: Progress,
    warnings: list[str],
    keep_raw: Path | str | None,
) -> list[_Frame]:
    raw_dir = work / "raw"
    trim_dir = work / "trim"
    raw_dir.mkdir(parents=True, exist_ok=True)
    trim_dir.mkdir(parents=True, exist_ok=True)
    keep = Path(keep_raw) if keep_raw is not None else None
    if keep is not None:
        keep.mkdir(parents=True, exist_ok=True)

    plans = _plan(manifest, config, scene, directions)
    totals: dict[tuple[str, str], int] = {}
    for plan in plans:
        key = (plan.animation.name, plan.direction)
        totals[key] = totals.get(key, 0) + 1
    progress.start(len(plans))
    frames: list[_Frame] = []
    for plan in plans:
        frames.append(
            _render_one(plan, manifest, config, renderer, raw_dir, trim_dir, keep, warnings, progress)
        )
        progress.frame_done()
        key = (plan.animation.name, plan.direction)
        if plan.index + 1 == totals[key]:
            progress.direction_done(plan.animation.name, plan.direction, plan.index + 1, totals[key])
    return frames


def _render_one(
    plan: FramePlan,
    manifest: Manifest,
    config: Config,
    renderer: Renderer,
    raw_dir: Path,
    trim_dir: Path,
    keep: Path | None,
    warnings: list[str],
    progress: Progress,
) -> _Frame:
    paths = renderer.render(plan, manifest, raw_dir)
    pieces: dict[str, tuple[tuple[int, int], tuple[int, int], Path] | None] = {}

    # The untrimmed renders are kept first: the frame that fails is the one
    # the artist wants to look at.
    if keep is not None:
        for pass_name, path in ((naming.BODY, paths.body), (naming.SHADOW, paths.shadow)):
            if path is not None:
                shutil.copyfile(path, keep / naming.raw_filename(plan.name, pass_name))

    body_image = _check_size(read_png(paths.body), manifest.canvas, plan.name, naming.BODY)
    try:
        body = trim_body(body_image, plan.name, config.body_alpha_floor)
        pieces[naming.BODY] = _keep_trimmed(trim_dir, plan.name, naming.BODY, body)
    except ExportError as error:
        if error.code != "trim.empty_body" or not _hideable(manifest):
            raise
        pieces[naming.BODY] = None
    if manifest.shadow:
        if paths.shadow is None:
            raise ExportError(
                "render.missing_shadow",
                "El renderizador no ha entregado la sombra del fotograma.",
                exit_code=ExitCode.RENDER,
                frame=plan.name,
            )
        shadow_image = _check_size(read_png(paths.shadow), manifest.canvas, plan.name, naming.SHADOW)
        shadow, warning = trim_shadow(shadow_image, plan.name, config.shadow_alpha_floor)
        if warning is not None:
            warnings.append(warning)
            progress.warning(warning)
        pieces[naming.SHADOW] = (
            None if shadow.empty else _keep_trimmed(trim_dir, plan.name, naming.SHADOW, shadow)
        )

    for path in (paths.body, paths.shadow):
        if path is not None:
            path.unlink()
    return _Frame(plan, pieces, _depth(manifest, paths, plan.name))


def _hideable(manifest: Manifest) -> bool:
    return manifest.layer is not None and manifest.layer.kind in _HIDEABLE_LAYERS


def _depth(manifest: Manifest, paths: RenderedPaths, frame: str) -> float | None:
    if not manifest.depth:
        return None
    value = paths.depth
    if value is None:
        raise ExportError(
            "render.missing_depth",
            "El renderizador no ha entregado la profundidad del fotograma.",
            exit_code=ExitCode.RENDER,
            frame=frame,
        )
    if isinstance(value, bool) or not isinstance(value, (int, float)) or not math.isfinite(value):
        raise ExportError(
            "render.invalid_depth",
            "La profundidad del fotograma no es un número.",
            exit_code=ExitCode.RENDER,
            frame=frame,
            depth=value,
        )
    return round(float(value), _DEPTH_DECIMALS)


def _check_size(image: np.ndarray, canvas: int, frame: str, pass_name: str) -> np.ndarray:
    """The render must be exactly the canvas of the manifest."""
    height, width = image.shape[:2]
    if (width, height) != (canvas, canvas):
        raise ExportError(
            "render.wrong_size",
            f"El render mide {width}x{height} px y el lienzo del manifiesto es {canvas}x{canvas}.",
            exit_code=ExitCode.RENDER,
            frame=frame,
            **{"pass": pass_name},
        )
    return image


def _keep_trimmed(trim_dir: Path, frame: str, pass_name: str, result) -> tuple[tuple[int, int], tuple[int, int], Path]:
    path = trim_dir / f"{frame}_{pass_name}.npy"
    np.save(path, result.pixels)
    return result.size, result.offset, path


def _groups(manifest: Manifest, frames: list[_Frame]) -> list[tuple[tuple[str, str] | None, list[_Frame]]]:
    """The frames packed together: all of them, or each clip apart."""
    if manifest.atlas_group != "clip":
        return [(None, frames)]
    groups: dict[tuple[str, str], list[_Frame]] = {}
    for frame in frames:
        groups.setdefault((frame.plan.animation.name, frame.plan.direction), []).append(frame)
    return list(groups.items())


def _pack_all(
    manifest: Manifest, config: Config, frames: list[_Frame]
) -> tuple[dict[str, list[AtlasInfo]], dict[str, _PassPack]]:
    passes = [naming.BODY] + ([naming.SHADOW] if manifest.shadow else [])
    atlases: dict[str, list[AtlasInfo]] = {}
    packs: dict[str, _PassPack] = {}
    for pass_name in passes:
        pass_pack = _PassPack([], {})
        for clip, group in _groups(manifest, frames):
            items = [
                PackItem(f.plan.name, f.pieces[pass_name][0][0], f.pieces[pass_name][0][1])
                for f in group
                if f.pieces[pass_name] is not None
            ]
            result = pack(items, config.atlas_max_size, config.atlas_margin) if items else None
            count = len(result.atlases) if result else 0
            problem = naming.check_atlas_count(count, config, pass_name)
            if problem is not None:
                problem.exit_code = ExitCode.RENDER
                if clip is not None:
                    problem.context.update(animation=clip[0], direction=clip[1])
                raise problem
            if result is None:
                continue
            base = len(pass_pack.atlases)
            for number, size in enumerate(result.atlases):
                name = (
                    naming.atlas_name(manifest.model, pass_name, number)
                    if clip is None
                    else naming.clip_atlas_name(manifest.model, clip[0], clip[1], pass_name, number)
                )
                pass_pack.atlases.append((name, size))
            for key, placement in result.placements.items():
                pass_pack.placements[key] = _Placed(
                    base + placement.atlas, placement.x, placement.y, placement.width, placement.height
                )
        packs[pass_name] = pass_pack
        atlases[pass_name] = [
            AtlasInfo(name, size.width, size.height) for name, size in pass_pack.atlases
        ]
    return atlases, packs


def _write_atlases(
    session: OutputSession,
    manifest: Manifest,
    config: Config,
    frames: list[_Frame],
    packs: dict[str, _PassPack],
    atlases: dict[str, list[AtlasInfo]],
) -> dict[str, int]:
    """Compose and write every atlas, one at a time; returns the size in
    bytes of each file written."""
    sizes: dict[str, int] = {}
    for pass_name, pass_pack in packs.items():
        by_atlas: dict[int, list[AtlasFrame]] = {}
        for frame in frames:
            piece = frame.pieces[pass_name]
            if piece is None:
                continue
            placed = pass_pack.placements[frame.plan.name]
            by_atlas.setdefault(placed.atlas, []).append(
                AtlasFrame(np.load(piece[2]), placed.x, placed.y)
            )
        for number, (name, size) in enumerate(pass_pack.atlases):
            image = compose_atlas(size, by_atlas.get(number, []), config.atlas_margin)
            data = encode_png(image)
            filename = f"{name}.png"
            session.write_bytes(filename, data)
            sizes[filename] = len(data)
    return sizes


def _records(manifest: Manifest, frames: list[_Frame], packs: dict[str, _PassPack]) -> list[FrameRecord]:
    records: list[FrameRecord] = []
    for frame in frames:
        entries = {}
        for pass_name in (naming.BODY, naming.SHADOW):
            if pass_name == naming.SHADOW and not manifest.shadow:
                entries[pass_name] = None
                continue
            piece = frame.pieces[pass_name]
            if piece is None:
                entries[pass_name] = PassEntry(True, None, None, None)
                continue
            placed = packs[pass_name].placements[frame.plan.name]
            entries[pass_name] = PassEntry(
                False,
                placed.atlas,
                (placed.x, placed.y, placed.width, placed.height),
                piece[1],
            )
        records.append(
            FrameRecord(
                animation=frame.plan.animation.name,
                direction=frame.plan.direction,
                index=frame.plan.index,
                body=entries[naming.BODY],
                shadow=entries[naming.SHADOW],
                depth=frame.depth,
            )
        )
    return records
