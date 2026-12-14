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

    config_data["tolerances"]["origin_tiles"] = 0.05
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


# ---- animation checks (T12; RF-12, RF-13, RF-15) -----------------------------------------


def line(speed, start=0.0, end=1.0, step=0.01, height=0.0):
    """A foot that moves at ``speed`` along Y between two times, on the ground."""
    samples, t = [], start
    while t <= end + 1e-9:
        samples.append((t, speed * (t - start), height))
        t += step
    return samples


def test_the_stance_speed_is_the_travel_over_the_time_on_the_ground():
    swing = [(0.0, 0.0, 0.1), (0.1, 0.0, 0.1)]
    stance = [(0.2 + 0.1 * i, 0.3 * i, 0.0) for i in range(5)]
    tail = [(0.7, 1.2, 0.1), (0.8, 1.2, 0.1)]
    assert mm.stance_speed(swing + stance + tail, ground=0.02) == pytest.approx(3.0)


def test_the_stance_speed_takes_the_first_run_that_does_not_touch_the_ends():
    edge = [(0.0, 0.0, 0.0), (0.1, 0.5, 0.0), (0.2, 1.0, 0.1)]
    inner = [(0.3, 1.0, 0.0), (0.4, 1.2, 0.0), (0.5, 1.4, 0.0), (0.6, 1.4, 0.1), (0.7, 1.4, 0.1)]
    assert mm.stance_speed(edge + inner, ground=0.02) == pytest.approx(2.0)


def test_a_foot_slightly_above_the_ground_still_counts_as_planted():
    samples = [(0.0, 0.0, 0.1)] + [(0.1 * i, 0.2 * i, 0.019) for i in range(1, 4)] + [(0.4, 0.6, 0.1)]
    assert mm.stance_speed(samples, ground=0.02) == pytest.approx(2.0)


def test_without_a_complete_stance_there_is_no_speed():
    with pytest.raises(ValueError, match="apoyo"):
        mm.stance_speed(line(1.0, height=0.5), ground=0.02)
    with pytest.raises(ValueError, match="apoyo"):
        mm.stance_speed(line(1.0), ground=0.02)  # always planted: touches both ends


def test_a_stride_check_passes_inside_the_tolerance_and_names_the_worst_leg():
    ok = mm.stride_check("walk", {"leg_fl": 2.8, "leg_fr": 3.2}, target=3.0, tolerance=0.1)
    assert ok.ok and ok.name == "walk_stride"
    bad = mm.stride_check("walk", {"leg_fl": 3.0, "leg_fr": 3.5}, target=3.0, tolerance=0.1)
    assert not bad.ok and bad.value == 3.5 and bad.limit == pytest.approx(3.3)
    assert "leg_fr" in bad.details[0]
    slow = mm.stride_check("run", {"leg_fl": 4.0}, target=5.0, tolerance=0.1)
    assert not slow.ok and slow.limit == pytest.approx(4.5)


def test_a_duration_must_be_within_the_frames_of_tolerance(config):
    assert mm.duration_check("walk", frames=19, seconds=0.8, fps=24, tolerance=1).ok
    assert mm.duration_check("walk", frames=20, seconds=0.8, fps=24, tolerance=1).ok
    bad = mm.duration_check("walk", frames=21, seconds=0.8, fps=24, tolerance=1)
    assert not bad.ok and bad.name == "walk_duration" and "21" in bad.details[0]


def test_a_loop_is_closed_when_the_last_pose_equals_the_first():
    first = [(0.0, 0.0, 0.0), (0.1, 0.2, 0.3)]
    assert mm.loop_closed_check("idle", first, [(0.0, 0.0, 0.0), (0.1, 0.2, 0.305)], 0.01).ok
    bad = mm.loop_closed_check("idle", first, [(0.0, 0.0, 0.0), (0.1, 0.2, 0.4)], 0.01)
    assert not bad.ok and bad.name == "idle_loop_closed" and bad.value == pytest.approx(0.1)
    with pytest.raises(ValueError, match="puntos"):
        mm.loop_closed_check("idle", first, first[:1], 0.01)


# ---- signatures of materials and fur (T13; RF-3) -------------------------------------------


def test_a_signature_is_stable_and_sees_any_change_in_a_value_or_a_name():
    base = {"Torso_mat": [["noise", 28.0, 7], ["bsdf", 0.8]], "Neck_mat": [["bsdf", 0.5]]}
    same = {"Neck_mat": [["bsdf", 0.5]], "Torso_mat": [["noise", 28.0 + 1e-9, 7], ["bsdf", 0.8]]}
    changed = {"Torso_mat": [["noise", 30.0, 7], ["bsdf", 0.8]], "Neck_mat": [["bsdf", 0.5]]}
    renamed = {"Torso_mat2": base["Torso_mat"], "Neck_mat": base["Neck_mat"]}
    assert mm.signature_hash(base) == mm.signature_hash(same)
    assert mm.signature_hash(base) != mm.signature_hash(changed)
    assert mm.signature_hash(base) != mm.signature_hash(renamed)
    assert mm.signature_hash({}) == mm.signature_hash({})


# ---- the hen and the choice of checks by type (T15; RF-9) ---------------------------------


def test_the_height_of_the_hen_is_its_crest_above_the_floor():
    assert mm.hen_measures({"crest": (0.0, -0.1, 0.5)}, floor_z=0.0)["height"] == pytest.approx(0.5)
    assert mm.hen_measures({"crest": (0.0, -0.1, 0.5)}, floor_z=0.1)["height"] == pytest.approx(0.4)
    with pytest.raises(ValueError, match="altura"):
        mm.hen_measures({"crest": (0.0, -0.1, 0.0)}, floor_z=0.0)


def test_the_hen_checks_are_its_height_and_its_origin(config):
    results = mm.hen_checks({"height": 0.5}, 0.0, config)
    assert [r.name for r in results] == ["hen_height", "origin_offset"]
    assert all(r.ok for r in results)
    assert [r.name for r in mm.hen_checks({"height": 0.7}, 0.0, config) if not r.ok] == ["hen_height"]
    assert [r.name for r in mm.hen_checks({"height": 0.5}, 0.05, config) if not r.ok] == ["origin_offset"]


def test_the_shape_checks_follow_the_type_of_the_model(config):
    dog = {k.lower(): v for k, v in POINTS.items()}
    names = {r.name for r in mm.shape_checks("dog", dog, (-0.1, -0.5, 0.0), (0.1, 0.5, 0.7), config)}
    assert names == {"dog_height", "dog_head_ratio", "dog_leg_ratio", "origin_offset"}
    hen = {"crest": (0.0, -0.1, 0.5)}
    names = {r.name for r in mm.shape_checks("farm_animal", hen, (-0.1, -0.2, 0.0), (0.1, 0.2, 0.5), config)}
    assert names == {"hen_height", "origin_offset"}
    with pytest.raises(ValueError, match="tipo"):
        mm.shape_checks("bird", {}, (0, 0, 0), (1, 1, 1), config)


# ---- the test player (spec 008b, T7; RF-30) ------------------------------------------------


def test_the_player_height_is_from_the_floor_to_the_crown():
    assert mm.player_measures({"crown": (0.0, 0.0, 2.0)}, floor_z=0.0)["height"] == pytest.approx(2.0)
    assert mm.player_measures({"crown": (0.0, 0.0, 2.0)}, floor_z=0.1)["height"] == pytest.approx(1.9)
    with pytest.raises(ValueError, match="altura"):
        mm.player_measures({"crown": (0.0, 0.0, 0.0)}, floor_z=0.0)


def test_the_player_checks_are_its_height_and_its_origin(config):
    results = mm.player_checks({"height": 2.0}, 0.0, config)
    assert [r.name for r in results] == ["player_height", "origin_offset"]
    assert all(r.ok for r in results)
    assert [r.name for r in mm.player_checks({"height": 1.5}, 0.0, config) if not r.ok] == ["player_height"]
    assert [r.name for r in mm.player_checks({"height": 2.0}, 0.05, config) if not r.ok] == ["origin_offset"]


def test_the_shape_checks_know_the_player(config):
    names = {
        r.name
        for r in mm.shape_checks("player", {"crown": (0.0, 0.0, 2.0)}, (-0.3, -0.2, 0.0), (0.3, 0.2, 2.0), config)
    }
    assert names == {"player_height", "origin_offset"}


# ---- hue of the plumage (spec 007b, T17; RF-7) -------------------------------------------


def test_the_hue_of_a_colour_is_in_degrees():
    assert mm.hue_degrees((1.0, 0.0, 0.0)) == pytest.approx(0.0)
    assert mm.hue_degrees((0.0, 1.0, 0.0)) == pytest.approx(120.0)
    assert mm.hue_degrees((0.0, 0.0, 1.0)) == pytest.approx(240.0)
    assert mm.hue_degrees((0.28, 0.10, 0.04)) == pytest.approx(15.0)


def test_a_grey_has_no_hue_and_is_refused():
    with pytest.raises(ValueError, match="gris"):
        mm.hue_degrees((0.3, 0.3, 0.3))


def test_the_hue_distance_goes_around_the_circle():
    assert mm.hue_distance(359.0, 1.0) == pytest.approx(2.0)
    assert mm.hue_distance(10.0, 20.0) == pytest.approx(10.0)


def test_the_plumage_hue_check_passes_inside_the_tolerance(config):
    base = (0.28, 0.10, 0.04)
    result = mm.plumage_hue_check([base, (0.20, 0.07, 0.03)], base, config)
    assert result.ok and result.name == "plumage_hue"
    assert result.limit == config.quality.plumage_hue_degrees
    assert result.value < 1.0


def test_the_plumage_hue_check_fails_with_the_worst_colour(config):
    base = (0.28, 0.10, 0.04)
    result = mm.plumage_hue_check([base, (0.25, 0.20, 0.04)], base, config)
    assert not result.ok
    assert result.value == pytest.approx(mm.hue_distance(15.0, mm.hue_degrees((0.25, 0.20, 0.04))))
    assert result.details


def test_the_plumage_hue_check_needs_colours(config):
    with pytest.raises(ValueError, match="colores"):
        mm.plumage_hue_check([], (0.28, 0.10, 0.04), config)


def test_a_grey_skin_with_the_whole_range_passes():
    result = mm.grey_check([(0.9, 0.9, 0.9), (0.03, 0.03, 0.03), (0.5, 0.5, 0.5)], 0.8)
    assert result.ok and result.value == pytest.approx(0.87)


def test_a_skin_that_is_not_grey_fails():
    result = mm.grey_check([(0.9, 0.9, 0.9), (0.03, 0.03, 0.2)], 0.8)
    assert not result.ok and "no son grises" in result.details[0]


def test_a_skin_with_a_short_range_fails():
    result = mm.grey_check([(0.6, 0.6, 0.6), (0.3, 0.3, 0.3)], 0.8)
    assert not result.ok and "luminancia" in result.details[0]


def test_a_skin_without_tones_fails():
    assert not mm.grey_check([], 0.8).ok
