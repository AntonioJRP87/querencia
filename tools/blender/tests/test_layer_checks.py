"""The checks of each layer of the player (spec 010, RF-7, RF-8, RF-20 and
D-9): the image checks of the 007 per layer, and the measures of the body."""
import json

import numpy as np
import pytest

from conftest import CONFIG_PATH, TOOL_DIR
from painted_renderer import PaintedRenderer
from sprite_export import model_measure, quality, vertical
from sprite_export.config import load_config
from sprite_export.exported import ExportedModel
from sprite_export.pipeline import run
from sprite_export.progress import Progress

CONTROLS_RULES = TOOL_DIR.parents[1] / "assets" / "data" / "controls_rules.json"
BACK = ("n", "nw", "ne")


@pytest.fixture(scope="module")
def config():
    return load_config(CONFIG_PATH)


def export_layer(tmp_path, config, layer, renderer, *, model="player-hair-short-s1"):
    (tmp_path / "model.blend").write_bytes(b"b")
    manifest = {
        "model": model,
        "type": "player",
        "directions": 8,
        "blend": "model.blend",
        "source": {"collection": "Layer"},
        "shadow": False,
        "layer": layer,
        "animations": [
            {"name": "idle", "action": "idle", "start": 1, "end": 12, "loop": True},
            {"name": "dig", "action": "dig", "start": 1, "end": 12},
        ],
    }
    if layer["kind"] != "body":
        manifest["holdout"] = ["Body"]
    path = tmp_path / "m.json"
    path.write_text(json.dumps(manifest))
    out = tmp_path / "out"
    run(path, config, renderer, out, progress=Progress(lambda s: None))
    return path, out


def check(path, out, config, kind):
    model = ExportedModel(out)
    expected = vertical.expectations(path, config, 24.0)
    return {r.name: r for r in vertical.check_export(model, config, expected, layer_kind=kind)}


HAIR = {"kind": "hair", "variant": "short", "silhouette": "s1"}
FEATURES = {"kind": "features", "silhouette": "s1"}
TOOL = {"kind": "tool", "variant": "hoe"}
OUTFIT = {"kind": "outfit", "variant": "workwear", "silhouette": "s1"}


def hidden_from_the_back(plan):
    return plan.direction in BACK


# ---- the image checks of each layer -----------------------------------------------------------


def test_a_good_layer_passes_every_check_and_has_the_empty_frames_check(tmp_path, config):
    path, out = export_layer(tmp_path, config, OUTFIT, PaintedRenderer(), model="player-outfit-workwear-s1")
    results = check(path, out, config, "outfit")
    assert set(results) == {
        "frames_expected", "edge_margin", "pure_pixels", "flat_blocks", "dark_outline",
        "pivot_center", "loop_jump", "empty_frames",
    }
    assert all(r.ok for r in results.values()), [r.details for r in results.values() if not r.ok]


def test_without_a_layer_the_checks_of_the_007_do_not_change(tmp_path, config):
    path, out = export_layer(tmp_path, config, OUTFIT, PaintedRenderer(), model="player-outfit-workwear-s1")
    model = ExportedModel(out)
    names = {r.name for r in vertical.check_export(model, config, vertical.expectations(path, config, 24.0))}
    assert "empty_frames" not in names


@pytest.mark.parametrize("layer", [HAIR, FEATURES, TOOL])
def test_a_layer_that_can_be_hidden_passes_with_its_empty_frames(tmp_path, config, layer):
    path, out = export_layer(tmp_path, config, layer, PaintedRenderer(empty=hidden_from_the_back))
    results = check(path, out, config, layer["kind"])
    assert all(r.ok for r in results.values()), [r.details for r in results.values() if not r.ok]
    assert results["empty_frames"].value == 2 * 3 * 6  # 2 animations × 3 directions × 6 frames
    assert results["empty_frames"].ok


@pytest.mark.parametrize("layer", [OUTFIT, {"kind": "body", "silhouette": "s1"}])
def test_an_empty_frame_fails_in_the_body_and_the_outfit(tmp_path, config, layer):
    path, out = export_layer(
        tmp_path, config, {**HAIR}, PaintedRenderer(empty=hidden_from_the_back)
    )  # exported as hair (the export allows it); checked as body or outfit
    results = check(path, out, config, layer["kind"])
    assert not results["empty_frames"].ok
    assert results["empty_frames"].limit == 0
    assert "player-hair-short-s1_idle_n" in results["empty_frames"].details[0] or (
        "player-hair-short-s1_idle_nw" in results["empty_frames"].details[0]
    )


def test_a_small_layer_gives_flat_blocks_and_outline_as_not_applicable(tmp_path, config):
    path, out = export_layer(tmp_path, config, FEATURES, PaintedRenderer(size=(12, 6)), model="player-features-s1")
    results = check(path, out, config, "features")
    for name in ("flat_blocks", "dark_outline"):
        assert results[name].ok
        assert any("no aplica" in line for line in results[name].details)


def test_without_a_layer_a_small_model_still_fails_flat_blocks(tmp_path, config):
    path, out = export_layer(tmp_path, config, FEATURES, PaintedRenderer(size=(12, 6)), model="player-features-s1")
    model = ExportedModel(out)
    results = {r.name: r for r in vertical.check_export(model, config, vertical.expectations(path, config, 24.0))}
    assert not results["flat_blocks"].ok


def test_a_flat_layer_with_big_blocks_still_fails(tmp_path, config):
    path, out = export_layer(tmp_path, config, OUTFIT, PaintedRenderer(flat=True), model="player-outfit-workwear-s1")
    results = check(path, out, config, "outfit")
    assert not results["flat_blocks"].ok


def test_an_opaque_block_is_found_or_not():
    thresholds = load_config(CONFIG_PATH).quality
    image = np.zeros((40, 40, 4), np.uint8)
    assert not quality.has_opaque_block(image, thresholds)
    image[8:24, 8:24] = (100, 100, 100, 255)  # 16 × 16 but not on the grid of blocks
    assert not quality.has_opaque_block(image, thresholds)
    image[0:16, 16:32] = (100, 100, 100, 255)
    assert quality.has_opaque_block(image, thresholds)


def test_an_image_smaller_than_a_block_has_no_opaque_block():
    thresholds = load_config(CONFIG_PATH).quality
    image = np.full((8, 40, 4), 255, np.uint8)
    assert not quality.has_opaque_block(image, thresholds)


# ---- the measures of the body -----------------------------------------------------------------


def targets():
    return model_measure.player_stride_targets(json.loads(CONTROLS_RULES.read_text()))


def test_the_targets_of_the_stride_are_the_speeds_of_the_game():
    assert targets() == {"walk": 1.6, "run": 3.5, "walk-tired": 0.96}


def test_the_targets_need_the_three_speeds():
    with pytest.raises(ValueError):
        model_measure.player_stride_targets({"walkTilesPerSecond": 1.6})


def body_points(crown=2.0, chin=2.0 / 7):
    return {"crown": (0.0, 0.0, crown), "chin": (0.0, 0.0, crown - chin)}


def test_the_measures_of_the_body_are_its_height_and_its_head():
    measures = model_measure.player_layer_measures(body_points(), 0.0)
    assert measures["height"] == pytest.approx(2.0)
    assert measures["heads"] == pytest.approx(7.0)


def test_a_body_upside_down_cannot_be_measured():
    with pytest.raises(ValueError):
        model_measure.player_layer_measures({"crown": (0, 0, -1.0), "chin": (0, 0, -1.2)}, 0.0)
    with pytest.raises(ValueError):
        model_measure.player_layer_measures({"crown": (0, 0, 2.0), "chin": (0, 0, 2.1)}, 0.0)


def strides(walk=1.6, run=3.5, tired=0.96):
    return {"walk": {"leg_l": walk, "leg_r": walk}, "run": {"leg_l": run, "leg_r": run},
            "walk-tired": {"leg_l": tired, "leg_r": tired}}


def layer_checks(config, measures=None, speeds=None, offset=0.0):
    measures = measures or model_measure.player_layer_measures(body_points(), 0.0)
    found = model_measure.player_layer_checks(measures, offset, speeds or strides(), targets(), config)
    return {r.name: r for r in found}


def test_a_body_of_2_tiles_with_7_heads_and_the_right_stride_passes(config):
    results = layer_checks(config)
    assert set(results) == {
        "player_height", "player_heads", "origin_offset", "walk_stride", "run_stride", "walk-tired_stride",
    }
    assert all(r.ok for r in results.values())


@pytest.mark.parametrize(("height", "ok"), [(1.9, True), (2.1, True), (1.89, False), (2.11, False)])
def test_the_height_is_2_tiles_plus_minus_5_percent(config, height, ok):
    measures = model_measure.player_layer_measures(body_points(crown=height, chin=height / 7), 0.0)
    assert layer_checks(config, measures)["player_height"].ok is ok


def test_the_heads_only_inform(config):
    measures = model_measure.player_layer_measures(body_points(chin=2.0 / 5), 0.0)
    result = layer_checks(config, measures)["player_heads"]
    assert result.ok
    assert result.value == pytest.approx(5.0)
    assert result.limit == 7
    assert any("solo se informa" in line for line in result.details)


def test_a_stride_off_by_more_than_10_percent_fails(config):
    results = layer_checks(config, speeds=strides(tired=1.1))
    assert not results["walk-tired_stride"].ok
    assert results["walk_stride"].ok


def test_a_missing_stride_fails_with_its_animation(config):
    speeds = strides()
    del speeds["run"]
    result = layer_checks(config, speeds=speeds)["run_stride"]
    assert not result.ok
    assert "run" in result.details[0]


def test_an_origin_away_from_the_centre_fails(config):
    assert not layer_checks(config, offset=0.5)["origin_offset"].ok


@pytest.mark.parametrize("layer", [HAIR, FEATURES, TOOL])
def test_a_layer_that_is_seen_in_no_frame_fails(tmp_path, config, layer):
    """What a wrong holdout leaves: a layer that can be hidden, hidden always."""
    path, out = export_layer(tmp_path, config, layer, PaintedRenderer(empty=lambda plan: True))
    results = check(path, out, config, layer["kind"])
    assert not results["empty_frames"].ok
    assert "no se ve en ninguno" in results["empty_frames"].details[0]
