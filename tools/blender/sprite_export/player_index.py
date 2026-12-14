"""The index of the art of the player (spec 010, RF-3).

The game does not trust that every layer of the catalog has its art: it reads
``player_art_index.json`` and checks it against ``player_catalog.json``. This
module writes that index from the JSON of the exported layers and checks it
with the same rules, so the artist learns what is missing before the game does.

Format (the one ``PlayerCatalogSource`` reads)::

    {"fps": 12, "models": {model: {animation: {direction: frames}}}}

A partial index (the pilot has a few layers) is written all the same, with the
list of what is missing; ``--strict`` turns that list into an error.
"""
from __future__ import annotations

import argparse
import json
import math
import sys
from dataclasses import dataclass, field
from pathlib import Path
from typing import Callable, Sequence

from .errors import ExitCode, ExportError

FACINGS = ("s", "sw", "w", "nw", "n", "ne", "e", "se")
INDEX_NAME = "player_art_index.json"

# How many of each option the GDD fixes (sections 6 and 14).
_COUNTS = {"silhouettes": 2, "hairstyles": 8, "outfits": 12, "tools": 8}
_ONCE_RANGE = (0.6, 1.2)
_FRAME_TOLERANCE = 0.06

# The animations of the player, in the order of the catalog.
ANIMATIONS = (
    "idle", "walk", "run", "walk-tired", "sleep", "dig", "sow", "water", "harvest",
    "gather", "milk", "shear", "brush", "pet", "cook", "eat", "talk", "celebrate",
)  # fmt: skip


def round_half_up(value: float) -> int:
    """Rounds as Dart's ``round`` does for positive numbers: half goes up."""
    return math.floor(value + 0.5)


@dataclass(frozen=True)
class AnimationSpec:
    name: str
    seconds: float
    loop: bool
    tools: tuple[str, ...]
    frames: int


@dataclass(frozen=True)
class Catalog:
    fps: int
    silhouettes: tuple[str, ...]
    hairstyles: tuple[str, ...]
    outfits: tuple[str, ...]
    tools: tuple[str, ...]
    animations: tuple[AnimationSpec, ...]


@dataclass(frozen=True)
class RequiredLayer:
    """A layer the catalog needs: its kind, its model and its animations."""

    kind: str
    model: str
    animations: tuple[AnimationSpec, ...]


@dataclass
class IndexResult:
    index: dict
    problems: list[str] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)

    @property
    def complete(self) -> bool:
        return not self.problems


# ---- the catalog ---------------------------------------------------------


def parse_catalog(data: object) -> tuple[Catalog | None, list[str]]:
    """The catalog and the problems it has (all of them, with their field)."""
    if not isinstance(data, dict):
        return None, ["catálogo: debe ser un objeto JSON"]
    issues: list[str] = []

    def issue(path: str, reason: str) -> None:
        issues.append(f"catálogo: {path}: {reason}")

    fps = data.get("fps")
    if not _is_number(fps) or isinstance(fps, float) or fps <= 0:
        issue("fps", "debe ser un entero mayor que 0")
        fps = None
    ids = {key: _ids(data, key, count, issue) for key, count in _COUNTS.items()}
    tools = ids["tools"]
    animations = _animations(data, fps, tools, issue)
    if issues:
        return None, issues
    return (
        Catalog(
            fps=fps,
            silhouettes=ids["silhouettes"],
            hairstyles=ids["hairstyles"],
            outfits=ids["outfits"],
            tools=tools,
            animations=animations,
        ),
        [],
    )


def load_catalog(path: Path | str) -> Catalog:
    """Reads and checks the catalog file; every problem goes in the error."""
    path = Path(path)
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as error:
        raise ExportError(
            "player_index.catalog_unreadable",
            f"No se puede leer el catálogo del jugador: {error}",
            exit_code=ExitCode.USAGE,
            file=str(path),
        ) from error
    catalog, issues = parse_catalog(data)
    if catalog is None:
        raise ExportError(
            "player_index.catalog_invalid",
            "El catálogo del jugador no es válido: " + "; ".join(issues),
            file=str(path),
        )
    return catalog


def _is_number(value: object) -> bool:
    return isinstance(value, (int, float)) and not isinstance(value, bool)


def _ids(data: dict, key: str, count: int, issue: Callable[[str, str], None]) -> tuple[str, ...]:
    items = data.get(key)
    if not isinstance(items, list):
        issue(key, "debe ser una lista")
        return ()
    found: list[str] = []
    for i, item in enumerate(items):
        if not isinstance(item, str) or not item.strip():
            issue(f"{key}[{i}]", "debe ser un texto que no esté vacío")
        elif item in found:
            issue(f"{key}[{i}]", f"repite el id {item}")
        else:
            found.append(item)
    if len(items) != count:
        issue(key, f"debe tener {count} elementos y tiene {len(items)}")
    return tuple(found)


def _animations(
    data: dict, fps: int | None, tools: tuple[str, ...], issue: Callable[[str, str], None]
) -> tuple[AnimationSpec, ...]:
    items = data.get("animations")
    if not isinstance(items, list):
        issue("animations", "debe ser una lista")
        return ()
    found: dict[str, AnimationSpec] = {}
    named: set[object] = set()
    for i, item in enumerate(items):
        where = f"animations[{i}]"
        if not isinstance(item, dict):
            issue(where, "debe ser un objeto")
            continue
        named.add(item.get("id"))
        spec = _animation(item, where, fps, tools, issue)
        if spec is None:
            continue
        if spec.name in found:
            issue(f"{where}.id", f"repite el id {spec.name}")
        else:
            found[spec.name] = spec
    for name in ANIMATIONS:
        if name not in named:
            issue("animations", f"falta {name}")
    return tuple(found[name] for name in ANIMATIONS if name in found)


def _animation(
    item: dict, where: str, fps: int | None, tools: tuple[str, ...], issue: Callable[[str, str], None]
) -> AnimationSpec | None:
    ok = True
    name = item.get("id")
    if name not in ANIMATIONS:
        issue(f"{where}.id", "no es una animación del jugador")
        ok = False
    seconds = item.get("seconds")
    if not _is_number(seconds) or seconds <= 0:
        issue(f"{where}.seconds", "debe ser un número mayor que 0")
        seconds = None
        ok = False
    loop = item.get("loop")
    if not isinstance(loop, bool):
        issue(f"{where}.loop", "debe ser verdadero o falso")
        ok = False
    if seconds is not None and loop is False and not _ONCE_RANGE[0] <= seconds <= _ONCE_RANGE[1]:
        issue(f"{where}.seconds", f"debe estar entre {_ONCE_RANGE[0]} y {_ONCE_RANGE[1]} s si se juega una vez")
        ok = False
    if seconds is not None and fps is not None:
        frames = seconds * fps
        if abs(frames - round(frames)) > _FRAME_TOLERANCE:
            issue(f"{where}.seconds", f"debe ser un número entero de fotogramas a {fps} fps")
            ok = False
    used = item.get("tools")
    names: list[str] = []
    if not isinstance(used, list):
        issue(f"{where}.tools", "debe ser una lista")
        ok = False
    else:
        for j, tool in enumerate(used):
            if not isinstance(tool, str) or tool not in tools:
                issue(f"{where}.tools[{j}]", "no es una herramienta del catálogo")
                ok = False
            else:
                names.append(tool)
    if not ok or fps is None:
        return None
    return AnimationSpec(name, seconds, loop, tuple(names), round_half_up(seconds * fps))


def required_layers(catalog: Catalog) -> list[RequiredLayer]:
    """Every layer the catalog needs, in the order of the index."""
    every = catalog.animations
    layers: list[RequiredLayer] = []
    for s in catalog.silhouettes:
        layers.append(RequiredLayer("body", f"player-body-{s}", every))
        layers.append(RequiredLayer("features", f"player-features-{s}", every))
        for outfit in catalog.outfits:
            layers.append(RequiredLayer("outfit", f"player-outfit-{outfit}-{s}", every))
        for hairstyle in catalog.hairstyles:
            layers.append(RequiredLayer("hair", f"player-hair-{hairstyle}-{s}", every))
    for tool in catalog.tools:
        used = tuple(a for a in every if tool in a.tools)
        layers.append(RequiredLayer("tool", f"player-tool-{tool}", used))
    return layers


def layer_id(model: str) -> str:
    """The short id of a layer: its model without the ``player-`` prefix."""
    return model.removeprefix("player-")


def collection_name(model: str) -> str:
    """The collection of a layer in the ``.blend`` of its silhouette: the kind
    with a capital and the variant, without the silhouette (``Body``,
    ``Features``, ``Outfit_workwear``, ``Hair_short``, ``Tool_hoe``)."""
    parts = layer_id(model).split("-")
    kind = parts[0]
    variant = parts[1:] if kind == "tool" else parts[1:-1]
    return "_".join([kind.capitalize(), *variant])


def find_layer(catalog: Catalog, wanted: str) -> RequiredLayer | None:
    """The layer of the catalog with that short id or model name, if any."""
    for layer in required_layers(catalog):
        if wanted in (layer.model, layer_id(layer.model)):
            return layer
    return None


# ---- the exported layers -------------------------------------------------


def collect_documents(folder: Path | str) -> dict[str, dict]:
    """The JSON of every exported model under ``folder``, by model name."""
    folder = Path(folder)
    if not folder.is_dir():
        raise ExportError(
            "player_index.folder_missing",
            f"No existe la carpeta de capas exportadas: {folder}",
            exit_code=ExitCode.USAGE,
            folder=str(folder),
        )
    found: dict[str, dict] = {}
    for path in sorted(folder.rglob("*.json")):
        try:
            document = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            continue
        if not (isinstance(document, dict) and isinstance(document.get("model"), str)):
            continue
        if not isinstance(document.get("animations"), list):
            continue
        model = document["model"]
        if model in found:
            raise ExportError(
                "player_index.duplicate_model",
                f"El modelo {model} está exportado más de una vez bajo {folder}.",
                model=model,
            )
        found[model] = document
    return found


# ---- the index -----------------------------------------------------------


def build_index(documents: dict[str, dict], catalog: Catalog) -> IndexResult:
    """The index of the layers found, with what the catalog still lacks."""
    result = IndexResult(index={"fps": catalog.fps, "models": {}})
    needed = required_layers(catalog)
    for layer in needed:
        document = documents.get(layer.model)
        if document is None:
            result.problems.append(f"falta la capa {layer.model}")
            continue
        result.index["models"][layer.model] = _clips(document, layer, result)
    known = {layer.model for layer in needed}
    for model in documents:
        if model not in known:
            result.warnings.append(f"{model}: no es una capa del catálogo y no entra en el índice")
    return result


def _clips(document: dict, layer: RequiredLayer, result: IndexResult) -> dict:
    by_name = {a.get("name"): a for a in document["animations"] if isinstance(a, dict)}
    clips: dict[str, dict[str, int]] = {}
    for spec in layer.animations:
        animation = by_name.get(spec.name)
        if animation is None:
            result.problems.append(f"{layer.model}: falta la animación {spec.name}")
            continue
        directions = animation.get("directions", {})
        counts: dict[str, int] = {}
        for facing in FACINGS:
            frames = directions.get(facing)
            count = len(frames) if isinstance(frames, list) else 0
            if count == 0:
                result.problems.append(f"{layer.model}: falta {spec.name} en la dirección {facing}")
                continue
            counts[facing] = count
            if count != spec.frames:
                result.problems.append(
                    f"{layer.model}: {spec.name} en {facing} tiene {count} fotogramas "
                    f"y el catálogo dice {spec.frames}"
                )
        for direction in directions:
            if direction not in FACINGS:
                result.warnings.append(f"{layer.model}: la dirección {direction} de {spec.name} no existe")
        clips[spec.name] = counts
    used = {spec.name for spec in layer.animations}
    for name in by_name:
        if name not in used:
            result.warnings.append(f"{layer.model}: la animación {name} no la usa esta capa en el catálogo")
    return clips


def dumps(index: dict) -> str:
    """The index as the file holds it: stable, with a final new line."""
    return json.dumps(index, indent=2, ensure_ascii=False) + "\n"


def summary(result: IndexResult) -> str:
    """What the artist reads: complete or partial, and what is missing."""
    layers = len(result.index["models"])
    lines = [
        f"Índice del arte del jugador {'completo' if result.complete else 'parcial'}: {layers} capas."
    ]
    lines += [f"  {problem}" for problem in result.problems]
    lines += [f"  aviso: {warning}" for warning in result.warnings]
    return "\n".join(lines)


# ---- the command ---------------------------------------------------------


def main(argv: Sequence[str] | None = None, *, emit: Callable[[str], None] = print) -> int:
    """``python -m sprite_export.player_index``: writes the index of the art."""
    parser = argparse.ArgumentParser(prog="player_index", description=__doc__.splitlines()[0])
    parser.add_argument("--exports", required=True, help="carpeta con las capas exportadas")
    parser.add_argument("--catalog", required=True, help="assets/data/player_catalog.json")
    parser.add_argument("--out", required=True, help=f"dónde escribir {INDEX_NAME}")
    parser.add_argument("--strict", action="store_true", help="un índice parcial es un error")
    try:
        args = parser.parse_args(argv)
    except SystemExit:
        return int(ExitCode.USAGE)
    try:
        catalog = load_catalog(args.catalog)
        result = build_index(collect_documents(args.exports), catalog)
    except ExportError as error:
        emit(f"{error.code}: {error.format()}")
        return int(error.exit_code)
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(dumps(result.index), encoding="utf-8")
    emit(summary(result))
    return int(ExitCode.VALIDATION) if args.strict and not result.complete else int(ExitCode.OK)


if __name__ == "__main__":  # pragma: no cover
    sys.exit(main())
