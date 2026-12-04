"""Diagnostic of the sprites-export job: how long the shadow pass takes and
what each speed-up would change in the image.

    blender -b escena_plantilla.blend --python-exit-code 1 --python ci/render_probe.py

It renders the shadow of one frame of the test model several times with
different Cycles settings and prints the time and the difference in alpha with
the baseline (the settings of export_config.json).
"""
import sys
import tempfile
import time
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL))

import numpy as np  # noqa: E402

from sprite_export.blender_render import BlenderRenderer  # noqa: E402
from sprite_export.config import load_config  # noqa: E402
from sprite_export.pipeline import FramePlan  # noqa: E402
from sprite_export.png_io import read_png  # noqa: E402
from sprite_export.trim import clean_shadow  # noqa: E402
from sprite_export.validation import load_and_validate  # noqa: E402


def main():
    config = load_config()
    manifest, report = load_and_validate(TOOL / "models" / "test-quadruped.json", config)
    assert report.ok
    renderer = BlenderRenderer(config)
    info = renderer.prepare(manifest)
    assert not info.errors, info.errors
    cycles = renderer.scene.cycles
    print("PROBE settings:", {
        "samples_shadow": config.render_samples_shadow,
        "adaptive": cycles.use_adaptive_sampling,
        "adaptive_threshold": cycles.adaptive_threshold,
        "max_bounces": cycles.max_bounces,
        "diffuse_bounces": cycles.diffuse_bounces,
        "threads_mode": renderer.scene.render.threads_mode,
        "persistent": renderer.scene.render.use_persistent_data,
    })
    animation = manifest.animations[0]
    renderer.model.set_direction("s", manifest.front)
    renderer.model.apply_frame(animation, animation.start)
    folder = Path(tempfile.mkdtemp(prefix="querencia_probe_"))

    def shadow(label, **settings):
        saved = {name: getattr(cycles, name) for name in settings}
        for name, value in settings.items():
            setattr(cycles, name, value)
        path = folder / f"{label}.png"
        started = time.monotonic()
        renderer._render_shadow(path)
        seconds = time.monotonic() - started
        for name, value in saved.items():
            setattr(cycles, name, value)
        alpha = clean_shadow(read_png(path), config.shadow_alpha_floor)[..., 3].astype(float)
        return seconds, alpha

    base_seconds, base = shadow("baseline")
    print(f"PROBE baseline: {base_seconds:.2f} s, painted pixels {(base > 0).sum()}")
    variants = {
        "adaptive-on": {"use_adaptive_sampling": True},
        "adaptive-off": {"use_adaptive_sampling": False},
        "bounces-0": {"max_bounces": 0},
        "bounces-2": {"max_bounces": 2},
        "bounces-4": {"max_bounces": 4},
    }
    for label, settings in variants.items():
        seconds, alpha = shadow(label, **settings)
        diff = np.abs(alpha - base)
        print(
            f"PROBE {label}: {seconds:.2f} s, max alpha diff {diff.max():.0f}/255, "
            f"mean {diff.mean():.4f}, painted pixels {(alpha > 0).sum()}"
        )


main()
