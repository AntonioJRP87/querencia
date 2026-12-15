"""The movement of the player of the game as pure numbers (spec 010b2, T2; RF-5,
RF-20): the planted foot goes at the speed of the game, the loops close, the
frames are the ones of the catalog."""
import importlib
import json
import sys

import pytest

from conftest import TOOL_DIR
from sprite_export import model_measure as mm

sys.path.insert(0, str(TOOL_DIR / "models"))
gait = importlib.import_module("player.gait")
layout = importlib.import_module("player.layout")
RULES = TOOL_DIR.parents[1] / "assets" / "data" / "controls_rules.json"
CATALOG = TOOL_DIR.parents[1] / "assets" / "data" / "player_catalog.json"
FRAMES = {n: layout.ANIMATION_FRAMES[n][1] - layout.ANIMATION_FRAMES[n][0] + 1 for n in gait.GAITS}


def test_the_speeds_are_the_ones_the_player_has_in_the_game():
    rules = json.loads(RULES.read_text())
    assert gait.controls_speeds(RULES) == {
        "walk": rules["walkTilesPerSecond"],
        "run": rules["runTilesPerSecond"],
        "walk-tired": rules["walkTiredTilesPerSecond"],
    }
    assert gait.controls_speeds(RULES) == {"walk": 1.6, "run": 3.5, "walk-tired": 0.96}


def test_the_speed_rules_are_the_ones_the_ci_checks():
    assert gait.SPEED_RULES == mm.PLAYER_STRIDE_RULES


def test_the_frames_follow_the_catalog():
    catalog = {a["id"]: a for a in json.loads(CATALOG.read_text())["animations"]}
    for name, (start, end) in layout.ANIMATION_FRAMES.items():
        spec = catalog[name]
        expected = round(spec["seconds"] * 24) + (0 if spec["loop"] else 1)
        assert (start, end) == (1, expected), name
        assert layout.LOOPS[name] == spec["loop"]
        assert layout.DURATION_SECONDS[name] == spec["seconds"]


@pytest.mark.parametrize("name", gait.GAITS)
def test_the_solved_travel_gives_the_speed_of_the_game(config, name):
    speed = gait.controls_speeds(RULES)[name]
    g = gait.build_gaits(RULES, FRAMES)[name]
    cycle = FRAMES[name] / 24 / g.cycles
    for leg, offset in gait.LEG_PHASE.items():
        samples = gait.foot_samples(g, cycle, offset, cycles=2)
        measured = mm.stance_speed(samples, config.quality.stance_height_tiles)
        assert measured == pytest.approx(speed, rel=0.02), leg


def test_the_travel_fits_the_leg_of_the_player():
    for g in gait.build_gaits(RULES, FRAMES).values():
        assert 0.5 < g.travel < 1.2


def test_the_legs_are_half_a_cycle_apart_and_each_arm_goes_against_its_leg():
    gaits = gait.build_gaits(RULES, FRAMES)
    for name in gait.GAITS:
        g = gaits[name]
        for u in (0.1, 0.3, 0.6, 0.85):
            legs = gait.leg_targets(name, u, gaits)
            arms = gait.arm_targets(name, u, gaits)
            assert legs["leg_r"][:2] == pytest.approx(gait.foot_offset(u + 0.5, g.travel, g.duty, g.lift))
            for side in "lr":
                assert arms[f"arm_{side}"][0] == pytest.approx(-g.arm_ratio * legs[f"leg_{side}"][0])


def test_a_foot_never_goes_below_the_floor():
    for g in gait.build_gaits(RULES, FRAMES).values():
        for i in range(200):
            assert gait.foot_offset(i / 200, g.travel, g.duty, g.lift)[1] >= 0


@pytest.mark.parametrize("animation", ["idle", "dig"])
def test_the_still_animations_keep_the_legs_where_they_are(animation):
    gaits = gait.build_gaits(RULES, FRAMES)
    for u in (0.0, 0.4, 0.9):
        assert all(t == (0.0, 0.0, 0.0) for t in gait.leg_targets(animation, u, gaits).values())


def test_the_idle_keeps_the_arms_still():
    gaits = gait.build_gaits(RULES, FRAMES)
    for u in (0.0, 0.4, 0.9):
        assert all(t == (0.0, 0.0) for t in gait.arm_targets("idle", u, gaits).values())


@pytest.mark.parametrize("animation", ["idle", "walk", "run", "walk-tired"])
def test_every_loop_closes(animation):
    gaits = gait.build_gaits(RULES, FRAMES)
    first, last = gait.pose(animation, 0.0, gaits), gait.pose(animation, 1.0, gaits)
    for bone in first:
        for key in ("location", "rotation"):
            assert first[bone][key] == pytest.approx(last[bone][key], abs=1e-9), (bone, key)
    for targets in (gait.leg_targets, gait.arm_targets):
        a, b = targets(animation, 0.0, gaits), targets(animation, 1.0, gaits)
        for bone in a:
            assert a[bone] == pytest.approx(b[bone], abs=1e-9), bone


def test_the_dig_starts_and_ends_at_rest():
    gaits = gait.build_gaits(RULES, FRAMES)
    for u in (0.0, 1.0):
        assert gait.dig_stroke(u) == pytest.approx(0.0, abs=1e-9)
        body = gait.pose("dig", u, gaits)["body"]
        assert body["rotation"] == pytest.approx((0.0, 0.0, 0.0), abs=1e-9)
        assert all(t == pytest.approx((0.0, 0.0), abs=1e-9) for t in gait.arm_targets("dig", u, gaits).values())


def test_the_dig_raises_the_tool_then_strikes_forward():
    gaits = gait.build_gaits(RULES, FRAMES)
    assert gait.dig_stroke(gait.DIG_RAISE) == pytest.approx(-1.0)
    assert gait.dig_stroke(gait.DIG_STRIKE) == pytest.approx(1.0)
    raised = gait.arm_targets("dig", gait.DIG_RAISE, gaits)["arm_r"]
    blow = gait.arm_targets("dig", gait.DIG_STRIKE, gaits)["arm_r"]
    assert raised[0] > 0 and raised[1] > 0  # back and up
    assert blow[0] < 0  # forward
    lean = lambda u: gait.pose("dig", u, gaits)["body"]["rotation"][0]
    assert lean(gait.DIG_STRIKE) > 0.3 > 0 > lean(gait.DIG_RAISE)


def test_the_dig_stroke_is_continuous():
    values = [gait.dig_stroke(i / 500) for i in range(501)]
    assert max(abs(a - b) for a, b in zip(values, values[1:])) < 0.05


def test_running_leans_forward_more_than_walking():
    gaits = gait.build_gaits(RULES, FRAMES)
    rot = lambda n: gait.pose(n, 0.0, gaits)["body"]["rotation"][0]
    assert 0 < rot("walk") < rot("run") < 0.3
    assert rot("walk-tired") > rot("walk")


def test_the_body_goes_down_as_much_as_the_hip_when_the_feet_land():
    gaits = gait.build_gaits(RULES, FRAMES)
    for name, g in gaits.items():
        assert g.bob == pytest.approx(gait.hip_drop(g.travel))
        assert 0.0 < g.bob < 0.2
        assert gait.pose(name, 0.0, gaits)["body"]["location"][2] == pytest.approx(-g.bob)
        assert gait.pose(name, 0.25, gaits)["body"]["location"][2] == pytest.approx(0.0, abs=1e-9)


def test_the_leg_length_is_the_one_of_the_model():
    leg = next(bone for bone in layout.BONES if bone.name == "leg_l")
    assert leg.head[2] - leg.tail[2] == pytest.approx(gait.LEG_LENGTH, abs=0.05)


def test_the_bones_hold_every_part_once_and_the_hands_hang_from_the_arms():
    held = [name for bone in layout.BONES for name in bone.parts]
    assert sorted(held) == sorted(p.name for p in layout.PARTS)
    by_name = {b.name: b for b in layout.BONES}
    assert by_name["hand_r"].parent == "arm_r" and by_name["hand_l"].parent == "arm_l"
    assert layout.MARKER_BONES == {"Crown": "head", "Chin": "head"}
    assert set(layout.MARKER_BONES) == set(layout.MARKERS)


def test_the_ci_checks_the_animations_of_the_layout_and_the_feet_of_the_gait():
    text = (TOOL_DIR / "ci" / "player_checks.py").read_text(encoding="utf-8")
    assert "layout.ANIMATION_FRAMES" in text and "gait.LEGS" in text
    assert "range(2 * length * steps + 1)" in text and "frame % length" in text
    assert "player_stride_targets" in text


def test_the_build_makes_the_rig_and_the_actions():
    text = (TOOL_DIR / "models" / "player" / "build.py").read_text(encoding="utf-8")
    assert "rig.make_armature" in text and "animations.build_actions" in text
    assert "rig.attach_markers" in text and "rig.skin_parts" in text


# ---- the gait on each silhouette (spec 010e, T2) ------------------------------------------------


@pytest.mark.parametrize("silhouette", ["s1", "s2"])
def test_the_gait_of_a_silhouette_rests_on_the_same_legs_and_arms(silhouette):
    """The stride is solved from the leg length and the swing of the arms from
    their length: both are the same in every silhouette, so the tables of the
    gait (and the speed of the planted foot) do not depend on it."""
    shape = layout.body_of(silhouette)
    bones = {b.name: b for b in shape.bones}
    base = {b.name: b for b in layout.body_of("s1").bones}
    for name in ("leg_l", "leg_r", "arm_l", "arm_r", "hand_l", "hand_r"):
        assert bones[name].head[2] == pytest.approx(base[name].head[2], abs=1e-9)
        assert bones[name].tail[2] == pytest.approx(base[name].tail[2], abs=1e-9)
    assert abs(bones["leg_l"].head[0]) <= abs(base["leg_l"].head[0])  # the feet are not further apart


@pytest.mark.parametrize("silhouette", ["s1", "s2"])
def test_the_arms_swing_in_front_and_behind_without_going_into_the_body(silhouette):
    """The arms move in the plane of Y and Z; if they hang outside the torso and the
    pelvis they never cross the body at any swing of the gait."""
    shape = layout.body_of(silhouette)
    part = {p.name: p for p in shape.body_parts}
    torso, pelvis = part["Torso"], part["Pelvis"]
    for side in ("L", "R"):
        for name, radius in (("UpperArm" + side, part["UpperArm" + side].size[0]), ("Forearm" + side, part["Forearm" + side].size[0])):
            inner = abs(part[name].center[0]) - radius
            assert inner >= torso.size[0] - 1e-6, (silhouette, name)
        assert abs(part["Hand" + side].center[0]) - part["Hand" + side].size[0] >= pelvis.size[0] - 0.03


@pytest.mark.parametrize("silhouette", ["s1", "s2"])
def test_the_legs_do_not_touch_each_other_in_either_silhouette(silhouette):
    part = {p.name: p for p in layout.body_of(silhouette).body_parts}
    gap = 2 * (abs(part["ThighL"].center[0]) - part["ThighL"].size[0])
    assert gap > 0.0
