"""Reads an export back: the JSON of a model and its atlases (spec 007).

The review sheets and the CI checks of the vertical slice work on the frames
exactly as the game will see them, so they are rebuilt from the atlases and the
offsets of the JSON, not taken from the raw renders.
"""
from __future__ import annotations

import json
from pathlib import Path

import numpy as np

from . import naming
from .errors import ExitCode, ExportError
from .output import read_registry
from .png_io import read_png
from .webp_io import read_webp

_REQUIRED = ("model", "canvas", "directions", "passes", "animations")


class ExportedModel:
    """A model exported by the tool, read from its output folder.

    ``json_name`` reads a folder that holds several models (``assets/player``,
    the merged layers of the player): the JSON is named, not found in the
    registry."""

    def __init__(self, out_dir: Path | str, *, json_name: str | None = None) -> None:
        self.out = Path(out_dir)
        self._document = _read_document(self.out, json_name)
        self._atlases: dict[str, np.ndarray] = {}
        self._atlas_files = {
            atlas["name"]: atlas["file"]
            for content in self._document["passes"].values()
            for atlas in content["atlases"]
        }
        self._animations = {a["name"]: a for a in self._document["animations"]}

    @property
    def name(self) -> str:
        return self._document["model"]

    @property
    def canvas(self) -> tuple[int, int]:
        """(height, width) of the canvas, as numpy shapes are."""
        canvas = self._document["canvas"]
        return canvas["height"], canvas["width"]

    @property
    def directions(self) -> tuple[str, ...]:
        return tuple(self._document["directions"])

    @property
    def animations(self) -> tuple[str, ...]:
        return tuple(self._animations)

    @property
    def fps(self) -> int | None:
        """Frames per second of the animations."""
        return self._document.get("fps")

    def loops(self, animation: str) -> bool:
        """Whether the animation is a loop."""
        return bool(self._animations.get(animation, {}).get("loop", False))

    def animation_directions(self, animation: str) -> tuple[str, ...]:
        """The directions that the animation has, in the order of the JSON."""
        return tuple(self._animations.get(animation, {}).get("directions", {}))

    def is_empty(self, animation: str, direction: str, index: int) -> bool:
        """Whether the body of the frame is empty (spec 010: a layer that is
        not seen in that frame)."""
        return bool(self._entry(animation, direction, index)["body"].get("empty", False))

    @property
    def has_shadow(self) -> bool:
        return naming.SHADOW in self._document["passes"]

    @property
    def atlases(self) -> list[dict]:
        """The atlases of every pass: ``pass``, ``name``, ``file``, ``width``,
        ``height`` and ``bytes`` (the size of the file on disk)."""
        found = []
        for pass_name, content in self._document["passes"].items():
            for atlas in content["atlases"]:
                path = self.out / atlas["file"]
                size = path.stat().st_size if path.is_file() else 0
                found.append({"pass": pass_name, **atlas, "bytes": size})
        return found

    def frame_names(self) -> list[str]:
        """The name of every frame of the model."""
        return [
            frame["name"]
            for animation in self._animations.values()
            for frames in animation["directions"].values()
            for frame in frames
        ]

    def frame_count(self, animation: str, direction: str | None = None) -> int:
        """The frames of an animation in a direction (the first by default)."""
        return len(self._entries(animation, direction or self.directions[0]))

    def pivot(self, animation: str, direction: str, index: int) -> tuple[float, float]:
        """Where the origin of the model falls in the canvas (edge coordinates).
        An empty frame (spec 010) does not record it: it is the centre of the
        canvas, as in every frame (RF-19)."""
        body = self._entry(animation, direction, index)["body"]
        if body.get("empty", False):
            height, width = self.canvas
            return width / 2, height / 2
        pivot = body["pivot_canvas"]
        return pivot["x"], pivot["y"]

    def depth(self, animation: str, direction: str, index: int) -> float | None:
        """Distance of the frame to the camera, in tiles, or None if the model
        was exported without depth (spec 010)."""
        return self._entry(animation, direction, index).get("depth")

    def body_width(self, animation: str, direction: str, index: int) -> int:
        """Width of the trimmed body in pixels (0 in an empty frame, spec 010)."""
        body = self._entry(animation, direction, index)["body"]
        return 0 if body.get("empty", False) else body["rect"]["w"]

    def frame(
        self, animation: str, direction: str, index: int, pass_name: str = naming.BODY
    ) -> np.ndarray:
        """The frame of a pass put back in its canvas (RGBA, straight alpha)."""
        if pass_name == naming.SHADOW and not self.has_shadow:
            raise ExportError(
                "exported.no_shadow",
                f"El modelo {self.name} se exportó sin pasada de sombra.",
                exit_code=ExitCode.USAGE,
                model=self.name,
            )
        entry = self._entry(animation, direction, index)[pass_name]
        canvas = np.zeros((*self.canvas, 4), dtype=np.uint8)
        if entry.get("empty", False):
            return canvas
        atlas = self._atlas(entry["atlas"])
        rect, offset = entry["rect"], entry["offset"]
        canvas[offset["y"] : offset["y"] + rect["h"], offset["x"] : offset["x"] + rect["w"]] = atlas[
            rect["y"] : rect["y"] + rect["h"], rect["x"] : rect["x"] + rect["w"]
        ]
        return canvas

    # ---- helpers --------------------------------------------------------

    def _entries(self, animation: str, direction: str) -> list[dict]:
        found = self._animations.get(animation, {}).get("directions", {}).get(direction)
        if found is None:
            raise self._missing(animation, direction, None)
        return found

    def _entry(self, animation: str, direction: str, index: int) -> dict:
        entries = self._entries(animation, direction)
        if not 0 <= index < len(entries):
            raise self._missing(animation, direction, index)
        return entries[index]

    def _missing(self, animation: str, direction: str, index: int | None) -> ExportError:
        where = f"{animation}/{direction}" + ("" if index is None else f"/{index}")
        return ExportError(
            "exported.missing_frame",
            f"El modelo {self.name} no tiene el fotograma {where}.",
            exit_code=ExitCode.USAGE,
            model=self.name,
        )

    def _atlas(self, name: str) -> np.ndarray:
        if name not in self._atlases:
            path = self.out / self._atlas_files.get(name, f"{name}.png")
            if not path.is_file():
                raise ExportError(
                    "exported.missing_atlas",
                    f"Falta el atlas {path.name} en {self.out}.",
                    exit_code=ExitCode.USAGE,
                    file=str(path),
                )
            self._atlases[name] = read_webp(path) if path.suffix == ".webp" else read_png(path)
        return self._atlases[name]


def _read_document(out: Path, json_name: str | None = None) -> dict:
    """The JSON of the model: the one named or the only .json the registry of
    the export lists."""
    if json_name is not None:
        candidates = [json_name]
    else:
        candidates = [name for name in read_registry(out) if "/" not in name and name.endswith(".json")]
    if len(candidates) != 1:
        raise ExportError(
            "exported.no_json",
            f"Se esperaba un único JSON de modelo en el registro de {out} y hay {len(candidates)}.",
            exit_code=ExitCode.USAGE,
        )
    try:
        document = json.loads((out / candidates[0]).read_text(encoding="utf-8"))
        missing = [key for key in _REQUIRED if key not in document]
        if not missing:
            document["canvas"]["width"], document["canvas"]["height"]
            document["passes"][naming.BODY]
    except (OSError, ValueError, KeyError, TypeError) as error:
        raise _invalid(out, candidates[0], f"no se puede leer ({error})") from error
    if missing:
        raise _invalid(out, candidates[0], f"faltan los campos {', '.join(missing)}")
    return document


def _invalid(out: Path, name: str, reason: str) -> ExportError:
    return ExportError(
        "exported.invalid_json",
        f"El JSON {name} de {out} no es un JSON de modelo válido: {reason}.",
        exit_code=ExitCode.USAGE,
        file=str(out / name),
    )
