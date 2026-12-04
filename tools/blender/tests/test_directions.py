import pytest

from sprite_export import directions
from sprite_export.errors import ExportError

EIGHT = ("s", "sw", "w", "nw", "n", "ne", "e", "se")
FOUR = ("sw", "nw", "ne", "se")


# ---- directions by model type -------------------------------------------


def test_the_eight_and_four_directions_in_their_fixed_order(config):
    assert directions.directions_for_count(config, 8) == EIGHT
    assert directions.directions_for_count(config, 4) == FOUR


@pytest.mark.parametrize("count", [0, 1, 2, 6, 16, "8", 8.0, True, None])
def test_any_other_count_is_an_error(config, count):
    with pytest.raises(ExportError) as raised:
        directions.directions_for_count(config, count)
    assert raised.value.code == "directions.invalid_count"


@pytest.mark.parametrize("model_type", ["player", "dog", "farm_animal", "neighbor"])
def test_eight_directions_for_the_types_that_need_them(config, model_type):
    assert directions.resolve_directions(config, model_type, 8) == EIGHT


def test_four_directions_for_wildlife(config):
    assert directions.resolve_directions(config, "wildlife", 4) == FOUR


@pytest.mark.parametrize(
    "model_type,count", [("dog", 4), ("wildlife", 8), ("player", 4)]
)
def test_a_count_that_does_not_match_the_type_table_is_an_error(config, model_type, count):
    with pytest.raises(ExportError) as raised:
        directions.resolve_directions(config, model_type, count)
    assert raised.value.code == "directions.mismatch_type"
    assert raised.value.context["type"] == model_type
    assert raised.value.context["directions"] == count


def test_an_unknown_type_is_an_error(config):
    with pytest.raises(ExportError) as raised:
        directions.resolve_directions(config, "dragon", 8)
    assert raised.value.code == "config.unknown_type"


def test_an_invalid_count_is_reported_before_the_type(config):
    with pytest.raises(ExportError) as raised:
        directions.resolve_directions(config, "dragon", 6)
    assert raised.value.code == "directions.invalid_count"


# ---- world angles and yaw ------------------------------------------------


def test_the_default_front_is_minus_y():
    assert directions.DEFAULT_FRONT == "-Y"
    assert directions.FRONTS == ("+X", "-X", "+Y", "-Y")


def test_world_angles_of_the_eight_directions():
    # Counter-clockwise from +X, seen from above. The camera sits at (+1, -1),
    # so "s" (towards the camera) is at -45 degrees.
    assert directions.WORLD_ANGLE == {
        "s": -45,
        "sw": -90,
        "w": -135,
        "nw": 180,
        "n": 135,
        "ne": 90,
        "e": 45,
        "se": 0,
    }


def test_the_four_diagonals_fall_on_the_map_axes():
    assert {d: directions.WORLD_ANGLE[d] for d in FOUR} == {
        "sw": -90,
        "nw": 180,
        "ne": 90,
        "se": 0,
    }


def test_yaw_with_the_default_front_minus_y():
    expected = {
        "s": 45,
        "sw": 0,
        "w": -45,
        "nw": -90,
        "n": -135,
        "ne": 180,
        "e": 135,
        "se": 90,
    }
    for direction, yaw in expected.items():
        assert directions.yaw_degrees(direction, "-Y") == yaw, direction


@pytest.mark.parametrize("front", directions.FRONTS)
@pytest.mark.parametrize("direction", EIGHT)
def test_rotating_the_front_by_the_yaw_makes_it_face_the_direction(direction, front):
    yaw = directions.yaw_degrees(direction, front)
    assert -180 < yaw <= 180
    facing = directions.FRONT_ANGLE[front] + yaw
    assert (facing - directions.WORLD_ANGLE[direction]) % 360 == 0


@pytest.mark.parametrize("front", directions.FRONTS)
def test_a_model_already_facing_a_direction_needs_no_turn(front):
    for direction in EIGHT:
        if directions.WORLD_ANGLE[direction] == directions.FRONT_ANGLE[front]:
            assert directions.yaw_degrees(direction, front) == 0


def test_an_unknown_direction_is_an_error():
    with pytest.raises(ExportError) as raised:
        directions.yaw_degrees("up", "-Y")
    assert raised.value.code == "directions.unknown_direction"


@pytest.mark.parametrize("front", ["Y", "-Z", "+Z", "", "x", None])
def test_an_unknown_front_is_an_error(front):
    with pytest.raises(ExportError) as raised:
        directions.yaw_degrees("s", front)
    assert raised.value.code == "directions.unknown_front"


def test_check_front_returns_an_error_instead_of_raising():
    assert directions.check_front("+X") is None
    error = directions.check_front("-Z")
    assert isinstance(error, ExportError)
    assert error.code == "directions.unknown_front"
