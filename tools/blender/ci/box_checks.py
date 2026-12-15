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
import traceback
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL))
sys.path.insert(0, str(TOOL / "ci"))

from player_manifest import build_manifest_data  # noqa: E402

from sprite_export import player_index, png_io, trim  # noqa: E402
from sprite_export.blender_render import BlenderRenderer  # noqa: E402
from sprite_export.config import load_config  # noqa: E402
from sprite_export.pipeline import FramePlan  # noqa: E402
from sprite_export.validation import load_and_validate  # noqa: E402

CATALOG = TOOL.parents[1] / "assets" / "data" / "player_catalog.json"
# Layer, animations to sample: the widest silhouettes and the hair (its strands
# leave the mesh the most) and the tool (the hoe leaves the body on dig).
CASES = [
    ("body-s1", ("walk", "run")),
    ("outfit-workwear-s1", ("walk",)),
    ("hair-short-s1", ("walk", "run")),
    ("tool-hoe", ("dig",)),
]
DIRECTIONS = ("s", "ne", "w")


def arguments():
    parser = argparse.ArgumentParser()
    parser.add_argument("--samples", type=int, default=16, help="samples of the test renders (speed)")
    return parser.parse_args(sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else [])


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
    if fractions:
        print(f"CHECK box coverage: OK mean {sum(fractions) / len(fractions):.1%}, max {max(fractions):.1%} of the canvas")
    renderer.model.close()
    if failures:
        raise SystemExit(f"Recuadros que no contienen el dibujo: {', '.join(failures)}")
    print("CHECK all: OK")


main()
