"""The gait of the test player as pure numbers (spec 008b, T8; RF-30): where each
foot goes, how the arms and the trunk move, and how far the planted foot travels
so that it does not slide at the walking and running speeds of the game."""
import importlib
import json
import sys

import pytest

from conftest import TOOL_DIR
from sprite_export import model_measure as mm

sys.path.insert(0, str(TOOL_DIR / "models"))
gait = importlib.import_module("test_player.gait")
layout = importlib.import_module("test_player.layout")
RULES = TOOL_DIR.parents[1] / "assets" / "data" / "controls_rules.json"
FRAMES = {"walk": 24, "run": 16}


def test_the_speeds_are_the_ones_the_player_has_in_the_game():
    rules = json.loads(RULES.read_text())
    assert gait.controls_speeds(RULES) == {
        "walk": rules["walkTilesPerSecond"],
        "run": rules["runTilesPerSecond"],
    }
    assert gait.controls_speeds(RULES) == {"walk": 1.6, "run": 3.5}


def test_the_frames_of_the_gaits_are_the_ones_of_the_layout():
    for name, frames in FRAMES.items():
        start, end = layout.ANIMATION_FRAMES[name]
        assert end + 1 - start == frames


@pytest.mark.parametrize("name", ["walk", "run"])
def test_the_solved_travel_gives_the_speed_of_the_game(config, name):
    speed = gait.controls_speeds(RULES)[name]
    g = gait.build_gaits(RULES, FRAMES)[name]
    cycle = FRAMES[name] / 24 / g.cycles
    for leg, offset in gait.LEG_PHASE.items():
        samples = gait.foot_samples(g, cycle, offset, cycles=2)
        measured = mm.stance_speed(samples, config.quality.stance_height_tiles)
        assert measured == pytest.approx(speed, rel=0.02), leg


def test_the_travel_fits_the_leg_of_the_player():
    """The legs are rigid and swing from the hip: the travel must stay well under
    the length of a leg (about a tile)."""
    for g in gait.build_gaits(RULES, FRAMES).values():
        assert 0.5 < g.travel < 1.2


def test_the_legs_are_half_a_cycle_apart_and_each_arm_goes_against_its_leg():
    assert gait.LEG_PHASE == {"leg_l": 0.0, "leg_r": 0.5}
    gaits = gait.build_gaits(RULES, FRAMES)
    g = gaits["walk"]
    for u in (0.1, 0.3, 0.6, 0.85):
        legs = gait.leg_targets("walk", u, gaits)
        arms = gait.arm_targets("walk", u, gaits)
        assert legs["leg_r"][:2] == pytest.approx(
            gait.foot_offset(u + 0.5, g.travel, g.duty, g.lift)
        )
        for side in "lr":
            assert arms[f"arm_{side}"][0] == pytest.approx(-g.arm_ratio * legs[f"leg_{side}"][0])
            assert arms[f"arm_{side}"][0] * legs[f"leg_{side}"][0] <= 1e-12


def test_a_foot_never_goes_below_the_floor():
    for g in gait.build_gaits(RULES, FRAMES).values():
        for i in range(200):
            assert gait.foot_offset(i / 200, g.travel, g.duty, g.lift)[1] >= 0


def test_the_idle_keeps_legs_and_arms_still():
    gaits = gait.build_gaits(RULES, FRAMES)
    for u in (0.0, 0.4, 0.9):
        assert all(t == (0.0, 0.0, 0.0) for t in gait.leg_targets("idle", u, gaits).values())
        assert all(t == (0.0, 0.0) for t in gait.arm_targets("idle", u, gaits).values())


@pytest.mark.parametrize("animation", ["idle", "walk", "run"])
def test_every_animation_closes_its_loop(animation):
    gaits = gait.build_gaits(RULES, FRAMES)
    first, last = gait.pose(animation, 0.0, gaits), gait.pose(animation, 1.0, gaits)
    assert first.keys() == last.keys() == {"body", "head"}
    for bone in first:
        for key in ("location", "rotation"):
            assert first[bone][key] == pytest.approx(last[bone][key], abs=1e-9), (bone, key)
    for targets in (gait.leg_targets, gait.arm_targets):
        a, b = targets(animation, 0.0, gaits), targets(animation, 1.0, gaits)
        for bone in a:
            assert a[bone] == pytest.approx(b[bone], abs=1e-9), bone


def test_running_leans_forward_more_than_walking():
    gaits = gait.build_gaits(RULES, FRAMES)
    walk = gait.pose("walk", 0.0, gaits)["body"]["rotation"][0]
    run = gait.pose("run", 0.0, gaits)["body"]["rotation"][0]
    assert 0 < walk < run < 0.3


def test_the_body_goes_down_as_much_as_the_hip_when_the_feet_land():
    gaits = gait.build_gaits(RULES, FRAMES)
    for name, g in gaits.items():
        assert g.bob == pytest.approx(gait.hip_drop(g.travel))
        assert 0.0 < g.bob < 0.2
        landing = gait.pose(name, 0.0, gaits)["body"]["location"][2]
        passing = gait.pose(name, 0.25, gaits)["body"]["location"][2]
        assert landing == pytest.approx(-g.bob) and passing == pytest.approx(0.0, abs=1e-9)


def test_the_leg_length_is_the_one_of_the_model():
    leg = next(bone for bone in layout.BONES if bone.name == "leg_l")
    assert leg.head[2] - leg.tail[2] == pytest.approx(gait.LEG_LENGTH, abs=0.05)


def test_the_ci_measures_the_feet_the_gait_declares():
    from conftest import TOOL_DIR as tool

    text = (tool / "ci" / "model_checks.py").read_text(encoding="utf-8")
    assert 'getattr(gait, "LEGS", DOG_LEGS)' in text
    assert gait.LEGS == ("leg_l", "leg_r")


def test_the_ci_samples_two_loops_so_that_a_whole_planting_is_seen():
    """With one step cycle per loop a foot is planted from the very start: no
    planting is whole in a single loop (CI of 8 dec, walk_stride 0)."""
    from conftest import TOOL_DIR as tool

    text = (tool / "ci" / "model_checks.py").read_text(encoding="utf-8")
    assert "range(2 * length * steps + 1)" in text and "frame % length" in text
