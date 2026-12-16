"""The 13 gestures of the player as pure numbers (spec 010e, T3; RF-5)."""
import importlib
import importlib.util
import json
import math
import sys

import pytest

from conftest import TOOL_DIR

sys.path.insert(0, str(TOOL_DIR / "models"))
poses = importlib.import_module("player.poses")
CATALOG = TOOL_DIR.parents[1] / "assets" / "data" / "player_catalog.json"
SAMPLES = [i / 48 for i in range(49)]


def _catalog():
    return {a["id"]: a for a in json.loads(CATALOG.read_text())["animations"]}


def _extremes(name):
    return [poses.pose_at(name, u) for u in SAMPLES]


def test_the_gestures_are_the_ones_of_the_catalog_that_are_not_movements():
    movements = {"idle", "walk", "run", "walk-tired", "dig"}
    assert set(poses.GESTURES) == set(_catalog()) - movements
    assert len(poses.GESTURES) == 13
    assert set(poses.KEYS) == set(poses.GESTURES)


def test_the_loops_are_the_ones_of_the_catalog():
    catalog = _catalog()
    for name in poses.GESTURES:
        assert poses.LOOPS.get(name, False) == catalog[name]["loop"], name


def test_the_tool_gestures_are_the_ones_that_use_a_tool_and_are_not_the_dig():
    catalog = _catalog()
    with_tool = {n for n in poses.GESTURES if catalog[n]["tools"]}
    assert set(poses.TOOL_GESTURES) == with_tool


@pytest.mark.parametrize("name", poses.GESTURES)
def test_the_keys_go_from_0_to_1_in_order(name):
    keys = poses.KEYS[name]
    assert keys[0][0] == 0.0 and keys[-1][0] == 1.0
    assert all(a[0] < b[0] for a, b in zip(keys, keys[1:]))


@pytest.mark.parametrize("name", poses.GESTURES)
def test_the_loops_close_and_the_others_start_and_end_on_rest(name):
    first, last = poses.pose_at(name, 0.0), poses.pose_at(name, 1.0)
    if poses.LOOPS.get(name):
        assert first == last
    else:
        assert first == poses.REST and last == poses.REST


@pytest.mark.parametrize("name", poses.GESTURES)
def test_the_hands_stay_within_reach_of_the_body(name):
    for pose in _extremes(name):
        for dy, dz in (pose.left, pose.right):
            assert abs(dy) <= poses.ARM_REACH
            assert poses.HAND_DZ_MIN <= dz <= poses.HAND_DZ_MAX
            assert math.hypot(dy, dz) <= poses.ARM_REACH + 0.05


@pytest.mark.parametrize("name", poses.GESTURES)
def test_the_trunk_the_head_and_the_drop_are_reasonable(name):
    for pose in _extremes(name):
        assert -0.2 <= pose.lean <= poses.LEAN_MAX
        assert abs(pose.head) <= poses.HEAD_MAX and abs(pose.yaw) <= poses.HEAD_MAX
        assert 0.0 <= pose.drop <= poses.DROP_MAX


@pytest.mark.parametrize("name", poses.GESTURES)
def test_the_feet_stay_on_the_ground_except_when_sleeping_or_celebrating(name):
    lifts = [p.lift for p in _extremes(name)]
    lies = [p.lie for p in _extremes(name)]
    if name == "sleep":
        assert all(lie == poses.LIE for lie in lies) and all(x == poses.LYING_LIFT for x in lifts)
    elif name == "celebrate":
        assert max(lifts) > 0 and min(lifts) >= 0 and max(lifts) <= 0.2
        assert all(lie == 0 for lie in lies)
    else:
        assert not any(lifts) and not any(lies)
    assert set(poses.FEET_OFF_GROUND) == {"sleep", "celebrate"}


def test_only_the_sleep_lies_down():
    for name in set(poses.GESTURES) - {"sleep"}:
        assert all(p.lie == 0 for p in _extremes(name))


@pytest.mark.parametrize("name", poses.TOOL_GESTURES)
def test_a_tool_gesture_holds_the_grip_with_the_right_hand_in_its_second_key(name):
    assert poses.KEYS[name][1][1].right == poses.GRIP


def test_the_grip_is_in_front_of_the_chest_within_reach():
    dy, dz = poses.GRIP
    assert dy < 0 and 0.1 < dz < 0.4
    assert math.hypot(dy, dz) <= poses.ARM_REACH


@pytest.mark.parametrize("name", poses.GESTURES)
def test_every_gesture_moves(name):
    assert len({p for p in _extremes(name)}) > 4


def test_the_blend_is_continuous_and_flat_at_the_start_and_end():
    for name in poses.GESTURES:
        a, b = poses.pose_at(name, 0.0), poses.pose_at(name, 0.001)
        assert abs(a.lean - b.lean) < 1e-3 and abs(a.right[1] - b.right[1]) < 1e-3
        values = [poses.pose_at(name, u).right[1] for u in SAMPLES]
        assert max(abs(x - y) for x, y in zip(values, values[1:])) < 0.35, name


def test_the_poses_are_clamped_outside_0_1():
    assert poses.pose_at("sow", -1) == poses.pose_at("sow", 0)
    assert poses.pose_at("sow", 2) == poses.pose_at("sow", 1)


def test_the_trunk_pose_and_the_arm_targets_are_in_the_format_of_the_game_poses():
    trunk = poses.trunk_pose("sleep", 0.0)
    assert set(trunk) == {"root", "body", "head"}
    assert trunk["root"]["rotation"] == (-poses.LIE, 0.0, 0.0)  # on its back
    assert trunk["root"]["location"] == (0.0, poses.LYING_LIFT, 0.0)  # along the local Y of a bone that points up
    assert trunk["body"]["location"][2] == 0.0 and poses.leg_targets("sleep", 0.0)["leg_l"] == (0.0, 0.0, 0.0)
    sow = poses.trunk_pose("sow", 0.25)
    assert sow["body"]["rotation"][0] == pytest.approx(0.40)
    assert sow["body"]["location"][2] == pytest.approx(-0.04)
    assert set(poses.arm_targets("sow", 0.25)) == {"arm_l", "arm_r"}


def test_a_wave_of_strokes_has_the_strokes_it_says():
    # three snips of the shears: the hand opens and closes three times
    # (from the grip on, which is itself a high point)
    values = [poses.pose_at("shear", i / 200).right[1] for i in range(40, 201)]
    peaks = sum(1 for a, b, c in zip(values, values[1:], values[2:]) if b > a and b >= c)
    assert peaks == 3


# ---- the actions of the 18 animations (spec 010e, T4) -------------------------------------------

import re  # noqa: E402

ANIMATIONS = (TOOL_DIR / "models" / "player" / "animations" / "__init__.py").read_text(encoding="utf-8")
CHECKS = (TOOL_DIR / "ci" / "player_checks.py").read_text(encoding="utf-8")
layout = importlib.import_module("player.layout")


def test_the_layout_has_the_18_animations_of_the_catalog_with_their_frames():
    catalog = _catalog()
    assert set(layout.ANIMATION_FRAMES) == set(catalog) and len(catalog) == 18
    for name, spec in catalog.items():
        expected = round(spec["seconds"] * 24)
        assert layout.ANIMATION_FRAMES[name] == (1, expected), name
        assert layout.LOOPS[name] == spec["loop"] and layout.DURATION_SECONDS[name] == spec["seconds"]


def test_every_action_keys_the_root_the_trunk_the_legs_the_arms_and_the_hands():
    assert 'TRUNK_BONES = ("root", "body", "head")' in ANIMATIONS
    assert 'LIMBS = ("leg_l", "leg_r", "arm_l", "arm_r")' in ANIMATIONS
    assert "for hand in HANDS" in ANIMATIONS and "poses.trunk_pose" in ANIMATIONS
    assert "poses.arm_targets" in ANIMATIONS and "poses.leg_targets" in ANIMATIONS and "name in poses.GESTURES" in ANIMATIONS


def test_the_ci_checks_the_ground_and_that_the_sleep_lies_on_its_back():
    assert "floor_checks(rig)" in CHECKS and "sleep_on_its_back" in CHECKS and "_above_ground" in CHECKS
    assert "sleep_above_ground" in CHECKS and "poses.LYING_LIFT" in CHECKS and 'rig.pose.bones["root"].head[2]' in CHECKS
    assert re.search(r"if name == \"sleep\"", CHECKS)


def test_the_root_never_travels_except_to_lie_down_and_a_jump_lifts_the_body_and_the_legs():
    for name in poses.GESTURES:
        for u in SAMPLES:
            root = poses.trunk_pose(name, u)["root"]["location"]
            assert root == (0.0, poses.LYING_LIFT if name == "sleep" else 0.0, 0.0), name
    jump = poses.pose_at("celebrate", 0.45).lift
    assert jump > 0.1
    assert poses.trunk_pose("celebrate", 0.45)["body"]["location"][2] == pytest.approx(jump)
    legs = poses.leg_targets("celebrate", 0.45)
    assert legs["leg_l"] == legs["leg_r"] == (0.0, pytest.approx(jump), 0.0)
    assert poses.leg_targets("sow", 0.5) == {"leg_l": (0.0, 0.0, 0.0), "leg_r": (0.0, 0.0, 0.0)}


def test_every_animation_gives_the_frames_the_catalog_says_once_exported():
    from sprite_export import timing

    for name, spec in _catalog().items():
        start, end = layout.ANIMATION_FRAMES[name]
        assert timing.frame_count(start, end, 24, 12) == round(spec["seconds"] * 12), name


def test_the_manifest_ranges_are_the_ones_of_the_layout_the_actions_are_keyed_for():
    spec = importlib.util.spec_from_file_location("player_manifest_for_layout", TOOL_DIR / "ci" / "player_manifest.py")
    manifest = importlib.util.module_from_spec(spec)
    sys.path.insert(0, str(TOOL_DIR))
    spec.loader.exec_module(manifest)
    for name, item in _catalog().items():
        expected = round(item["seconds"] * manifest.SOURCE_FPS)
        assert layout.ANIMATION_FRAMES[name] == (1, expected), name
