"""The joint review package of the vertical slice in the CI (spec 007b, T18;
RF-25, RF-26): the sheet with the dog and the hen together, a notice with the
size of each animal against the player and the summary for the art review.

    python ci/joint_review.py --out <dog export> --out <hen export> \
        --expect border-collie=0.30 --expect hen=0.25 --tolerance 0.05 \
        --artifacts <folder> --summary <markdown file> [--jobs jobs.json] [--run-url URL]

The notices never fail the job (the shapes are checked by model_checks): they
tell the owner what to look at. It exits with 1 only if an export cannot be read.
"""
import argparse
import json
import sys
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL))

from sprite_export import review, sheet  # noqa: E402
from sprite_export.errors import ExportError  # noqa: E402
from sprite_export.exported import ExportedModel  # noqa: E402
from sprite_export.png_io import write_png  # noqa: E402


def parse_expectations(items):
    found = {}
    for item in items:
        name, _, value = item.partition("=")
        found[name] = float(value)
    return found


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", action="append", required=True)
    parser.add_argument("--expect", action="append", default=[])
    parser.add_argument("--tolerance", type=float, default=0.05)
    parser.add_argument("--artifacts", required=True)
    parser.add_argument("--summary", required=True)
    parser.add_argument("--jobs")
    parser.add_argument("--run-url")
    args = parser.parse_args(argv)
    try:
        models = [ExportedModel(path) for path in args.out]
        expected = parse_expectations(args.expect)
        notices = [
            review.height_notice(model, expected[model.name], args.tolerance)
            for model in models
            if model.name in expected
        ]
        folder = Path(args.artifacts)
        folder.mkdir(parents=True, exist_ok=True)
        write_png(folder / "joint_sheet.png", sheet.joint_sheet(models))
    except (ExportError, ValueError, OSError) as error:
        print(f"CHECK joint_review: FAIL {error}")
        return 1
    print("CHECK joint_sheet: OK")
    for notice in notices:
        print(f"{'NOTICE' if notice.ok else 'WARNING'} {notice.text()}")
    jobs = []
    if args.jobs:
        jobs = review.job_durations(json.loads(Path(args.jobs).read_text(encoding="utf-8")))
    text = review.summary(models, notices, jobs, run_url=args.run_url, files=["joint_sheet.png"])
    Path(args.summary).write_text(text, encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
