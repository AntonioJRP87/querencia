"""Progress lines of the export (spec 006, RF-12).

The clock is injected so the estimates can be tested without waiting.
"""
from __future__ import annotations

import time
from typing import Callable


def format_duration(seconds: float) -> str:
    """A short duration for people: «45 s», «3 min 5 s», «1 h 2 min»."""
    total = max(0, int(round(seconds)))
    if total < 60:
        return f"{total} s"
    if total < 3600:
        return f"{total // 60} min {total % 60} s"
    return f"{total // 3600} h {(total % 3600) // 60} min"


class Progress:
    """Writes one line per finished animation and direction and, after the
    first frame, the estimated total time."""

    def __init__(
        self,
        emit: Callable[[str], None] = print,
        clock: Callable[[], float] = time.monotonic,
    ) -> None:
        self._emit = emit
        self._clock = clock
        self._started_at: float | None = None
        self._total = 0
        self._done = 0

    def info(self, text: str) -> None:
        self._emit(text)

    def warning(self, text: str) -> None:
        self._emit(f"Aviso: {text}")

    def start(self, total_frames: int) -> None:
        """Start counting; call just before the first frame is rendered."""
        self._started_at = self._clock()
        self._total = total_frames
        self._done = 0

    def frame_done(self) -> None:
        self._done += 1
        if self._done == 1 and self._total > 0:
            self._emit(f"Tiempo total estimado: {format_duration(self._elapsed() * self._total)}")

    def direction_done(self, animation: str, direction: str, done: int, total: int) -> None:
        line = f"{animation} · {direction}: {done}/{total}"
        remaining = self._remaining()
        if remaining is not None:
            line += f" · quedan ~{format_duration(remaining)}"
        self._emit(line)

    def _elapsed(self) -> float:
        return 0.0 if self._started_at is None else self._clock() - self._started_at

    def _remaining(self) -> float | None:
        if self._done == 0 or self._total <= 0:
            return None
        return self._elapsed() / self._done * max(0, self._total - self._done)
