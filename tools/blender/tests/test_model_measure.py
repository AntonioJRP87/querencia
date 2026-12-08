"""Measurements of a generated model, from its marker points (spec 007b, T11;
RF-1, RF-3, RF-8, RF-9). The Blender script only reads the points; the
arithmetic and the verdicts are here, where pytest can reach them."""
import math

import pytest

from sprite_export import model_measure as mm

POINTS = {
    "withers": (0.0, -0.2, 0.6),
    "chest": (0.0, -0.3, 0.4),
    "rump": (0.0, 0.3, 0.4),
    "nape": (0.0, -0.35, 0.62),
    "nose": (0.0, -0.5, 0.52),
    "elbow": (0.07, -0.15, 0.33),
}


def test_the_height_is_the_withers_above_the_floor():
    assert mm.dog_measures(POINTS, floor_z=0.0)["height"] == pytest.approx(0.6)
    assert mm.dog_measures(POINTS, floor_z=0.1)["height"] == pytest.approx(0.5)


def test_the_head_ratio_is_the_head_over_the_trunk_in_three_dimensions():
    measures = mm.dog_measures(POINTS, floor_z=0.0)
    head = math.dist(POINTS["nape"], POINTS["nose"])
    trunk = math.dist(POINTS["chest"], POINTS["rump"])
    assert measures["head_ratio"] == pytest.approx(head / trunk)


def test_the_leg_ratio_is_the_elbow_over_the_withers_height():
    assert mm.dog_measures(POINTS, floor_z=0.0)["leg_ratio"] == pytest.approx(0.33 / 0.6)


def test_a_zero_length_trunk_or_height_is_reported():
    flat = dict(POINTS, rump=POINTS["chest"])
    with pytest.raises(ValueError, match="tronco"):
        mm.dog_measures(flat, floor_z=0.0)
    low = dict(POINTS, withers=(0.0, -0.2, 0.0))
    with pytest.raises(ValueError, match="altura"):
        mm.dog_measures(low, floor_z=0.0)


def test_the_origin_offset_is_the_worst_of_the_centre_and_the_floor():
    assert mm.origin_offset((-1, -2, 0), (1, 2, 1)) == 0
    assert mm.origin_offset((-1, -2, 0), (1.5, 2, 1)) == pytest.approx(0.25)
    assert mm.origin_offset((-1, -2, 0.3), (1, 2, 1)) == pytest.approx(0.3)
    assert mm.origin_offset((-1, -2.2, 0), (1, 2, 1)) == pytest.approx(0.1)


def names(results):
    return {r.name: r for r in results}


def test_a_good_dog_passes_every_check(config):
    measures = {"height": 0.6, "head_ratio": 0.35, "leg_ratio": 0.55}
    results = names(mm.dog_checks(measures, 0.0, config))
    assert set(results) == {"dog_height", "dog_head_ratio", "dog_leg_ratio", "origin_offset"}
    assert all(r.ok for r in results.values())


@pytest.mark.parametrize(
    "measures,offset,failing",
    [
        ({"height": 0.75, "head_ratio": 0.35, "leg_ratio": 0.55}, 0.0, "dog_height"),
        ({"height": 0.6, "head_ratio": 0.45, "leg_ratio": 0.55}, 0.0, "dog_head_ratio"),
        ({"height": 0.6, "head_ratio": 0.35, "leg_ratio": 0.4}, 0.0, "dog_leg_ratio"),
        ({"height": 0.6, "head_ratio": 0.35, "leg_ratio": 0.55}, 0.02, "origin_offset"),
    ],
)
def test_each_measure_fails_on_its_own(config, measures, offset, failing):
    results = mm.dog_checks(measures, offset, config)
    assert [r.name for r in results if not r.ok] == [failing]


def test_the_origin_tolerance_comes_from_the_configuration(config_data):
    from sprite_export.config import parse_config

    config_data["quality"]["origin_tolerance_tiles"] = 0.05
    config = parse_config(config_data)
    measures = {"height": 0.6, "head_ratio": 0.35, "leg_ratio": 0.55}
    assert all(r.ok for r in mm.dog_checks(measures, 0.04, config))


def test_a_geometry_hash_ignores_noise_below_a_micro_tile_and_sees_real_changes():
    base = {"Body": [(0.0, 0.0, 0.0), (1.0, 2.0, 3.0)]}
    same = {"Body": [(0.0, 0.0, 0.0), (1.0, 2.0, 3.0 + 1e-9)]}
    moved = {"Body": [(0.0, 0.0, 0.0), (1.0, 2.0, 3.01)]}
    renamed = {"Other": base["Body"]}
    assert mm.geometry_hash(base) == mm.geometry_hash(same)
    assert mm.geometry_hash(base) != mm.geometry_hash(moved)
    assert mm.geometry_hash(base) != mm.geometry_hash(renamed)
    assert mm.geometry_hash({"A": [(0, 0, 0)], "B": [(1, 1, 1)]}) == mm.geometry_hash(
        {"B": [(1, 1, 1)], "A": [(0, 0, 0)]}
    )
