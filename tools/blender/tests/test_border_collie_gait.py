"""The gait of the border collie, as pure numbers (spec 007b, T12; RF-12,
RF-13, RF-15): where each foot goes, how the body moves and how far the planted
foot travels so that it does not slide at the speeds of the game."""
import importlib
import json
import math
import sys

import pytest

from conftest import TOOL_DIR
from sprite_export import model_measure as mm

sys.path.insert(0, str(TOOL_DIR / "models"))
gait = importlib.import_module("border_collie.gait")
layout = importlib.import_module("border_collie.layout")
RULES = TOOL_DIR.parents[1] / "assets" / "data" / "controls_rules.json"


def test_the_speeds_come_from_the_rules_of_the_game():
    # The dog walks like the player and runs at the speed it goes back to the
    # player at (spec 008, RF-14): not at the running speed of the player.
    rules = json.loads(RULES.read_text())
    assert gait.controls_speeds(RULES) == {
        "walk": rules["walkTilesPerSecond"],
        "run": rules["dogTilesPerSecond"],
    }


def test_the_speeds_of_the_game_are_the_ones_of_spec_008():
    assert gait.controls_speeds(RULES) == {"walk": 1.6, "run": 4}


def test_the_run_does_not_follow_the_running_speed_of_the_player(tmp_path):
    rules = tmp_path / "controls_rules.json"
    rules.write_text(json.dumps({
        "walkTilesPerSecond": 1.6, "runTilesPerSecond": 3.5, "dogTilesPerSecond": 4,
    }))
    assert gait.controls_speeds(rules)["run"] == 4


def test_a_planted_foot_goes_backwards_and_a_swinging_foot_goes_forward_lifted():
    start = gait.foot_offset(0.0, travel=0.6, duty=0.5, lift=0.1)
    middle = gait.foot_offset(0.25, 0.6, 0.5, 0.1)
    stance_end = gait.foot_offset(0.4999, 0.6, 0.5, 0.1)
    swing_middle = gait.foot_offset(0.75, 0.6, 0.5, 0.1)
    assert start == (-0.3, 0.0) and middle == (0.0, 0.0)
    assert stance_end[0] == pytest.approx(0.3, abs=1e-3) and stance_end[1] == 0.0
    assert swing_middle[0] == pytest.approx(0.0, abs=1e-9) and swing_middle[1] == pytest.approx(0.1)
    assert gait.foot_offset(1.0, 0.6, 0.5, 0.1) == start  # the phase wraps


def test_a_foot_never_goes_below_the_floor():
    for gait_name in ("walk", "run"):
        g = gait.build_gaits(RULES, {"walk": 19, "run": 16})[gait_name]
        for i in range(200):
            assert gait.foot_offset(i / 200, g.travel, g.duty, g.lift)[1] >= 0


def test_diagonal_legs_move_together():
    assert gait.LEG_PHASE["leg_fl"] == gait.LEG_PHASE["leg_br"] == 0.0
    assert gait.LEG_PHASE["leg_fr"] == gait.LEG_PHASE["leg_bl"] == 0.5


@pytest.mark.parametrize("name,frames", [("walk", 19), ("run", 16)])
def test_the_solved_travel_gives_the_speed_of_the_game(config, name, frames):
    speed = json.loads(RULES.read_text())[{"walk": "walkTilesPerSecond", "run": "dogTilesPerSecond"}[name]]
    g = gait.build_gaits(RULES, {"walk": 19, "run": 16})[name]
    cycle = frames / 24 / g.cycles
    for leg, offset in gait.LEG_PHASE.items():
        samples = gait.foot_samples(g, cycle, offset, cycles=2)
        measured = mm.stance_speed(samples, config.quality.stance_height_tiles)
        assert measured == pytest.approx(speed, rel=0.02), leg


def test_the_travel_fits_a_dog_of_this_size():
    gaits = gait.build_gaits(RULES, {"walk": 19, "run": 16})
    for g in gaits.values():
        assert 0.3 < g.travel < 0.9


@pytest.mark.parametrize("animation", ["idle", "walk", "run"])
def test_every_animation_closes_its_loop(animation):
    gaits = gait.build_gaits(RULES, {"walk": 19, "run": 16})
    first = gait.pose(animation, 0.0, gaits)
    last = gait.pose(animation, 1.0, gaits)
    assert first.keys() == last.keys()
    for bone in first:
        for key in ("location", "rotation"):
            assert first[bone][key] == pytest.approx(last[bone][key], abs=1e-9), (bone, key)


def test_the_idle_starts_at_the_rest_pose_so_that_the_markers_are_measured_there():
    pose = gait.pose("idle", 0.0, gait.build_gaits(RULES, {"walk": 19, "run": 16}))
    for bone, channels in pose.items():
        assert channels["location"] == (0, 0, 0) and channels["rotation"] == (0, 0, 0), bone


def test_every_pose_names_the_same_bones_and_the_legs_come_apart_from_the_trunk_ones():
    gaits = gait.build_gaits(RULES, {"walk": 19, "run": 16})
    names = {animation: set(gait.pose(animation, 0.3, gaits)) for animation in ("idle", "walk", "run")}
    assert names["idle"] == names["walk"] == names["run"] == {"body", "head", "tail"}
    legs = gait.leg_targets("walk", 0.3, gaits)
    assert set(legs) == {"leg_fl", "leg_fr", "leg_bl", "leg_br"}
    assert gait.leg_targets("idle", 0.3, gaits) == {leg: (0.0, 0.0, 0.0) for leg in legs}


def test_the_body_bobs_twice_per_cycle_and_the_gait_moves_more_when_running():
    gaits = gait.build_gaits(RULES, {"walk": 19, "run": 16})
    assert gaits["run"].bob > gaits["walk"].bob
    assert gaits["run"].duty < gaits["walk"].duty  # a runner is less time on the ground
    z = [gait.pose("run", i / 64, gaits)["body"]["location"][2] for i in range(64)]
    peaks = sum(1 for i in range(64) if z[i] > z[i - 1] and z[i] >= z[(i + 1) % 64])
    assert peaks == 2 * gaits["run"].cycles


def test_the_durations_and_ranges_are_those_of_the_manifest():
    manifest = json.loads((TOOL_DIR / "models" / "border-collie.json").read_text())
    for animation in manifest["animations"]:
        assert layout.ANIMATION_FRAMES[animation["name"]] == (animation["start"], animation["end"])
    assert layout.DURATION_SECONDS == {"idle": 2.0, "walk": 0.8, "run": 0.67}
    assert math.isclose(layout.ANIMATION_FRAMES["idle"][1] / 24, 2.0)


def test_the_feet_travel_less_than_the_half_of_a_leg_so_that_the_legs_swing_from_the_hip():
    gaits = gait.build_gaits(RULES, {"walk": 19, "run": 16})
    leg = max(p.high[2] for p in layout.PARTS if p.name.startswith("Leg"))
    for g in gaits.values():
        assert g.travel / 2 < 0.7 * leg  # the angle at each end stays under 45 degrees
