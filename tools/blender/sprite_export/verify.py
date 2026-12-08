"""Rebuilds every frame from the atlases and the JSON and compares it with the
untrimmed render (spec 006, completion criteria).

The body must match pixel by pixel: the alpha everywhere and the colour where
the alpha is not 0 (trimming does not keep the colour of transparent pixels).
The shadow must match the cleaned render: black, with the alpha of the render
where it is not noise.

Usage: python3 -m sprite_export.verify <output folder> <folder of raw renders>
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np

from . import naming
from .config import Config, load_config
from .errors import ExitCode, ExportError
from .output import read_registry
from .png_io import read_png
from .trim import clean_body, clean_shadow


def verify_export(out_dir: Path | str, raw_dir: Path | str, config: Config) -> list[str]:
    """The differences found, one line per frame and pass (empty = all good)."""
    out, raw = Path(out_dir), Path(raw_dir)
    document = _read_document(out)
    canvas = (document["canvas"]["height"], document["canvas"]["width"])
    atlas_cache: dict[str, np.ndarray] = {}
    problems: list[str] = []
    for animation in document["animations"]:
        for frames in animation["directions"].values():
            for frame in frames:
                for pass_name in (naming.BODY, naming.SHADOW):
                    if pass_name not in frame:
                        continue
                    problems.extend(
                        _check_pass(out, raw, frame["name"], pass_name, frame[pass_name], canvas,
                                    atlas_cache, config)
                    )
    return problems


def _read_document(out: Path) -> dict:
    """The JSON of the model: the only .json the registry of the export lists
    (the folder may hold the artist's own JSON files)."""
    candidates = [
        name for name in read_registry(out) if "/" not in name and name.endswith(".json")
    ]
    if len(candidates) != 1:
        raise ExportError(
            "verify.no_json",
            f"Se esperaba un único JSON de modelo en el registro de {out} y hay {len(candidates)}.",
            exit_code=ExitCode.USAGE,
        )
    return json.loads((out / candidates[0]).read_text(encoding="utf-8"))


def _check_pass(out, raw, frame, pass_name, entry, canvas, atlas_cache, config) -> list[str]:
    raw_path = raw / naming.raw_filename(frame, pass_name)
    if not raw_path.is_file():
        return [f"{frame} ({pass_name}): falta el render sin recortar {raw_path.name}"]
    original = read_png(raw_path)
    if original.shape[:2] != canvas:
        return [f"{frame} ({pass_name}): el render mide {original.shape[1]}x{original.shape[0]}, el lienzo es {canvas[1]}x{canvas[0]}"]
    if pass_name == naming.SHADOW:
        expected = clean_shadow(original, config.shadow_alpha_floor)
    else:
        expected = clean_body(original, config.body_alpha_floor)

    rebuilt = np.zeros((canvas[0], canvas[1], 4), dtype=np.uint8)
    if not entry.get("empty", False):
        name = entry["atlas"]
        if name not in atlas_cache:
            atlas_cache[name] = read_png(out / f"{name}.png")
        r, o = entry["rect"], entry["offset"]
        rebuilt[o["y"] : o["y"] + r["h"], o["x"] : o["x"] + r["w"]] = atlas_cache[name][
            r["y"] : r["y"] + r["h"], r["x"] : r["x"] + r["w"]
        ]

    if not np.array_equal(rebuilt[..., 3], expected[..., 3]):
        return [f"{frame} ({pass_name}): el alfa no coincide con el render"]
    painted = expected[..., 3] > 0
    if not np.array_equal(rebuilt[painted], expected[painted]):
        return [f"{frame} ({pass_name}): el color no coincide con el render"]
    return []


def main(argv: list[str] | None = None) -> int:
    args = sys.argv[1:] if argv is None else argv
    if len(args) != 2:
        print("Uso: python3 -m sprite_export.verify <carpeta de salida> <carpeta de renders>")
        return int(ExitCode.USAGE)
    try:
        problems = verify_export(args[0], args[1], load_config())
    except ExportError as error:
        print(error.format())
        return int(error.exit_code)
    for line in problems:
        print(line)
    if problems:
        return int(ExitCode.RENDER)
    print("Todos los fotogramas coinciden con su render.")
    return int(ExitCode.OK)


if __name__ == "__main__":  # pragma: no cover
    sys.exit(main())
