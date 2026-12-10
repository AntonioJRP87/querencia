"""The review package of the vertical slice (spec 007b, T18; RF-25, RF-26): the
size of each animal against the player (a notice, never a failure: the shape
checks are in model_checks), the durations of the jobs of the CI and the
Markdown summary the owner reads before the art review."""
from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime
from typing import Mapping, Sequence

import numpy as np

from .exported import ExportedModel
from .sheet import PLAYER_HEIGHT_PX

_MIB = 1024 * 1024
SOUTH = "s"  # the direction in which the face of the animal is seen
PROFILE = "w"  # a pure side view: no depth of the body adds to the height


@dataclass(frozen=True)
class HeightNotice:
    """The height of the silhouette of an animal against the player."""

    model: str
    height_px: int
    player_px: int
    expected: float
    tolerance: float

    @property
    def share(self) -> float:
        return self.height_px / self.player_px

    @property
    def ok(self) -> bool:
        return abs(self.share - self.expected) <= self.tolerance + 1e-9

    def text(self) -> str:
        verdict = "dentro del margen" if self.ok else "FUERA del margen"
        return (
            f"{self.model}: el punto más alto de perfil está a {self.height_px} px del suelo, de "
            f"{self.player_px} px del jugador = "
            f"{self.share * 100:.0f} % (esperado {self.expected * 100:.0f} ± {self.tolerance * 100:.0f} %), "
            f"{verdict}."
        )


def silhouette_height_px(model: ExportedModel, animation: str, direction: str) -> int:
    """The pixels from the ground (the pivot) to the highest pixel drawn in the
    first frame of ``animation`` in ``direction``."""
    if direction not in model.directions:
        raise ValueError(f"El modelo {model.name} no tiene la dirección {direction!r}.")
    rows = np.flatnonzero(model.frame(animation, direction, 0)[:, :, 3].max(axis=1) > 0)
    if rows.size == 0:
        raise ValueError(f"El primer fotograma de {animation} ({direction}) está vacío.")
    return max(0, int(round(model.pivot(animation, direction, 0)[1])) - int(rows[0]))


def height_notice(model: ExportedModel, expected: float, tolerance: float) -> HeightNotice:
    """The notice for the first animation of the model, seen from the side."""
    height = silhouette_height_px(model, model.animations[0], PROFILE)
    return HeightNotice(model.name, height, PLAYER_HEIGHT_PX, expected, tolerance)


def duration_text(seconds: int) -> str:
    seconds = int(seconds)
    return f"{seconds} s" if seconds < 60 else f"{seconds // 60} min {seconds % 60} s"


def job_durations(document: Mapping) -> list[tuple[str, int]]:
    """(name, seconds) of every finished job of ``gh run view --json jobs``,
    ordered by name."""
    found = []
    for job in document.get("jobs", []):
        if not job.get("startedAt") or not job.get("completedAt"):
            continue
        start = datetime.fromisoformat(job["startedAt"].replace("Z", "+00:00"))
        end = datetime.fromisoformat(job["completedAt"].replace("Z", "+00:00"))
        if end > start:  # a job still running reports year 1 as its end
            found.append((job["name"], int((end - start).total_seconds())))
    return sorted(found)


def summary(
    models: Sequence[ExportedModel],
    notices: Sequence[HeightNotice],
    jobs: Sequence[tuple[str, int]],
    *,
    run_url: str | None,
    files: Sequence[str],
) -> str:
    """The Markdown of the review package: where the files are, the notices, the
    sizes of the atlases and the times of the jobs."""
    lines = ["## Paquete de revisión de arte (perro, gallina y jugador de prueba)", ""]
    if run_url:
        lines += [f"Artefactos de esta ejecución: {run_url}", ""]
    lines += [
        "Cada modelo tiene su artefacto `<modelo>-review` (láminas y GIF), `<modelo>-output` "
        "(atlas y JSON), `<modelo>-raw` (renders sin recortar) y `<modelo>-logs`. "
        "La lámina conjunta está en `vertical-joint-review`.",
        "",
        "Mira a ojo la columna «s» de las láminas: se debe ver la cara de cada animal.",
        "",
    ]
    if files:
        lines += ["### Láminas y GIF de la lámina conjunta", ""] + [f"- {name}" for name in sorted(files)] + [""]
    if notices:
        lines += ["### Tamaño frente al jugador (aviso)", ""] + [f"- {n.text()}" for n in notices]
        lines += [
            "",
            "La altura que fija la spec del perro es a la cruz (0,6 tiles = 30 %), no el punto más alto: "
            "la cabeza y las orejas la superan. La de la gallina incluye la cresta (0,5 tiles = 25 %) y la del jugador el pelo (2 tiles = 100 %).",
            "",
        ]
    lines += ["### Atlas", "", "| Modelo | Atlas | Pasada | Tamaño | Peso |", "|---|---|---|---|---|"]
    for model in models:
        total = 0
        for atlas in model.atlases:
            total += atlas["bytes"]
            lines.append(
                f"| {model.name} | {atlas['name']} | {atlas['pass']} | "
                f"{atlas['width']} × {atlas['height']} px | {atlas['bytes'] / _MIB:.2f} MiB |"
            )
        lines.append(f"| **{model.name}** | total | | | {total / _MIB:.2f} MiB |")
    if jobs:
        lines += ["", "### Tiempos de los trabajos", ""] + [f"- {name}: {duration_text(s)}" for name, s in jobs]
    lines.append("")
    return "\n".join(lines)
