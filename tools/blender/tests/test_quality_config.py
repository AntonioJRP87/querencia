"""The quality thresholds of the vertical slice live in export_config.json
(spec 007, RF-19, RF-20): they are tuned after the first render, not fixed in
the code."""
import json

import pytest

from sprite_export.config import load_config, parse_config
from sprite_export.errors import ExitCode, ExportError

# (key, expected value in the real file)
QUALITY_VALUES = [
    ("edge_margin_px", 4),
    ("pure_pixel_alpha_min", 128),
    ("flat_block_px", 16),
    ("flat_block_alpha_min", 250),
    ("flat_block_std_min", 2.0),
    ("flat_blocks_max_fraction", 0.15),
    ("outline_alpha_min", 40),
    ("outline_alpha_max", 215),
    ("outline_interior_alpha_min", 250),
    ("outline_luminance_ratio", 0.7),
    ("outline_max_fraction", 0.10),
    ("layer_outline_max_fraction", 0.18),
    ("pure_pixels_max", 0),
    ("layer_pure_pixels_max", 5),
    ("loop_jump_ratio", 1.5),
    ("loop_jump_floor", 0.5),
    ("stance_height_tiles", 0.02),
    ("stride_speed_tolerance", 0.1),
    ("duration_tolerance_frames", 1),
    ("plumage_hue_degrees", 8),
    ("reference_mean_max", 2),
    ("reference_far_level", 24),
    ("reference_far_max_fraction", 0.0125),
    ("reference_hair_mean_max", 3.6),
    ("reference_hair_far_max_fraction", 0.023),
    ("reference_loose_hair_mean_max", 5.5),
    ("reference_loose_hair_far_max_fraction", 0.053),
    ("player_heads", 7),
]


@pytest.mark.parametrize("key,expected", QUALITY_VALUES, ids=[k for k, _ in QUALITY_VALUES])
def test_the_real_file_has_the_agreed_thresholds(config, key, expected):
    assert getattr(config.quality, key) == expected


def test_the_quality_thresholds_are_immutable(config):
    with pytest.raises(AttributeError):
        config.quality.edge_margin_px = 0  # type: ignore[misc]


@pytest.mark.parametrize("key,_", QUALITY_VALUES, ids=[k for k, _ in QUALITY_VALUES])
def test_every_threshold_is_required(config_data, key, _):
    del config_data["quality"][key]
    with pytest.raises(ExportError) as raised:
        parse_config(config_data)
    assert raised.value.code == "config.invalid"
    assert raised.value.exit_code == ExitCode.USAGE
    assert f"quality.{key}" in raised.value.message


def test_the_quality_section_is_required(config_data):
    del config_data["quality"]
    with pytest.raises(ExportError) as raised:
        parse_config(config_data)
    assert "quality" in raised.value.message


def test_the_quality_section_must_be_an_object(config_data):
    config_data["quality"] = 4
    with pytest.raises(ExportError) as raised:
        parse_config(config_data)
    assert "quality" in raised.value.message


INVALID = [
    ("edge_margin_px", -1, "negative margin"),
    ("edge_margin_px", 1.5, "margin not an integer"),
    ("edge_margin_px", True, "margin is a boolean"),
    ("pure_pixel_alpha_min", 256, "alpha above 255"),
    ("pure_pixel_alpha_min", -1, "alpha negative"),
    ("flat_block_px", 0, "block of zero pixels"),
    ("flat_block_alpha_min", 300, "block alpha above 255"),
    ("flat_block_std_min", -2.0, "negative deviation"),
    ("flat_block_std_min", "2.0", "deviation as text"),
    ("flat_blocks_max_fraction", 1.5, "fraction above one"),
    ("flat_blocks_max_fraction", -0.1, "fraction negative"),
    ("outline_alpha_min", 216, "outline alpha range inverted"),
    ("outline_alpha_max", 256, "outline alpha above 255"),
    ("outline_interior_alpha_min", -5, "interior alpha negative"),
    ("outline_luminance_ratio", 0, "luminance ratio zero"),
    ("outline_luminance_ratio", 1.5, "luminance ratio above one"),
    ("outline_max_fraction", 2, "outline fraction above one"),
    ("layer_outline_max_fraction", 2, "layer outline fraction above one"),
    ("pure_pixels_max", -1, "negative pure pixels allowed"),
    ("layer_pure_pixels_max", 1.5, "pure pixels allowed with decimals"),
    ("loop_jump_ratio", 0.9, "loop ratio below one"),
    ("loop_jump_floor", -0.5, "negative floor"),
    ("loop_jump_floor", True, "floor is a boolean"),
    ("stance_height_tiles", -0.01, "negative stance height"),
    ("stride_speed_tolerance", 1.5, "stride tolerance above one"),
    ("duration_tolerance_frames", -1, "negative duration tolerance"),
    ("plumage_hue_degrees", -1, "negative hue tolerance"),
    ("plumage_hue_degrees", 200, "hue tolerance above half a turn"),
    ("reference_mean_max", -1, "negative mean difference"),
    ("reference_mean_max", 256, "mean difference above 255"),
    ("reference_far_level", 256, "far level above 255"),
    ("reference_far_max_fraction", 1.5, "far fraction above 1"),
    ("reference_hair_mean_max", 256, "hair mean above 255"),
    ("reference_hair_far_max_fraction", 1.5, "hair far fraction above 1"),
    ("reference_loose_hair_mean_max", 256, "loose hair mean above 255"),
    ("reference_loose_hair_far_max_fraction", 1.5, "loose hair far fraction above 1"),
    ("player_heads", 0, "no heads"),
]


@pytest.mark.parametrize(
    "key,value",
    [(k, v) for k, v, _ in INVALID],
    ids=[reason for _, _, reason in INVALID],
)
def test_invalid_thresholds_are_rejected(config_data, key, value):
    config_data["quality"][key] = value
    with pytest.raises(ExportError) as raised:
        parse_config(config_data)
    assert raised.value.code == "config.invalid"
    assert raised.value.exit_code == ExitCode.USAGE
    assert f"quality.{key}" in raised.value.message


@pytest.mark.parametrize("value", [float("nan"), float("inf")])
def test_a_threshold_that_is_not_finite_is_refused(config_data, value):
    config_data["quality"]["flat_block_std_min"] = value
    with pytest.raises(ExportError) as raised:
        parse_config(config_data)
    assert "quality.flat_block_std_min" in raised.value.message


def test_a_broken_file_is_a_usage_error(tmp_path):
    path = tmp_path / "export_config.json"
    path.write_text("{ not json", encoding="utf-8")
    with pytest.raises(ExportError) as raised:
        load_config(path)
    assert raised.value.exit_code == ExitCode.USAGE


def test_a_file_without_quality_fails_with_code_four(tmp_path, config_data):
    del config_data["quality"]
    path = tmp_path / "export_config.json"
    path.write_text(json.dumps(config_data), encoding="utf-8")
    with pytest.raises(ExportError) as raised:
        load_config(path)
    assert raised.value.exit_code == ExitCode.USAGE
    assert int(ExitCode.USAGE) == 4


def test_alternative_thresholds_are_accepted(config_data):
    config_data["quality"]["edge_margin_px"] = 0
    config_data["quality"]["flat_blocks_max_fraction"] = 1
    config_data["quality"]["outline_alpha_min"] = 215
    config_data["quality"]["outline_alpha_max"] = 215
    config = parse_config(config_data)
    assert config.quality.edge_margin_px == 0
    assert config.quality.flat_blocks_max_fraction == 1


# ---- ranges of the model measurements (spec 007, RF-8, RF-9) -------------

RANGES = [
    ("dog_height_tiles", (0.5, 0.7)),
    ("hen_height_tiles", (0.4, 0.6)),
    ("player_height_tiles", (1.9, 2.1)),
    ("dog_head_ratio", (0.30, 0.40)),
    ("dog_leg_ratio", (0.50, 0.60)),
]


@pytest.mark.parametrize("key,expected", RANGES, ids=[k for k, _ in RANGES])
def test_the_real_file_has_the_agreed_ranges(config, key, expected):
    assert getattr(config.quality, key) == expected


@pytest.mark.parametrize("key,_", RANGES, ids=[k for k, _ in RANGES])
def test_every_range_is_required(config_data, key, _):
    del config_data["quality"][key]
    with pytest.raises(ExportError) as raised:
        parse_config(config_data)
    assert f"quality.{key}" in raised.value.message


BAD_RANGES = [
    ([0.7, 0.5], "range inverted"),
    ([0.5], "one bound only"),
    ([0.5, 0.6, 0.7], "three bounds"),
    ("0.5-0.7", "range as text"),
    ([-0.1, 0.7], "negative bound"),
    ([0.5, "0.7"], "bound as text"),
    ([0.5, True], "bound is a boolean"),
    ([0.5, float("inf")], "bound not finite"),
]


@pytest.mark.parametrize(
    "value", [v for v, _ in BAD_RANGES], ids=[reason for _, reason in BAD_RANGES]
)
def test_invalid_ranges_are_rejected(config_data, value):
    config_data["quality"]["dog_height_tiles"] = value
    with pytest.raises(ExportError) as raised:
        parse_config(config_data)
    assert raised.value.code == "config.invalid"
    assert "quality.dog_height_tiles" in raised.value.message


def test_a_range_with_equal_bounds_is_accepted(config_data):
    config_data["quality"]["dog_head_ratio"] = [0.35, 0.35]
    assert parse_config(config_data).quality.dog_head_ratio == (0.35, 0.35)
