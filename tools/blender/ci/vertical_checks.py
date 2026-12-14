"""Quality checks of the vertical slice models in the CI (spec 007a, RF-19,
RF-20, RF-23, RF-24).

    python ci/vertical_checks.py --manifest <manifest> --out <export> \
        --artifacts <folder for sheets and GIFs> --summary <markdown file>

Prints one line per check ("CHECK <name>: OK|FAIL <value> / <limit>"), writes
the review sheets, the GIFs and the summary even when a check fails, and exits
with 1 if any failed.
"""
import argparse
import json
import sys
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL))

from sprite_export import gifs, sheet, vertical  # noqa: E402
from sprite_export.config import load_config  # noqa: E402
from sprite_export.errors import ExportError  # noqa: E402
from sprite_export.exported import ExportedModel  # noqa: E402


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--manifest", required=True)
    parser.add_argument("--out", required=True)
    parser.add_argument("--artifacts", required=True)
    parser.add_argument("--summary", required=True)
    parser.add_argument("--source-fps", type=float, default=24.0)
    parser.add_argument("--config", default=str(TOOL / "export_config.json"))
    args = parser.parse_args(argv)
    try:
        config = load_config(Path(args.config))
        expected = vertical.expectations(args.manifest, config, args.source_fps)
        model = ExportedModel(args.out)
        layer = json.loads(Path(args.manifest).read_text(encoding="utf-8")).get("layer")
        # A layer of the player (spec 010): empty frames are measured apart, not as frames.
        kind = layer.get("kind") if isinstance(layer, dict) else None
        results = vertical.check_export(model, config, expected, layer_kind=kind)
    except ValueError as error:
        print(f"CHECK manifest: FAIL {error}")
        return 1
    except ExportError as error:
        print(f"CHECK export: FAIL {error.code}: {error}")
        return 1

    for r in results:
        print(f"CHECK {r.name}: {'OK' if r.ok else 'FAIL'} {r.value:.4g} / {r.limit:.4g}")
        for text in r.details:
            print(f"  {text}")
    text = vertical.summary(model, results)
    Path(args.summary).write_text(text, encoding="utf-8")
    try:
        folder = Path(args.artifacts)
        sheet.write_sheets([model], folder)
        gifs.write_gifs(model, folder)
    except ExportError as error:
        print(f"CHECK artifacts: FAIL {error.code}: {error}")
        return 1
    return 0 if all(r.ok for r in results) else 1


if __name__ == "__main__":
    sys.exit(main())
