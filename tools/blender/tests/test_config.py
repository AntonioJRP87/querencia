import json

import pytest

from sprite_export.config import Config, load_config, parse_config
from sprite_export.errors import ExitCode, ExportError


# ---- the real file ------------------------------------------------------


def test_loads_the_real_configuration(config_path):
    config = load_config(config_path)
    assert isinstance(config, Config)
    assert config.format_version == "1"
    assert config.fps == 12
    assert config.atlas_max_size == 2048
    assert config.atlas_margin == 2
    assert config.max_atlases_per_pass == 99
    assert config.canvas_default == 512
    assert config.canvas_allowed == (512, 1024)
    assert config.directions_eight == ("s", "sw", "w", "nw", "n", "ne", "e", "se")
    assert config.directions_four == ("sw", "nw", "ne", "se")
    assert config.origin_tolerance_tiles == 0.01
    assert config.in_place_tolerance_tiles == 0.01
    assert config.identifier_max_length == 48
    assert config.max_frames_per_direction == 999
    assert config.render_samples_body == 48
    assert config.render_samples_shadow == 128
    assert config.render_seed == 0
    assert config.body_alpha_floor == 0.05
    assert config.render_box_margin_px == 64
    assert config.render_denoise is True
    assert config.render_sample_clamp == 10
    assert config.shadow_alpha_floor == 0.03


def test_the_gdd_direction_counts_per_model_type(config_path):
    config = load_config(config_path)
    assert config.direction_count_by_type == {
        "player": 8,
        "dog": 8,
        "farm_animal": 8,
        "neighbor": 8,
        "wildlife": 4,
    }


def test_directions_for_a_type_follow_the_table(config_path):
    config = load_config(config_path)
    assert config.directions_for_type("dog") == config.directions_eight
    assert config.directions_for_type("wildlife") == config.directions_four


def test_an_unknown_type_is_an_error(config_path):
    config = load_config(config_path)
    with pytest.raises(ExportError) as raised:
        config.directions_for_type("dragon")
    assert raised.value.code == "config.unknown_type"
    assert raised.value.context["type"] == "dragon"


def test_the_configuration_is_immutable(config_path):
    config = load_config(config_path)
    with pytest.raises(AttributeError):
        config.fps = 24  # type: ignore[misc]


# ---- the file itself ----------------------------------------------------


def test_a_missing_file_is_a_configuration_error(tmp_path):
    with pytest.raises(ExportError) as raised:
        load_config(tmp_path / "nope.json")
    assert raised.value.code == "config.unreadable"
    assert raised.value.exit_code == ExitCode.USAGE


def test_malformed_json_is_a_configuration_error(tmp_path):
    path = tmp_path / "export_config.json"
    path.write_text("{ not json", encoding="utf-8")
    with pytest.raises(ExportError) as raised:
        load_config(path)
    assert raised.value.code == "config.malformed"
    assert raised.value.exit_code == ExitCode.USAGE


def test_the_root_must_be_an_object(tmp_path):
    path = tmp_path / "export_config.json"
    path.write_text("[1, 2]", encoding="utf-8")
    with pytest.raises(ExportError) as raised:
        load_config(path)
    assert raised.value.code == "config.malformed"


def test_load_config_reads_what_parse_config_accepts(tmp_path, config_data):
    path = tmp_path / "export_config.json"
    path.write_text(json.dumps(config_data), encoding="utf-8")
    assert load_config(path) == parse_config(config_data)


# ---- every figure is required -------------------------------------------

REQUIRED_PATHS = [
    ("format_version",),
    ("fps",),
    ("atlas",),
    ("atlas", "max_size"),
    ("atlas", "margin"),
    ("atlas", "max_per_pass"),
    ("canvas",),
    ("canvas", "default"),
    ("canvas", "allowed"),
    ("directions",),
    ("directions", "eight"),
    ("directions", "four"),
    ("directions", "by_type"),
    ("tolerances",),
    ("tolerances", "origin_tiles"),
    ("tolerances", "in_place_tiles"),
    ("names",),
    ("names", "max_length"),
    ("names", "max_frames_per_direction"),
    ("render",),
    ("render", "samples_body"),
    ("render", "samples_shadow"),
    ("render", "seed"),
    ("render", "shadow_alpha_floor"),
    ("render", "body_alpha_floor"),
    ("render", "denoise"),
    ("render", "sample_clamp"),
    ("render", "box_margin_px"),
]


def _delete(data, path):
    node = data
    for key in path[:-1]:
        node = node[key]
    del node[path[-1]]


def _set(data, path, value):
    node = data
    for key in path[:-1]:
        node = node[key]
    node[path[-1]] = value


@pytest.mark.parametrize("path", REQUIRED_PATHS, ids=lambda p: ".".join(p))
def test_every_figure_is_required(config_data, path):
    _delete(config_data, path)
    with pytest.raises(ExportError) as raised:
        parse_config(config_data)
    assert raised.value.code == "config.invalid"
    assert raised.value.exit_code == ExitCode.USAGE
    assert ".".join(path) in raised.value.message


# ---- invalid values -----------------------------------------------------

INVALID_VALUES = [
    (("format_version",), "", "empty format version"),
    (("format_version",), 1, "format version is not text"),
    (("fps",), 0, "fps zero"),
    (("fps",), -12, "fps negative"),
    (("fps",), 12.5, "fps not an integer"),
    (("fps",), True, "fps is a boolean"),
    (("atlas", "max_size"), 0, "atlas size zero"),
    (("atlas", "max_size"), "2048", "atlas size as text"),
    (("atlas", "margin"), -1, "margin negative"),
    (("atlas", "margin"), 1024, "margin leaves no room"),
    (("atlas", "max_per_pass"), 0, "no atlases allowed"),
    (("canvas", "default"), 256, "default canvas not allowed"),
    (("canvas", "allowed"), [], "no canvas allowed"),
    (("canvas", "allowed"), [512, 512], "canvas repeated"),
    (("canvas", "allowed"), [512, -1], "canvas negative"),
    (("canvas", "allowed"), [512, 4096], "canvas bigger than the atlas"),
    (("directions", "eight"), ["s", "sw"], "eight has two"),
    (("directions", "eight"), ["s", "s", "w", "nw", "n", "ne", "e", "se"], "eight repeats"),
    (("directions", "four"), ["sw", "nw", "ne"], "four has three"),
    (("directions", "four"), ["sw", "nw", "ne", "up"], "four is not part of the eight"),
    (("directions", "by_type"), {}, "no model types"),
    (("directions", "by_type"), {"dog": 6}, "type with six directions"),
    (("directions", "by_type"), {"Dog": 8}, "type with an invalid name"),
    (("tolerances", "origin_tiles"), -0.01, "origin tolerance negative"),
    (("tolerances", "in_place_tiles"), "0.01", "in place tolerance as text"),
    (("names", "max_length"), 0, "no room for names"),
    (("names", "max_frames_per_direction"), 0, "no frames allowed"),
    (("render", "samples_body"), 0, "no samples for the body"),
    (("render", "samples_shadow"), 0, "no samples for the shadow"),
    (("render", "seed"), -1, "negative seed"),
    (("render", "shadow_alpha_floor"), 1.0, "shadow floor of 1"),
    (("render", "shadow_alpha_floor"), -0.1, "shadow floor negative"),
    (("render", "body_alpha_floor"), 1.0, "body floor of 1"),
    (("render", "body_alpha_floor"), -0.1, "body floor negative"),
    (("render", "body_alpha_floor"), "0.05", "body floor as text"),
    (("render", "denoise"), "yes", "denoise as text"),
    (("render", "denoise"), 1, "denoise as a number"),
    (("render", "sample_clamp"), -1, "negative clamp"),
    (("render", "sample_clamp"), "10", "clamp as text"),
    (("render", "sample_clamp"), True, "clamp is a boolean"),
    (("render", "box_margin_px"), -1, "negative box margin"),
    (("render", "box_margin_px"), 1.5, "box margin with decimals"),
]


@pytest.mark.parametrize(
    "path,value",
    [(p, v) for p, v, _ in INVALID_VALUES],
    ids=[reason for _, _, reason in INVALID_VALUES],
)
def test_invalid_values_are_rejected(config_data, path, value):
    _set(config_data, path, value)
    with pytest.raises(ExportError) as raised:
        parse_config(config_data)
    assert raised.value.code == "config.invalid"
    assert raised.value.exit_code == ExitCode.USAGE
    assert ".".join(path) in raised.value.message


def test_a_section_that_is_not_an_object_is_rejected(config_data):
    config_data["atlas"] = 2048
    with pytest.raises(ExportError) as raised:
        parse_config(config_data)
    assert raised.value.code == "config.invalid"
    assert "atlas" in raised.value.message


def test_a_valid_alternative_configuration_is_accepted(config_data):
    config_data["fps"] = 24
    config_data["canvas"]["allowed"] = [512, 1024, 2048]
    config_data["canvas"]["default"] = 1024
    config_data["atlas"]["margin"] = 0
    config = parse_config(config_data)
    assert config.fps == 24
    assert config.canvas_allowed == (512, 1024, 2048)
    assert config.canvas_default == 1024
    assert config.atlas_margin == 0


def test_a_direction_name_must_be_lowercase(config_data):
    config_data["directions"]["eight"][0] = "S"
    with pytest.raises(ExportError) as raised:
        parse_config(config_data)
    assert "directions.eight" in raised.value.message


@pytest.mark.parametrize("value", [float("nan"), float("inf")])
def test_a_number_that_is_not_finite_is_refused(config_data, value):
    config_data["render"]["shadow_alpha_floor"] = value
    with pytest.raises(ExportError) as raised:
        parse_config(config_data)
    assert "render.shadow_alpha_floor" in raised.value.message


def test_not_a_number_in_the_json_text_is_refused(tmp_path, config_data):
    text = json.dumps(config_data).replace('"shadow_alpha_floor": 0.03', '"shadow_alpha_floor": NaN')
    assert "NaN" in text
    path = tmp_path / "config.json"
    path.write_text(text)
    with pytest.raises(ExportError):
        load_config(path)


@pytest.mark.parametrize("value", [float("nan"), float("inf")])
def test_a_clamp_that_is_not_finite_is_refused(config_data, value):
    config_data["render"]["sample_clamp"] = value
    with pytest.raises(ExportError) as raised:
        parse_config(config_data)
    assert "render.sample_clamp" in raised.value.message


def test_denoise_can_be_switched_off_and_the_clamp_disabled(config_data):
    config_data["render"]["denoise"] = False
    config_data["render"]["sample_clamp"] = 0
    config = parse_config(config_data)
    assert config.render_denoise is False
    assert config.render_sample_clamp == 0
