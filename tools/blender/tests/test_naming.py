import pytest

from sprite_export import naming
from sprite_export.errors import ExportError


# ---- identifiers --------------------------------------------------------


@pytest.mark.parametrize(
    "value",
    ["cow", "border-collie-adult", "a", "1", "walk-2", "x" * 48],
)
def test_valid_identifiers_have_no_problem(config, value):
    assert naming.check_identifier(value, config, "model") is None


@pytest.mark.parametrize(
    "value,reason",
    [
        ("", "empty"),
        ("Cow", "uppercase"),
        ("cow_adult", "underscore"),
        ("cow adult", "space"),
        ("vaca-ñ", "non ascii letter"),
        ("cow.walk", "dot"),
        ("x" * 49, "49 characters"),
        (None, "not text"),
        (5, "number"),
    ],
)
def test_invalid_identifiers_report_an_error(config, value, reason):
    error = naming.check_identifier(value, config, "model")
    assert isinstance(error, ExportError), reason
    assert error.code == "naming.invalid_identifier"
    assert error.context["field"] == "model"
    assert error.context["value"] == value


def test_the_length_limit_comes_from_the_configuration(config_data):
    from sprite_export.config import parse_config

    config_data["names"]["max_length"] = 5
    config = parse_config(config_data)
    assert naming.check_identifier("abcde", config, "model") is None
    assert naming.check_identifier("abcdef", config, "model") is not None


# ---- frame names --------------------------------------------------------


def test_frame_name_follows_the_convention():
    assert naming.frame_name("cow", "walk", "sw", 0) == "cow_walk_sw_000"
    assert naming.frame_name("cow", "walk", "se", 12) == "cow_walk_se_012"
    assert naming.frame_name("border-collie", "idle-2", "n", 998) == "border-collie_idle-2_n_998"


def test_frame_name_accepts_the_last_three_digit_index():
    assert naming.frame_name("cow", "walk", "s", 999) == "cow_walk_s_999"


@pytest.mark.parametrize("index", [-1, 1000])
def test_frame_name_rejects_an_index_that_does_not_fit(index):
    with pytest.raises(ExportError) as raised:
        naming.frame_name("cow", "walk", "s", index)
    assert raised.value.code == "naming.index_out_of_range"


def test_frame_count_up_to_the_limit_is_fine(config):
    assert naming.check_frame_count(1, config, "walk") is None
    assert naming.check_frame_count(999, config, "walk") is None


def test_frame_count_over_the_limit_is_an_error(config):
    error = naming.check_frame_count(1000, config, "walk")
    assert isinstance(error, ExportError)
    assert error.code == "naming.too_many_frames"
    assert error.context["animation"] == "walk"
    assert error.context["frames"] == 1000


# ---- atlas and file names -----------------------------------------------


def test_atlas_name_follows_the_convention():
    assert naming.atlas_name("cow", "body", 0) == "cow_body_00"
    assert naming.atlas_name("cow", "shadow", 98) == "cow_shadow_98"


def test_atlas_name_rejects_an_unknown_pass():
    with pytest.raises(ExportError) as raised:
        naming.atlas_name("cow", "layer", 0)
    assert raised.value.code == "naming.unknown_pass"


@pytest.mark.parametrize("number", [-1, 100])
def test_atlas_name_rejects_a_number_that_does_not_fit(number):
    with pytest.raises(ExportError) as raised:
        naming.atlas_name("cow", "body", number)
    assert raised.value.code == "naming.index_out_of_range"


def test_atlas_count_up_to_the_limit_is_fine(config):
    assert naming.check_atlas_count(0, config, "body") is None
    assert naming.check_atlas_count(99, config, "body") is None


def test_atlas_count_over_the_limit_is_an_error_naming_how_many_are_needed(config):
    error = naming.check_atlas_count(100, config, "shadow")
    assert isinstance(error, ExportError)
    assert error.code == "naming.too_many_atlases"
    assert error.context["pass"] == "shadow"
    assert error.context["atlases"] == 100


def test_file_names():
    assert naming.atlas_image_filename("cow", "body", 3) == "cow_body_03.png"
    assert naming.model_json_filename("cow") == "cow.json"


def test_the_passes_are_body_and_shadow():
    assert naming.BODY == "body"
    assert naming.SHADOW == "shadow"
    assert naming.PASSES == ("body", "shadow")


def test_raw_render_names_and_unknown_pass():
    assert naming.raw_filename("cow_idle_s_000", "body") == "cow_idle_s_000_body.png"
    assert naming.raw_filename("cow_idle_s_000", "shadow") == "cow_idle_s_000_shadow.png"
    with pytest.raises(ExportError) as raised:
        naming.raw_filename("cow_idle_s_000", "light")
    assert raised.value.code == "naming.unknown_pass"
