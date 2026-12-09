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
            f"{self.model}: {self.height_px} px de {self.player_px} px del jugador = "
            f"{self.share * 100:.0f} % (esperado {self.expected * 100:.0f} ± {self.tolerance * 100:.0f} %), "
            f"{verdict}."
        )


def silhouette_height_px(model: ExportedModel, animation: str, direction: str) -> int:
    """The rows between the highest and the lowest pixel drawn in the first
    frame of ``animation`` in ``direction``."""
    if direction not in model.directions:
        raise ValueError(f"El modelo {model.name} no tiene la dirección {direction!r}.")
    rows = np.flatnonzero(model.frame(animation, direction, 0)[:, :, 3].max(axis=1) > 0)
    if rows.size == 0:
        raise ValueError(f"El primer fotograma de {animation} ({direction}) está vacío.")
    return int(rows[-1] - rows[0] + 1)


def height_notice(model: ExportedModel, expected: float, tolerance: float) -> HeightNotice:
    """The notice for the first animation of the model, seen from the south."""
    height = silhouette_height_px(model, model.animations[0], SOUTH)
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
    lines = ["## Paquete de revisión de arte (perro y gallina)", ""]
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
        lines += ["### Tamaño frente al jugador (aviso)", ""] + [f"- {n.text()}" for n in notices] + [""]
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
