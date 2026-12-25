"""The neutral composition against the reference render (spec 010, RF-15).

The layers composed by depth must look like the player rendered in one piece.
It is measured only where some of the two images has alpha above 0, on
premultiplied pixels (so that the colour of nearly transparent pixels does not
weigh as much as an opaque one); the difference of a pixel is the largest of
its four channels, in levels of 0 to 255:

- the mean difference is at most ``reference_mean_max`` (2/255);
- at most ``reference_far_max_fraction`` (1.25 %) of the pixels differ by more
  than ``reference_far_level`` (24/255).
"""
from __future__ import annotations

import numpy as np

from .compose import _invalid, premultiplied
from .config import QualityConfig
from .png_io import require_rgba
from .quality import CheckResult

CHECK_NAME = "reference"


def compare(composed: np.ndarray, reference: np.ndarray, thresholds: QualityConfig) -> CheckResult:
    """The check of RF-15 for one frame. The value is the mean difference."""
    require_rgba(composed)
    require_rgba(reference)
    if composed.shape != reference.shape:
        raise _invalid("la composición y la referencia deben medir lo mismo")
    mask = (composed[..., 3] > 0) | (reference[..., 3] > 0)
    if not mask.any():
        return CheckResult(CHECK_NAME, True, 0.0, thresholds.reference_mean_max)
    difference = np.abs(premultiplied(composed) - premultiplied(reference)).max(axis=-1) * 255.0
    measured = difference[mask]
    mean = float(measured.mean())
    far = float((measured > thresholds.reference_far_level + 1e-9).mean())
    details = []
    if mean > thresholds.reference_mean_max + 1e-9:
        details.append(
            f"diferencia media {mean:.2f}/255, más de {thresholds.reference_mean_max}/255"
        )
    if far > thresholds.reference_far_max_fraction + 1e-12:
        details.append(
            f"{far * 100:.2f} % de los píxeles difieren más de {thresholds.reference_far_level}/255 "
            f"(máximo {thresholds.reference_far_max_fraction * 100:.2f} %)"
        )
    return CheckResult(CHECK_NAME, not details, mean, thresholds.reference_mean_max, tuple(details))
