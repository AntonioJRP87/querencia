"""Joins the chunks of every layer of the player in the CI (spec 010, RF-11).

    python ci/player_merge.py --plan plan.json --chunks <folder> --out <folder> [--format png]

``plan.json`` is the one of ``player_plan.py``. Each job of the plan left its
export in ``<chunks>/<name of the job>/``. The layers go to ``--out`` the way
the game reads them (``assets/player``): ``<model>.json`` and its atlases, all
in one folder. It fails if a chunk is missing, if an animation is in two
chunks, if the chunks of a layer do not describe the same model or if an
atlas file is not there.

The atlases go out as lossless WebP (spec 010d: 30 % smaller than PNG, the same
pixels) and the JSON names the new files; ``--format png`` keeps the PNG.
"""
import argparse
import json
import os
import shutil
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL))

from sprite_export import atlas_json, naming, webp_io  # noqa: E402
from sprite_export.errors import ExitCode, ExportError  # noqa: E402


FORMATS = ("webp", "png")


def _renamed(name: str, atlas_format: str) -> str:
    return str(Path(name).with_suffix(f".{atlas_format}"))


def jobs_of(plan: dict) -> list[dict]:
    """Every job of a plan, in the order of its matrices."""
    return [job for matrix in plan.get("matrices", {}).values() for job in matrix["include"]]


def _encode_all(tasks: list[tuple[Path, Path]], workers: int) -> None:
    """Encodes the atlases with ``workers`` processes (the lossless WebP of 5000 atlases takes hours
    in a row; the bytes do not depend on the order). The first failure, in plan order, is raised."""
    if workers <= 1 or len(tasks) <= 1:
        outcomes = map(webp_io.encode_file, tasks)
    else:
        with ProcessPoolExecutor(max_workers=min(workers, len(tasks))) as pool:
            outcomes = list(pool.map(webp_io.encode_file, tasks, chunksize=8))
    for outcome in outcomes:
        if outcome is not None:
            code, message, exit_code, context = outcome
            raise ExportError(code, message, exit_code=ExitCode(exit_code), **context)


def merge(
    plan: dict, chunks_dir: Path | str, out_dir: Path | str, atlas_format: str = "webp", workers: int | None = None
) -> list[str]:
    """Joins the chunks of every layer in ``out_dir``; returns the models. The
    atlases are written as ``atlas_format`` ("webp", lossless, or "png"); the WebP is encoded by
    ``workers`` processes (default: one per core)."""
    if atlas_format not in FORMATS:
        raise ExportError(
            "player_merge.unknown_format", f"El formato {atlas_format!r} no existe: usa uno de {', '.join(FORMATS)}."
        )
    chunks_dir, out_dir = Path(chunks_dir), Path(out_dir)
    by_model: dict[str, list[dict]] = {}
    for job in jobs_of(plan):
        by_model.setdefault(job["model"], []).append(job)
    merged = {model: _join(model, sorted(jobs, key=lambda j: j["chunk"]), chunks_dir) for model, jobs in by_model.items()}
    out_dir.mkdir(parents=True, exist_ok=True)
    encoding: list[tuple[Path, Path]] = []
    for model, (document, files) in merged.items():
        for source, name in files:
            if atlas_format == "png":
                shutil.copyfile(source, out_dir / name)
            else:
                encoding.append((source, out_dir / _renamed(name, atlas_format)))
        if atlas_format != "png":
            for content in document["passes"].values():
                for atlas in content["atlases"]:
                    atlas["file"] = _renamed(atlas["file"], atlas_format)
        (out_dir / naming.model_json_filename(model)).write_text(atlas_json.dumps(document), encoding="utf-8")
    _encode_all(encoding, workers if workers is not None else (os.cpu_count() or 1))
    return list(merged)


def _join(model: str, jobs: list[dict], chunks_dir: Path):
    expected = list(range(1, jobs[0]["chunks"] + 1))
    if [job["chunk"] for job in jobs] != expected:
        raise ExportError(
            "player_merge.missing_chunk",
            f"El plan de {model} no tiene todos los trozos (1 a {expected[-1]}).",
            model=model,
        )
    document: dict | None = None
    seen: set[str] = set()
    atlas_names: set[str] = set()
    files: list[tuple[Path, str]] = []
    for job in jobs:
        folder = chunks_dir / job["name"]
        chunk = _read(folder / naming.model_json_filename(model), model, job["name"])
        if chunk.get("model") != model:
            raise ExportError(
                "player_merge.wrong_model",
                f"El trozo {job['name']} es del modelo {chunk.get('model')!r} y se esperaba {model}.",
                model=model,
            )
        names = [a["name"] for a in chunk["animations"]]
        for name in names:
            if name in seen:
                raise ExportError(
                    "player_merge.repeated_animation",
                    f"La animación {name} de {model} está en más de un trozo.",
                    model=model,
                    animation=name,
                )
            seen.add(name)
        if names != job["animations"].split(","):
            raise ExportError(
                "player_merge.chunk_mismatch",
                f"El trozo {job['name']} tiene las animaciones {names} y el plan dice {job['animations']}.",
                model=model,
            )
        if document is None:
            document = json.loads(json.dumps(chunk))
            document["animations"] = []
            for content in document["passes"].values():
                content["atlases"] = []
        elif _header(chunk) != _header(document):
            raise ExportError(
                "player_merge.header_mismatch",
                f"El trozo {job['name']} no describe el mismo modelo que los anteriores de {model} "
                "(lienzo, fps, direcciones o pasadas).",
                model=model,
            )
        document["animations"].extend(chunk["animations"])
        for pass_name, content in chunk["passes"].items():
            for atlas in content["atlases"]:
                if atlas["name"] in atlas_names:
                    raise ExportError(
                        "player_merge.repeated_atlas",
                        f"El atlas {atlas['name']} de {model} está en más de un trozo.",
                        model=model,
                    )
                atlas_names.add(atlas["name"])
                source = folder / atlas["file"]
                if not source.is_file():
                    raise ExportError(
                        "player_merge.missing_atlas",
                        f"Falta el archivo {atlas['file']} del trozo {job['name']}.",
                        model=model,
                    )
                document["passes"][pass_name]["atlases"].append(atlas)
                files.append((source, atlas["file"]))
    return document, files


def _header(document: dict) -> dict:
    """What every chunk of a layer must share: all but the animations and the
    atlases."""
    header = {key: value for key, value in document.items() if key != "animations"}
    header["passes"] = {
        name: {key: value for key, value in content.items() if key != "atlases"}
        for name, content in document["passes"].items()
    }
    return header


def _read(path: Path, model: str, job: str) -> dict:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except OSError as error:
        raise ExportError(
            "player_merge.missing_chunk",
            f"Falta el trozo {job} de {model} ({path}).",
            model=model,
        ) from error
    except ValueError as error:
        raise ExportError(
            "player_merge.invalid_chunk", f"El JSON del trozo {job} de {model} no es válido: {error}", model=model
        ) from error


def main(argv=None, *, emit=print) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--plan", required=True)
    parser.add_argument("--chunks", required=True)
    parser.add_argument("--out", required=True)
    parser.add_argument("--format", choices=FORMATS, default="webp", help="format of the atlases (default: webp)")
    parser.add_argument("--workers", type=int, default=None, help="processes that encode the WebP (default: one per core)")
    try:
        args = parser.parse_args(argv)
    except SystemExit:
        return int(ExitCode.USAGE)
    try:
        plan = json.loads(Path(args.plan).read_text(encoding="utf-8"))
        models = merge(plan, args.chunks, args.out, args.format, args.workers)
    except (OSError, ValueError, KeyError, TypeError) as error:
        emit(f"player_merge.invalid_plan: no se puede leer el plan: {error!r}")
        return int(ExitCode.USAGE)
    except ExportError as error:
        emit(f"{error.code}: {error.format()}")
        return int(error.exit_code)
    emit(f"Capas unidas: {len(models)} en {args.out}")
    return int(ExitCode.OK)


if __name__ == "__main__":  # pragma: no cover
    sys.exit(main())
