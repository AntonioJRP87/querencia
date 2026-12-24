"""The box of a frame against a full render (spec 010, RNF-3; task 010d T1).

Run it with Blender, opening the template scene, after generating the player:

    blender -b escena_plantilla.blend --python-exit-code 1 \
        --python ci/box_checks.py -- [--samples 16]

For a sample of layers, animations and directions it works out the box of the
frame by projection (``ModelScene.render_box``), renders the frame in full and
checks that nothing the export would keep (alpha above the floor of the body)
is outside the box. It prints one line per case ("CHECK box <layer> <anim>
<dir>: OK|FAIL <spill px> / <margin px>", plus how much of the canvas the box
covers) and raises at the end if any failed, so that the job fails.
"""
import argparse
import dataclasses
import json
import sys
import tempfile
import time
import traceback
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL))
sys.path.insert(0, str(TOOL / "ci"))

from box_cases import CASES, DIRECTIONS  # noqa: E402
from player_manifest import build_manifest_data  # noqa: E402

from sprite_export import player_index, png_io, trim  # noqa: E402
from sprite_export.blender_render import BlenderRenderer  # noqa: E402
from sprite_export.config import load_config  # noqa: E402
from sprite_export.pipeline import FramePlan  # noqa: E402
from sprite_export.validation import load_and_validate  # noqa: E402

CATALOG = TOOL.parents[1] / "assets" / "data" / "player_catalog.json"
# Layer, animations to sample: ci/box_cases.py (the widest silhouettes, the hair, the tool and
# the loose clothes on both silhouettes).
# The border render against the full render, with the real settings of the export
# (denoise and samples of the configuration): frames, mean and worst difference.
BORDER_CASES = [("body-s1", "walk", "e"), ("body-s1", "walk", "ne"), ("hair-short-s1", "run", "s"), ("tool-hoe", "dig", "w")]
BORDER_MEAN_MAX = 0.08  # levels of 0 to 255, over the whole canvas and the four channels
BORDER_SPEEDUP_MIN = 0.5  # the border render must take at most half the time


def arguments():
    parser = argparse.ArgumentParser()
    parser.add_argument("--samples", type=int, default=16, help="samples of the test renders (speed)")
    return parser.parse_args(sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else [])


def load_manifest(catalog, layer, animations, folder, config, *, render_box):
    data = build_manifest_data(catalog, layer, animations)
    data["blend"] = str(TOOL / "models" / data["blend"])
    data["render_box"] = render_box
    path = folder / f"{layer}-{'box' if render_box else 'full'}.json"
    path.write_text(json.dumps(data), encoding="utf-8")
    manifest, report = load_and_validate(path, config)
    if manifest is None:
        raise SystemExit("; ".join(e.format() for e in report.errors))
    return manifest


def _pure_pixels(image, config):
    """Pixels of the body that are pure black or white (the quality check)."""
    import numpy as np

    body = image[:, :, 3] >= config.quality.pure_pixel_alpha_min
    rgb = image[:, :, :3]
    return int((body & (np.all(rgb == 0, axis=2) | np.all(rgb == 255, axis=2))).sum())


def border_checks(config, catalog):
    """Render some frames in full and by box and compare them."""
    import numpy as np

    renderer = BlenderRenderer(config)
    failures = []
    with tempfile.TemporaryDirectory() as folder:
        folder = Path(folder)
        for layer, animation_name, direction in BORDER_CASES:
            label = f"border {layer} {animation_name} {direction}"
            try:
                results = {}
                for render_box in (False, True):
                    manifest = load_manifest(catalog, layer, (animation_name,), folder, config, render_box=render_box)
                    info = renderer.prepare(manifest)
                    if info.errors:
                        raise SystemExit("; ".join(e.format() for e in info.errors))
                    animation = manifest.animations[0]
                    source_frame = animation.start if direction == "e" else (animation.start + animation.end) // 2
                    plan = FramePlan(animation, direction, 0, source_frame, f"{layer}_{render_box}")
                    started = time.monotonic()
                    paths = renderer.render(plan, manifest, folder)
                    results[render_box] = (time.monotonic() - started, png_io.read_png(paths.body))
                (full_time, full), (box_time, boxed) = results[False], results[True]
                diff = np.abs(full.astype(np.int16) - boxed.astype(np.int16))
                mean, worst = float(diff.mean()), int(diff.max())
                ratio = box_time / full_time
                pure = {key: _pure_pixels(value[1], config) for key, value in results.items()}
                ok = mean <= BORDER_MEAN_MAX and ratio <= BORDER_SPEEDUP_MIN
                if not ok:
                    failures.append(label)
                print(
                    f"CHECK {label}: {'OK' if ok else 'FAIL'} mean {mean:.4f} / {BORDER_MEAN_MAX} "
                    f"(worst {worst}/255), pure pixels {pure[False]} full / {pure[True]} box, time {box_time:.1f} s of {full_time:.1f} s = {ratio:.0%} / {BORDER_SPEEDUP_MIN:.0%}"
                )
            except Exception as error:  # noqa: BLE001 - any failure is a failed check
                failures.append(label)
                print(f"CHECK {label}: FAIL {error}")
                traceback.print_exc()
    renderer.model.close()
    return failures


def main():
    args = arguments()
    base = load_config()
    config = dataclasses.replace(base, render_samples_body=args.samples, render_denoise=False)
    catalog = player_index.load_catalog(CATALOG)
    renderer = BlenderRenderer(config)
    failures = []
    fractions = []
    with tempfile.TemporaryDirectory() as folder:
        folder = Path(folder)
        for layer, animations in CASES:
            data = build_manifest_data(catalog, layer, animations)
            # A whole frame: with the border render outside the box is empty and the spill is 0 by
            # construction (reviewer of 010f).
            data["render_box"] = False
            path = folder / f"{layer}.json"
            data["blend"] = str(TOOL / "models" / data["blend"])
            path.write_text(json.dumps(data), encoding="utf-8")
            manifest, report = load_and_validate(path, config)
            if manifest is None:
                raise SystemExit("; ".join(e.format() for e in report.errors))
            info = renderer.prepare(manifest)
            if info.errors:
                raise SystemExit("; ".join(e.format() for e in info.errors))
            for animation in manifest.animations:
                source_frame = (animation.start + animation.end) // 2
                for direction in DIRECTIONS:
                    name = f"{layer}_{animation.name}_{direction}"
                    label = f"box {layer} {animation.name} {direction}"
                    try:
                        renderer.model.set_direction(direction, manifest.front)
                        renderer.model.apply_frame(animation, source_frame)
                        box = renderer.model.render_box()
                        plan = FramePlan(animation, direction, 0, source_frame, name)
                        paths = renderer.render(plan, manifest, folder)
                        image = trim.clean_body(png_io.read_png(paths.body), config.body_alpha_floor)
                        spill = box.spill(trim.alpha_box(image))
                        fractions.append(box.area_fraction)
                        status = "OK" if spill == 0 else "FAIL"
                        if spill:
                            failures.append(label)
                        print(f"CHECK {label}: {status} {spill} / {config.render_box_margin_px} (box {box.area_fraction:.1%} of the canvas)")
                    except Exception as error:  # noqa: BLE001 - any failure is a failed check
                        failures.append(label)
                        print(f"CHECK {label}: FAIL {error}")
                        traceback.print_exc()
    renderer.model.close()
    failures += border_checks(base, catalog)
    if fractions:
        print(f"CHECK box coverage: OK mean {sum(fractions) / len(fractions):.1%}, max {max(fractions):.1%} of the canvas")
    if failures:
        raise SystemExit(f"Recuadros que no contienen el dibujo: {', '.join(failures)}")
    print("CHECK all: OK")


main()
