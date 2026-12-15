"""Time of a render of the player by samples and by render box (spec 010b2, T8, RNF-3).

Run it with Blender, one layer at a time (the manifest is the one of the export):

    blender -b escena_plantilla.blend --python-exit-code 1 \
        --python ci/timing_player.py -- --manifest models/player-chunk.json [--frames 2]

It renders a few frames of the first animation of the manifest in the directions
``s`` and ``ne``, each one four times in the same process (so on the same
machine): 48 and 24 samples, with the whole canvas and with only the box of the
frame plus a margin (the box comes from a first render). It prints one line per
render, ``TIMING <model> <samples> <box> <seconds>``, and one per box,
``BOXDIFF <model> <samples> <mean> <max>``: how much the render of the box differs
from the whole canvas inside the box (0-255). The first render is a warm-up
(Blender builds the scene) and is not counted.
"""
import argparse
import dataclasses
import sys
import tempfile
import time
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL))

import bpy  # noqa: E402
import numpy as np  # noqa: E402

from sprite_export.blender_render import BlenderRenderer  # noqa: E402
from sprite_export.config import load_config  # noqa: E402
from sprite_export.pipeline import FramePlan  # noqa: E402
from sprite_export.validation import load_and_validate  # noqa: E402
from sprite_export import naming, timing  # noqa: E402

DIRECTIONS = ("s", "ne")
MARGIN_PX = 64
SAMPLE_COUNTS = (48, 24)


def arguments():
    parser = argparse.ArgumentParser()
    parser.add_argument("--manifest", required=True)
    parser.add_argument("--frames", type=int, default=2, help="frames per direction")
    return parser.parse_args(sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else [])


def read_rgba(path):
    image = bpy.data.images.load(str(path))
    try:
        width, height = image.size
        pixels = np.empty(width * height * 4, dtype=np.float32)
        image.pixels.foreach_get(pixels)
        return pixels.reshape(height, width, 4)  # row 0 is the bottom, like the render border
    finally:
        bpy.data.images.remove(image)


def alpha_box(pixels, floor=0.05):
    ys, xs = np.nonzero(pixels[..., 3] > floor)
    if len(xs) == 0:
        return None
    return xs.min(), ys.min(), xs.max() + 1, ys.max() + 1


def set_box(scene, box, size):
    render = scene.render
    if box is None:
        render.use_border = False
        return
    x0, y0, x1, y1 = box
    render.use_border = True
    render.use_crop_to_border = False
    render.border_min_x = max(0, x0 - MARGIN_PX) / size
    render.border_min_y = max(0, y0 - MARGIN_PX) / size
    render.border_max_x = min(size, x1 + MARGIN_PX) / size
    render.border_max_y = min(size, y1 + MARGIN_PX) / size


def main():
    args = arguments()
    config = load_config()
    manifest, report = load_and_validate(args.manifest, config)
    if manifest is None:
        print("\n".join(error.format() for error in report.errors))
        raise SystemExit(1)
    renderer = BlenderRenderer(config)
    info = renderer.prepare(manifest)
    if info.errors:
        print("\n".join(error.format() for error in info.errors))
        raise SystemExit(1)
    animation = manifest.animations[0]
    sources = timing.source_frames(
        animation.start, animation.end, info.source_fps, loop=animation.loop, fps=config.fps
    )
    step = max(1, len(sources) // max(1, args.frames))
    chosen = [(d, i) for d in DIRECTIONS for i in range(0, len(sources), step)][: len(DIRECTIONS) * args.frames]
    size = manifest.canvas
    work = Path(tempfile.mkdtemp(prefix="timing_"))
    totals = {}
    first = True
    for direction, index in chosen:
        plan = FramePlan(
            animation=animation,
            direction=direction,
            index=index,
            source_frame=sources[index],
            name=naming.frame_name(manifest.model, animation.name, direction, index),
        )
        if first:  # warm-up: Blender builds the scene here
            renderer.render(plan, manifest, work)
            first = False
        for samples in SAMPLE_COUNTS:
            renderer.config = dataclasses.replace(config, render_samples_body=samples)
            renderer.scene.render.use_border = False
            started = time.monotonic()
            full_path = renderer.render(plan, manifest, work).body
            seconds = time.monotonic() - started
            totals.setdefault((samples, "full"), []).append(seconds)
            print(f"TIMING {manifest.model} {samples} full {seconds:.2f}", flush=True)
            full = read_rgba(full_path)
            box = alpha_box(full)
            if box is None:
                continue
            set_box(renderer.scene, box, size)
            started = time.monotonic()
            crop_path = renderer.render(plan, manifest, work).body
            seconds = time.monotonic() - started
            renderer.scene.render.use_border = False
            totals.setdefault((samples, "box"), []).append(seconds)
            print(f"TIMING {manifest.model} {samples} box {seconds:.2f}", flush=True)
            crop = read_rgba(crop_path)
            region = (slice(max(0, box[1] - MARGIN_PX), min(size, box[3] + MARGIN_PX)),
                      slice(max(0, box[0] - MARGIN_PX), min(size, box[2] + MARGIN_PX)))
            diff = np.abs(full[region] - crop[region]) * 255
            print(f"BOXDIFF {manifest.model} {samples} {diff.mean():.4f} {diff.max():.1f}", flush=True)
    for (samples, box), values in sorted(totals.items(), reverse=True):
        print(f"MEAN {manifest.model} {samples} {box} {sum(values) / len(values):.2f} s ({len(values)} renders)")
    renderer.model.close()


main()
