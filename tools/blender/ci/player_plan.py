"""The plan of the matrix of the player in the CI (spec 010, RF-11, RNF-3).

    python ci/player_plan.py --catalog assets/data/player_catalog.json \
        --config tools/blender/export_config.json \
        (--changed-files <list of paths> | --all) [--layers a,b] [--animations x,y] --out plan.json

The player is exported by layer (52) and each layer in chunks of animations
that fit a job of the CI. A change in the piece of one outfit, hairstyle or
tool exports only its layers; a change in anything common (rig, animations,
gait, materials, layout, the catalog, the tool itself) exports all of them.

The plan is a JSON: ``matrices`` has one GitHub matrix (``{"include": [...]}``)
per kind of layer so that none goes over the limit of jobs; ``layers`` the ids
chosen; ``jobs`` and ``estimated_minutes`` the cost; ``empty`` that there is
nothing to export. ``--layers`` (patterns such as ``outfit-*-s1``) and
``--animations`` filter the plan, for the pilot.
"""
import argparse
import fnmatch
import json
import sys
from dataclasses import dataclass, field
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL))

from sprite_export import player_index  # noqa: E402
from sprite_export.errors import ExitCode, ExportError  # noqa: E402

DIRECTIONS = 8
KINDS = ("body", "features", "outfit", "hair", "tool")

_PLAYER = "tools/blender/models/player/"
_PIECES = {"outfits": "outfit", "hair": "hair", "tools": "tool"}
_COMMON_FILES = (
    "tools/blender/export_sprites.py",
    "tools/blender/export_config.json",
    "tools/blender/escena_plantilla.blend",
    "tools/blender/requirements-ci.txt",
    "tools/blender/ci/player_manifest.py",
    "assets/data/player_catalog.json",
    "assets/data/controls_rules.json",
    ".github/workflows/sprites-export-player.yml",
    ".github/workflows/sprites-export-player-layer.yml",
)
_COMMON_FOLDERS = (_PLAYER, "tools/blender/models/common/", "tools/blender/sprite_export/")
# Modules of the tool that do not change a render: the checks, the sheets and
# the review.
_NOT_RENDER = (
    "compose", "exported", "gifs", "layers", "model_measure", "player_index", "player_sheets",
    "quality", "ramp", "reference", "render_box", "review", "sheet", "vertical", "verify", "webp_io",
)


@dataclass(frozen=True)
class PlanConfig:
    """How long a render takes and how big a job and a matrix may be."""

    seconds_per_render: float
    job_minutes: float
    setup_minutes: float
    max_jobs_per_matrix: int

    @property
    def budget(self) -> float:
        """Minutes of rendering a job can hold."""
        return self.job_minutes - self.setup_minutes


@dataclass
class Changes:
    layers: list[str] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)


def load_plan_config(path: Path | str) -> PlanConfig:
    """The ``player_plan`` block of the export configuration."""
    try:
        block = json.loads(Path(path).read_text(encoding="utf-8")).get("player_plan")
    except (OSError, ValueError, AttributeError) as error:
        raise _config(f"no se puede leer {path}: {error}") from error
    if not isinstance(block, dict):
        raise _config("falta el bloque player_plan")

    def number(key: str, *, whole: bool = False) -> float:
        value = block.get(key)
        if isinstance(value, bool) or not isinstance(value, (int, float)) or value <= 0:
            raise _config(f"player_plan.{key} debe ser un número mayor que 0")
        if whole and value != int(value):
            raise _config(f"player_plan.{key} debe ser un entero")
        return value

    found = PlanConfig(
        number("seconds_per_render"),
        number("job_minutes"),
        number("setup_minutes"),
        int(number("max_jobs_per_matrix", whole=True)),
    )
    if found.setup_minutes >= found.job_minutes:
        raise _config("player_plan.setup_minutes debe ser menor que job_minutes")
    return found


def layers_for_changes(paths, catalog: player_index.Catalog) -> Changes:
    """The layers (short ids) that the changed files make necessary."""
    every = [player_index.layer_id(layer.model) for layer in player_index.required_layers(catalog)]
    found = Changes()
    chosen: set[str] = set()
    for raw in paths:
        path = raw.strip().replace("\\", "/").removeprefix("./")
        if not path:
            continue
        piece = _piece(path)
        if piece == "all":
            chosen.update(every)
        elif piece is not None:
            _piece_layers(piece, path, catalog, every, chosen, found.warnings)
    chosen |= _bases_of(chosen, catalog)
    found.layers = [layer for layer in every if layer in chosen]
    return found


def _bases_of(chosen: set[str], catalog: player_index.Catalog) -> set[str]:
    """The body and the features of the silhouettes of the pieces in ``chosen``
    (a tool, the first silhouette): without them a piece is not measured against
    anything (RF-9, RF-15)."""
    silhouettes = set()
    for layer in chosen:
        kind = layer.split("-", 1)[0]
        if kind in ("outfit", "hair"):
            silhouettes.add(layer.rsplit("-", 1)[1])
        elif kind == "tool":
            silhouettes.add(catalog.silhouettes[0])
    return {f"{kind}-{s}" for s in silhouettes for kind in ("body", "features")}


def animation_minutes(spec: player_index.AnimationSpec, directions: int, config: PlanConfig) -> float:
    """Minutes to render an animation: frames x directions x seconds per render."""
    return spec.frames * directions * config.seconds_per_render / 60


def split_layer(
    layer: player_index.RequiredLayer,
    config: PlanConfig,
    warnings: list[str] | None = None,
    directions: int = DIRECTIONS,
):
    """The animations of a layer in chunks that fit the budget of a job, in the
    order of the catalog. An animation that alone does not fit is its own chunk."""
    chunks: list[list[player_index.AnimationSpec]] = []
    used = 0.0
    for spec in layer.animations:
        cost = animation_minutes(spec, directions, config)
        if cost > config.budget and warnings is not None:
            warnings.append(
                f"{layer.model}: {spec.name} no cabe en un trabajo ({cost:.0f} min de {config.budget:.0f}) "
                "y va sola"
            )
        if chunks and used + cost <= config.budget:
            chunks[-1].append(spec)
            used += cost
        else:
            chunks.append([spec])
            used = cost
    return chunks


def filter_layers(layers, patterns, animations):
    """The layers that match any pattern (``None`` is all), keeping only the
    animations asked for; a layer left with none is dropped."""
    if animations is not None:
        known = {a.name for layer in layers for a in layer.animations}
        for name in animations:
            if name not in known:
                raise ExportError(
                    "player_plan.unknown_animation",
                    f"{name} no es una animación del jugador.",
                    animation=name,
                )
    kept = []
    for layer in layers:
        if patterns is not None and not any(
            fnmatch.fnmatchcase(player_index.layer_id(layer.model), pattern) for pattern in patterns
        ):
            continue
        chosen = layer.animations
        if animations is not None:
            chosen = tuple(a for a in layer.animations if a.name in animations)
        if chosen:
            kept.append(player_index.RequiredLayer(layer.kind, layer.model, chosen))
    return kept


def build_plan(layers, catalog: player_index.Catalog, config: PlanConfig) -> dict:
    """The plan of the CI for ``layers`` (``RequiredLayer``)."""
    warnings: list[str] = []
    matrices: dict[str, dict] = {}
    minutes = 0.0
    jobs = 0
    for kind in KINDS:
        include = []
        for layer in (l for l in layers if l.kind == kind):
            chunks = split_layer(layer, config, warnings)
            short = player_index.layer_id(layer.model)
            for number, chunk in enumerate(chunks, start=1):
                cost = sum(animation_minutes(a, DIRECTIONS, config) for a in chunk)
                include.append(
                    {
                        "layer": short,
                        "model": layer.model,
                        "kind": kind,
                        "chunk": number,
                        "chunks": len(chunks),
                        "animations": ",".join(a.name for a in chunk),
                        "name": f"{short}-{number}",
                        "minutes": cost,
                    }
                )
                minutes += cost + config.setup_minutes
        if len(include) > config.max_jobs_per_matrix:
            raise ExportError(
                "player_plan.too_many_jobs",
                f"Las capas de tipo {kind} necesitan {len(include)} trabajos y una matriz admite "
                f"{config.max_jobs_per_matrix}; filtra capas o divide la matriz.",
                kind=kind,
            )
        if include:
            matrices[kind] = {"include": include}
            jobs += len(include)
    return {
        "layers": [player_index.layer_id(layer.model) for layer in layers],
        "matrices": matrices,
        "jobs": jobs,
        "estimated_minutes": minutes,
        "empty": jobs == 0,
        "warnings": warnings,
    }


# ---- helpers --------------------------------------------------------------


def _piece(path: str):
    """``"all"``, ``(kind, id)`` for the piece of one variant, or None."""
    if path.startswith(_PLAYER):
        parts = path.removeprefix(_PLAYER).split("/")
        if len(parts) == 2 and parts[0] in _PIECES and parts[1].endswith(".py") and parts[1] != "__init__.py":
            return _PIECES[parts[0]], parts[1].removesuffix(".py")
        return "all"
    if path in _COMMON_FILES or path.startswith("tools/blender/blender_"):
        return "all"
    for folder in _COMMON_FOLDERS[1:]:
        if path.startswith(folder):
            if folder.endswith("sprite_export/") and Path(path).stem in _NOT_RENDER:
                return None
            return "all"
    return None


def _piece_layers(piece, path, catalog, every, chosen, warnings) -> None:
    kind, variant = piece
    known = {"outfit": catalog.outfits, "hair": catalog.hairstyles, "tool": catalog.tools}[kind]
    if variant not in known:
        what = {"outfit": "un conjunto", "hair": "un peinado", "tool": "una herramienta"}[kind]
        # A file that is not the piece of a variant of the catalog (a helper
        # the pieces share) can change any layer: it counts as common.
        message = f"{path}: no es {what} del catálogo; se exportan todas las capas"
        if message not in warnings:
            warnings.append(message)
        chosen.update(every)
        return
    chosen.update(layer for layer in every if layer.startswith(f"{kind}-{variant}-") or layer == f"{kind}-{variant}")


def _config(reason: str) -> ExportError:
    return ExportError("player_plan.config_invalid", f"La configuración del plan no es válida: {reason}.")


def main(argv=None, *, emit=print) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--catalog", required=True)
    parser.add_argument("--config", required=True)
    parser.add_argument("--changed-files", help="file with a changed path per line")
    parser.add_argument("--all", action="store_true", help="every layer")
    parser.add_argument("--layers", help="patterns of layer ids, separated by commas")
    parser.add_argument("--animations", help="animations, separated by commas")
    parser.add_argument("--out", help="where to write the plan (default: standard output)")
    try:
        args = parser.parse_args(argv)
    except SystemExit:
        return int(ExitCode.USAGE)
    if not args.all and not args.changed_files:
        emit("Indica --changed-files o --all.")
        return int(ExitCode.USAGE)
    try:
        catalog = player_index.load_catalog(args.catalog)
        config = load_plan_config(args.config)
        warnings: list[str] = []
        required = player_index.required_layers(catalog)
        if args.all:
            chosen = required
        else:
            paths = _read_lines(args.changed_files)
            changes = layers_for_changes(paths, catalog)
            warnings += changes.warnings
            chosen = [layer for layer in required if player_index.layer_id(layer.model) in changes.layers]
        chosen = filter_layers(chosen, _split(args.layers), _split(args.animations))
        plan = build_plan(chosen, catalog, config)
        plan["warnings"] = warnings + plan["warnings"]
    except ExportError as error:
        emit(f"{error.code}: {error.format()}")
        return int(error.exit_code)
    text = json.dumps(plan, indent=2, ensure_ascii=False) + "\n"
    if args.out:
        Path(args.out).parent.mkdir(parents=True, exist_ok=True)
        Path(args.out).write_text(text, encoding="utf-8")
    else:
        emit(text)
    for warning in plan["warnings"]:
        emit(f"aviso: {warning}")
    if plan["empty"]:
        emit("Plan del jugador: nada que exportar.")
    else:
        emit(
            f"Plan del jugador: {len(plan['layers'])} capas, {plan['jobs']} trabajos, "
            f"≈ {plan['estimated_minutes'] / 60:.1f} h de ejecutor: " + ", ".join(plan["layers"][:6])
            + ("…" if len(plan["layers"]) > 6 else "")
        )
    return int(ExitCode.OK)


def _split(value):
    return None if value is None else [item.strip() for item in value.split(",") if item.strip()]


def _read_lines(path):
    try:
        return Path(path).read_text(encoding="utf-8").splitlines()
    except OSError as error:
        raise ExportError(
            "player_plan.changed_unreadable",
            f"No se puede leer la lista de archivos cambiados: {error}",
            exit_code=ExitCode.USAGE,
        ) from error


if __name__ == "__main__":  # pragma: no cover
    sys.exit(main())
