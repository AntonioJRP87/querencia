"""Resampling of an animation to the output frame rate (spec 006, RF-6, RF-7).

The range start..end is inclusive and lasts ``(end - start + 1) / source_fps``
seconds, so a range of 24 frames at 24 fps lasts one second and gives 12
frames at 12 fps.
"""
from __future__ import annotations

import math

from .errors import ExportError

DEFAULT_FPS = 12


def half_up(value: float) -> int:
    """Round to the nearest integer, ties upwards (Python's round() goes to
    even). A tiny epsilon absorbs float noise such as 12.499999999999998."""
    return math.floor(value + 0.5 + 1e-9)


def frame_count(start: int, end: int, source_fps: float, fps: int = DEFAULT_FPS) -> int:
    """Number of output frames of an animation (at least 1)."""
    _check_range(start, end, source_fps)
    duration = (end - start + 1) / source_fps
    return max(1, half_up(duration * fps))


def source_frames(
    start: int,
    end: int,
    source_fps: float,
    *,
    loop: bool,
    fps: int = DEFAULT_FPS,
) -> list[int]:
    """The source frame of the action that each output frame takes.

    A loop samples ``start + i * source_fps / fps``: it never reaches the frame
    after ``end``, which would repeat the first frame of the next cycle. An
    animation that is not a loop spreads its instants from ``start`` to ``end``
    so that the last frame is always ``end``. Source rates below the output rate
    repeat frames.
    """
    count = frame_count(start, end, source_fps, fps)
    if not loop and count > 1:
        span = end - start
        steps = count - 1
        # half_up(i * span / steps) in exact integer arithmetic.
        return [start + (2 * i * span + steps) // (2 * steps) for i in range(count)]
    return [min(end, start + half_up(i * source_fps / fps)) for i in range(count)]


def _check_range(start: object, end: object, source_fps: object) -> None:
    if (
        not _is_int(start)
        or not _is_int(end)
        or end < start
        or isinstance(source_fps, bool)
        or not isinstance(source_fps, (int, float))
        or source_fps <= 0
    ):
        raise ExportError(
            "timing.invalid_range",
            "El rango de fotogramas debe tener números enteros con inicial ≤ final "
            "y unos fotogramas por segundo de origen mayores que 0.",
            start=start,
            end=end,
            fps=source_fps,
        )


def _is_int(value: object) -> bool:
    return isinstance(value, int) and not isinstance(value, bool)
