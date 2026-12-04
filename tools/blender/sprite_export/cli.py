"""Command line of the sprite export (spec 006, RF-2, RF-32, RF-33, RNF-3).

``main`` receives a factory for the renderer so that this module never
imports Blender: the Blender entry point passes its own renderer and the tests
pass a fake one. Messages are in Spanish and every failure maps to an exit
code: 0 good, 1 validation, 2 render or packing, 3 locked folder, 4 wrong use.
"""
from __future__ import annotations

import argparse
import time
from pathlib import Path
from typing import Callable

from . import naming
from .config import Config, load_config
from .errors import ExitCode, ExportError
from .manifest import read_manifest_data
from .pipeline import ExportSummary, Renderer, ValidationFailed, run
from .progress import Progress

DEFAULT_ROOT = Path("build") / "sprites"
_MB = 1024 * 1024
_UNTOUCHED = "La salida anterior no se ha tocado."


class _UsageError(Exception):
    pass


class _Parser(argparse.ArgumentParser):
    def error(self, message: str):  # type: ignore[override]
        raise _UsageError(message)


def _parser() -> argparse.ArgumentParser:
    parser = _Parser(
        prog="export_sprites",
        add_help=False,
        description="Renderiza un modelo en todas sus direcciones y lo empaqueta en atlas.",
    )
    parser.add_argument("--manifest", metavar="RUTA", help="manifiesto JSON del modelo (obligatorio)")
    parser.add_argument(
        "--out",
        metavar="CARPETA",
        help="carpeta de salida del modelo (por defecto build/sprites/<modelo>/)",
    )
    parser.add_argument(
        "--keep-raw",
        metavar="CARPETA",
        help="guarda aquí los renders sin recortar",
    )
    parser.add_argument("-h", "--help", action="store_true", help="muestra esta ayuda")
    return parser


def main(
    argv: list[str],
    renderer_factory: Callable[[], Renderer],
    *,
    emit: Callable[[str], None] = print,
    clock: Callable[[], float] = time.monotonic,
    config_path: Path | str | None = None,
    default_root: Path | str = DEFAULT_ROOT,
) -> int:
    """Run the export and return the exit code."""
    parser = _parser()
    try:
        args = parser.parse_args(argv)
        if args.help:
            emit(parser.format_help())
            return int(ExitCode.OK)
        if args.manifest is None:
            raise _UsageError("falta --manifest, la ruta del manifiesto del modelo")
    except _UsageError as error:
        emit(f"Uso incorrecto: {error}.\n{parser.format_usage()}")
        return int(ExitCode.USAGE)

    try:
        config = load_config(config_path) if config_path is not None else load_config()
    except ExportError as error:
        emit(f"Error: {error.format()}")
        return int(error.exit_code)

    out_dir = Path(args.out) if args.out else Path(default_root) / _model_folder(args.manifest, config)
    progress = Progress(emit, clock)
    try:
        summary = run(
            args.manifest,
            config,
            renderer_factory(),
            out_dir,
            progress=progress,
            keep_raw=args.keep_raw,
        )
    except ValidationFailed as failed:
        for warning in failed.report.warnings:
            emit(f"Aviso: {warning}")
        for error in failed.report.errors:
            emit(f"Error: {error.format()}")
        emit(f"{failed.message} Corrígelo y vuelve a exportar.")
        return int(failed.exit_code)
    except ExportError as error:
        emit(f"Error: {error.format()}")
        if error.exit_code != ExitCode.LOCKED:
            emit(_UNTOUCHED)
        return int(error.exit_code)
    except KeyboardInterrupt:
        emit(f"Interrumpido. {_UNTOUCHED}")
        return int(ExitCode.RENDER)

    for line in _summary_lines(summary):
        emit(line)
    return int(ExitCode.OK)


def arguments_after_separator(argv: list[str]) -> list[str]:
    """The arguments meant for the tool when it runs inside Blender: those
    after the first ``--`` (Blender keeps everything before it for itself)."""
    if "--" not in argv:
        return []
    return argv[argv.index("--") + 1 :]


def _model_folder(manifest_path: str, config: Config) -> str:
    """The identifier of the model, for the default folder. When the manifest
    cannot give one the export fails in validation before anything is written,
    so any name does."""
    try:
        model = read_manifest_data(manifest_path).get("model")
    except ExportError:
        return "_sin-modelo"
    if isinstance(model, str) and naming.check_identifier(model, config, "model") is None:
        return model
    return "_sin-modelo"


def _summary_lines(summary: ExportSummary) -> list[str]:
    lines = [
        f"Exportación terminada: {summary.model} en {summary.out_dir}",
        f"Animaciones: {summary.animations}",
        f"Direcciones: {len(summary.directions)} ({', '.join(summary.directions)})",
        f"Fotogramas: {summary.frames}",
    ]
    atlas_bytes = 0
    for pass_name, atlases in summary.atlases.items():
        detail = ", ".join(f"{a.name} {a.width}x{a.height}" for a in atlases) or "ninguno"
        lines.append(f"Atlas de {pass_name}: {len(atlases)}")
        lines.append(f"  {pass_name}: {detail}")
        for atlas in atlases:
            atlas_bytes += (summary.out_dir / f"{atlas.name}.png").stat().st_size
    lines.append(f"Peso de los atlas: {atlas_bytes / _MB:.2f} MB")
    if summary.warnings:
        lines.append(f"Avisos: {len(summary.warnings)}")
        lines.extend(f"  - {warning}" for warning in summary.warnings)
    return lines
