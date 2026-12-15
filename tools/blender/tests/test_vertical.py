"""Checks of a whole export for the vertical slice (spec 007a, RF-19, RF-20,
RF-23, RF-24)."""
import importlib.util
import json
from pathlib import Path

import numpy as np
import pytest

from conftest import CONFIG_PATH
from painted_renderer import PaintedRenderer
from sprite_export import vertical
from sprite_export.config import load_config
from sprite_export.exported import ExportedModel
from sprite_export.pipeline import run
from sprite_export.png_io import read_png, write_png
from sprite_export.progress import Progress

TOOL = Path(__file__).resolve().parents[1]


@pytest.fixture(scope="module")
def config():
    return load_config(CONFIG_PATH)


def export(tmp_path, config, renderer, *, canvas=512):
    (tmp_path / "model.blend").write_bytes(b"b")
    manifest = {
        "model": "critter",
        "type": "wildlife",
        "directions": 4,
        "blend": "model.blend",
        "source": {"collection": "C"},
        "shadow": False,
        "canvas": canvas,
        "animations": [
            {"name": "idle", "action": "idle", "start": 1, "end": 24, "loop": True},
            {"name": "walk", "action": "walk", "start": 1, "end": 12, "loop": True},
        ],
    }
    path = tmp_path / "m.json"
    path.write_text(json.dumps(manifest))
    out = tmp_path / "out"
    run(path, config, renderer, out, progress=Progress(lambda s: None))
    return path, out


@pytest.fixture()
def good(tmp_path, config):
    return export(tmp_path, config, PaintedRenderer())


def results_by_name(results):
    return {r.name: r for r in results}


def test_a_good_export_passes_every_check(good, config):
    manifest_path, out = good
    results = vertical.check_export(ExportedModel(out), config, vertical.expectations(manifest_path, config, 24.0))
    by_name = results_by_name(results)
    assert set(by_name) == {
        "frames_expected", "edge_margin", "pure_pixels", "flat_blocks", "dark_outline", "pivot_center",
        "loop_jump",
    }
    assert all(r.ok for r in results), [r.details for r in results if not r.ok]


def test_a_border_touching_body_fails_the_margin(tmp_path, config):
    manifest_path, out = export(tmp_path, config, PaintedRenderer(size=(120, 506)))
    results = results_by_name(
        vertical.check_export(ExportedModel(out), config, vertical.expectations(manifest_path, config, 24.0))
    )
    assert not results["edge_margin"].ok
    assert results["edge_margin"].value < config.quality.edge_margin_px
    assert "critter_" in results["edge_margin"].details[0]


def failing(results):
    return {r.name for r in results if not r.ok}


def check(tmp_path, config, renderer, **kwargs):
    manifest_path, out = export(tmp_path, config, renderer, **kwargs)
    return vertical.check_export(
        ExportedModel(out), config, vertical.expectations(manifest_path, config, 24.0)
    )


def test_a_flat_body_fails_only_flat_blocks(tmp_path, config):
    assert failing(check(tmp_path, config, PaintedRenderer(flat=True))) == {"flat_blocks"}


def test_a_dark_outline_fails_only_the_outline(tmp_path, config):
    assert failing(check(tmp_path, config, PaintedRenderer(outline=20))) == {"dark_outline"}


def test_a_body_too_small_for_blocks_fails_without_stopping(tmp_path, config):
    results = check(tmp_path, config, PaintedRenderer(size=(14, 14)))
    by_name = results_by_name(results)
    assert not by_name["flat_blocks"].ok
    assert "loop_jump" in by_name


def test_flat_blocks_and_outline_are_measured_on_the_first_frame_only(tmp_path, config):
    results = check(tmp_path, config, PaintedRenderer(flat_after_first=True))
    assert failing(results) == set()


def test_a_displaced_pivot_fails(good, config):
    manifest_path, out = good
    document = json.loads((out / "critter.json").read_text())
    document["animations"][0]["directions"]["sw"][0]["body"]["pivot_canvas"] = {"x": 200, "y": 256}
    (out / "critter.json").write_text(json.dumps(document))
    results = results_by_name(
        vertical.check_export(ExportedModel(out), config, vertical.expectations(manifest_path, config, 24.0))
    )
    assert failing(results.values()) == {"pivot_center"}


def test_a_jerky_loop_fails(tmp_path, config):
    manifest_path, out = export(tmp_path, config, PaintedRenderer(loop="jerk"))
    results = results_by_name(
        vertical.check_export(ExportedModel(out), config, vertical.expectations(manifest_path, config, 24.0))
    )
    assert not results["loop_jump"].ok
    assert "idle" in results["loop_jump"].details[0]


def test_a_non_looping_animation_is_not_checked_for_the_loop(tmp_path, config):
    manifest_path, out = export(tmp_path, config, PaintedRenderer(loop="jerk"))
    expected = vertical.expectations(manifest_path, config, 24.0)
    expected = vertical.Expectations(expected.names, {"idle": False, "walk": False})
    results = results_by_name(vertical.check_export(ExportedModel(out), config, expected))
    assert results["loop_jump"].ok


def test_missing_frames_are_reported_by_name(good, config):
    manifest_path, out = good
    document = json.loads((out / "critter.json").read_text())
    del document["animations"][1]["directions"]["sw"][0]
    (out / "critter.json").write_text(json.dumps(document))
    results = results_by_name(
        vertical.check_export(ExportedModel(out), config, vertical.expectations(manifest_path, config, 24.0))
    )
    assert not results["frames_expected"].ok
    assert "critter_walk_sw_000" in results["frames_expected"].details[0]


def test_a_pure_black_pixel_fails(tmp_path, config):
    manifest_path, out = export(tmp_path, config, PaintedRenderer())
    atlas = out / "critter_body_00.png"
    image = read_png(atlas)
    ys, xs = np.nonzero(image[..., 3] == 255)
    image[ys[0], xs[0], :3] = 0
    write_png(atlas, image)
    results = results_by_name(
        vertical.check_export(ExportedModel(out), config, vertical.expectations(manifest_path, config, 24.0))
    )
    assert not results["pure_pixels"].ok


def test_the_summary_has_the_table_and_the_atlas_sizes(good, config):
    manifest_path, out = good
    model = ExportedModel(out)
    results = vertical.check_export(model, config, vertical.expectations(manifest_path, config, 24.0))
    text = vertical.summary(model, results)
    assert "| edge_margin |" in text
    assert "| loop_jump |" in text
    assert "critter_body_00" in text
    assert "MiB" in text and " × " in text


def test_a_failing_summary_lists_the_details(tmp_path, config):
    manifest_path, out = export(tmp_path, config, PaintedRenderer(size=(120, 506)))
    model = ExportedModel(out)
    results = vertical.check_export(model, config, vertical.expectations(manifest_path, config, 24.0))
    text = vertical.summary(model, results)
    assert "FAIL" in text and "px del borde" in text


def load_script():
    spec = importlib.util.spec_from_file_location("vertical_checks", TOOL / "ci" / "vertical_checks.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def arguments(manifest_path, out, tmp_path):
    return [
        "--manifest", str(manifest_path), "--out", str(out),
        "--artifacts", str(tmp_path / "art"), "--summary", str(tmp_path / "summary.md"),
    ]


def test_the_script_prints_the_checks_and_writes_the_artifacts(good, tmp_path, capsys):
    manifest_path, out = good
    code = load_script().main(arguments(manifest_path, out, tmp_path))
    printed = capsys.readouterr().out
    assert code == 0
    assert "CHECK edge_margin: OK" in printed
    assert (tmp_path / "art" / "critter_sheet.png").is_file()
    assert (tmp_path / "art" / "critter_idle_sw.gif").is_file()
    assert "loop_jump" in (tmp_path / "summary.md").read_text()


def test_the_script_fails_with_exit_1_and_still_writes_the_artifacts(tmp_path, config, capsys):
    manifest_path, out = export(tmp_path, config, PaintedRenderer(loop="jerk"))
    code = load_script().main(arguments(manifest_path, out, tmp_path))
    assert code == 1
    assert "CHECK loop_jump: FAIL" in capsys.readouterr().out
    assert (tmp_path / "art" / "critter_sheet.png").is_file()
    assert (tmp_path / "summary.md").is_file()


def test_the_script_reports_an_invalid_manifest(tmp_path, capsys):
    bad = tmp_path / "bad.json"
    bad.write_text("{}")
    code = load_script().main(arguments(bad, tmp_path / "none", tmp_path))
    assert code == 1
    assert "manifest" in capsys.readouterr().out.lower()


def test_the_script_reports_a_missing_export(good, tmp_path, capsys):
    manifest_path, _ = good
    code = load_script().main(arguments(manifest_path, tmp_path / "nothing", tmp_path))
    assert code == 1
    assert "exported.no_json" in capsys.readouterr().out


def test_extra_frames_are_reported(good, config):
    manifest_path, out = good
    document = json.loads((out / "critter.json").read_text())
    extra = dict(document["animations"][1]["directions"]["sw"][0], name="critter_walk_sw_099", index=99)
    document["animations"][1]["directions"]["sw"].append(extra)
    (out / "critter.json").write_text(json.dumps(document))
    results = results_by_name(
        vertical.check_export(ExportedModel(out), config, vertical.expectations(manifest_path, config, 24.0))
    )
    assert not results["frames_expected"].ok
    assert "critter_walk_sw_099" in results["frames_expected"].details[0]


def test_a_layer_of_the_player_has_its_own_limit_for_the_dark_edge(good, config):
    import dataclasses

    manifest_path, out = good
    model = ExportedModel(out)
    expected = vertical.expectations(manifest_path, config, 24.0)
    strict = dataclasses.replace(
        config, quality=dataclasses.replace(config.quality, outline_max_fraction=0.0, layer_outline_max_fraction=1.0)
    )
    plain = {r.name: r for r in vertical.check_export(model, strict, expected)}
    layer = {r.name: r for r in vertical.check_export(model, strict, expected, layer_kind="outfit")}
    assert plain["dark_outline"].limit == 0.0
    assert layer["dark_outline"].limit == 1.0 and layer["dark_outline"].ok


def test_a_layer_of_the_player_allows_a_few_pure_pixels(good, config):
    import dataclasses

    manifest_path, out = good
    model = ExportedModel(out)
    expected = vertical.expectations(manifest_path, config, 24.0)
    loose = dataclasses.replace(
        config, quality=dataclasses.replace(config.quality, pure_pixels_max=0, layer_pure_pixels_max=7)
    )
    plain = {r.name: r for r in vertical.check_export(model, loose, expected)}
    layer = {r.name: r for r in vertical.check_export(model, loose, expected, layer_kind="outfit")}
    assert plain["pure_pixels"].limit == 0
    assert layer["pure_pixels"].limit == 7
