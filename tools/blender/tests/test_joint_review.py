"""The command of the joint review package (spec 007b, T18; RF-25, RF-26)."""
import importlib.util
import json
from pathlib import Path

import pytest

from conftest import CONFIG_PATH
from painted_renderer import PaintedRenderer
from sprite_export.config import load_config
from sprite_export.pipeline import run
from sprite_export.png_io import read_png
from sprite_export.progress import Progress

TOOL = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("joint_review", TOOL / "ci" / "joint_review.py")
joint = importlib.util.module_from_spec(spec)
spec.loader.exec_module(joint)


def export(base, name):
    config = load_config(CONFIG_PATH)
    base.mkdir()
    (base / "model.blend").write_bytes(b"b")
    manifest = {
        "model": name,
        "type": "dog",
        "directions": 8,
        "blend": "model.blend",
        "source": {"collection": "C"},
        "shadow": False,
        "canvas": 512,
        "animations": [{"name": "idle", "action": "idle", "start": 1, "end": 24, "loop": True}],
    }
    path = base / "m.json"
    path.write_text(json.dumps(manifest))
    run(path, config, PaintedRenderer(), base / "out", progress=Progress(lambda s: None))
    return base / "out"


@pytest.fixture(scope="module")
def exports(tmp_path_factory):
    root = tmp_path_factory.mktemp("joint")
    return export(root / "a", "dog-a"), export(root / "b", "hen-b")


def run_main(tmp_path, exports, *extra):
    args = ["--out", str(exports[0]), "--out", str(exports[1]), "--artifacts", str(tmp_path / "review"),
            "--summary", str(tmp_path / "summary.md"), *extra]
    return joint.main(args)


def test_it_writes_the_joint_sheet_and_the_summary(tmp_path, exports, capsys):
    assert run_main(tmp_path, exports, "--expect", "dog-a=0.3", "--expect", "hen-b=0.25") == 0
    assert read_png(tmp_path / "review" / "joint_sheet.png").shape[2] == 4
    text = (tmp_path / "summary.md").read_text(encoding="utf-8")
    assert "dog-a" in text and "hen-b" in text and "joint_sheet.png" in text
    out = capsys.readouterr().out
    assert "CHECK joint_sheet: OK" in out
    assert out.count("NOTICE") + out.count("WARNING") == 2


def test_a_size_outside_the_margin_is_a_warning_and_does_not_fail(tmp_path, exports, capsys):
    assert run_main(tmp_path, exports, "--expect", "dog-a=0.01", "--tolerance", "0.001") == 0
    assert "WARNING dog-a" in capsys.readouterr().out


def test_the_durations_and_the_link_go_into_the_summary(tmp_path, exports):
    jobs = tmp_path / "jobs.json"
    jobs.write_text(json.dumps({"jobs": [
        {"name": "hen / export-model", "startedAt": "2026-12-09T09:00:00Z", "completedAt": "2026-12-09T09:09:24Z"}]}))
    assert run_main(tmp_path, exports, "--jobs", str(jobs), "--run-url", "https://example.test/r/9") == 0
    text = (tmp_path / "summary.md").read_text(encoding="utf-8")
    assert "9 min 24 s" in text and "https://example.test/r/9" in text


def test_an_export_that_cannot_be_read_fails(tmp_path, exports, capsys):
    args = ["--out", str(tmp_path / "nothing"), "--artifacts", str(tmp_path / "r"), "--summary", str(tmp_path / "s.md")]
    assert joint.main(args) == 1
    assert "CHECK joint_review: FAIL" in capsys.readouterr().out
