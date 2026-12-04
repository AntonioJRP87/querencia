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

    render = renderer.scene.render

    def shadow(label, settings):
        """``settings`` maps ("cycles"|"render", name) to the value to use."""
        targets = {"cycles": cycles, "render": render}
        saved = {key: getattr(targets[key[0]], key[1]) for key in settings}
        for (target, name), value in settings.items():
            setattr(targets[target], name, value)
        path = folder / f"{label}.png"
        started = time.monotonic()
        renderer._render_shadow(path)
        seconds = time.monotonic() - started
        for (target, name), value in saved.items():
            setattr(targets[target], name, value)
        alpha = clean_shadow(read_png(path), config.shadow_alpha_floor)[..., 3].astype(float)
        return seconds, alpha

    base_seconds, base = shadow("baseline", {})
    print(f"PROBE baseline: {base_seconds:.2f} s, painted pixels {(base > 0).sum()}")
    border = {
        ("render", "use_border"): True,
        ("render", "use_crop_to_border"): False,
        ("render", "border_min_x"): 0.15,
        ("render", "border_max_x"): 0.85,
        ("render", "border_min_y"): 0.05,
        ("render", "border_max_y"): 0.75,
    }
    variants = {
        "samples-64": {("cycles", "samples"): 64},
        "samples-32": {("cycles", "samples"): 32},
        "border": border,
        "border+samples-64": {**border, ("cycles", "samples"): 64},
        "baseline-again": {},
    }
    for label, settings in variants.items():
        seconds, alpha = shadow(label, settings)
        diff = np.abs(alpha - base)
        print(
            f"PROBE {label}: {seconds:.2f} s, max alpha diff {diff.max():.0f}/255, "
            f"mean {diff.mean():.4f}, painted pixels {(alpha > 0).sum()}"
        )
    print("PROBE cpu count:", __import__("os").cpu_count())

main()
