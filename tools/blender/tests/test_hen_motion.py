"""The skeleton and the movement of the hen as pure numbers (spec 007b, T16;
RF-12, RF-13, RF-14): bones, durations, closed loops, feet and the peck."""
import importlib
import math
import sys

import pytest

from conftest import TOOL_DIR

sys.path.insert(0, str(TOOL_DIR / "models"))
layout = importlib.import_module("hen.layout")
motion = importlib.import_module("hen.motion")

BONES_MOVED = ("body", "head", "tail", "wing_l", "wing_r")


def test_every_part_follows_exactly_one_bone_and_the_root_follows_none():
    followed = [name for bone in layout.BONES for name in bone.parts]
    assert sorted(followed) == sorted(part.name for part in layout.PARTS)
    assert layout.BONES[0].name == "root" and layout.BONES[0].parent is None
    assert layout.BONES[0].parts == ()
    names = {bone.name for bone in layout.BONES}
    assert all(bone.parent in names for bone in layout.BONES[1:])


def test_every_marker_follows_a_bone_of_the_skeleton():
    names = {bone.name for bone in layout.BONES}
    assert set(layout.MARKER_BONES) == set(layout.MARKERS)
    assert set(layout.MARKER_BONES.values()) <= names


def test_the_durations_match_the_manifest_frames_at_24_fps():
    for name, (start, end) in layout.ANIMATION_FRAMES.items():
        frames = end - start + 1
        assert abs(frames - layout.DURATION_SECONDS[name] * 24) <= 1
    assert layout.DURATION_SECONDS == {"idle": 2.0, "walk": 0.8, "eat": 1.0}


@pytest.mark.parametrize("name", ["idle", "walk", "eat"])
def test_the_loop_closes_and_the_root_never_moves(name):
    first, last = motion.pose(name, 0.0), motion.pose(name, 1.0)
    assert first.keys() == last.keys()
    assert set(first) == set(BONES_MOVED)
    for bone in first:
        for key in ("location", "rotation"):
            assert first[bone][key] == pytest.approx(last[bone][key], abs=1e-9)
    for leg, target in motion.leg_targets(name, 0.0).items():
        assert target == pytest.approx(motion.leg_targets(name, 1.0)[leg], abs=1e-9)


def test_the_feet_stay_planted_while_idling_and_eating():
    for name in ("idle", "eat"):
        for u in (0.0, 0.3, 0.7):
            assert motion.leg_targets(name, u) == {"leg_l": (0.0, 0.0, 1.0), "leg_r": (0.0, 0.0, 1.0)}


def test_in_the_walk_the_legs_alternate_and_a_lifted_foot_is_always_a_swinging_one():
    seen_lift = False
    for i in range(41):
        u = i / 40
        left, right = motion.leg_targets("walk", u)["leg_l"], motion.leg_targets("walk", u)["leg_r"]
        for _dy, dz, planted in (left, right):
            if dz > 1e-6:
                seen_lift = True
                assert planted == 0.0
        assert left[2] == 1.0 or right[2] == 1.0  # one foot is always on the floor
    assert seen_lift
    assert motion.leg_targets("walk", 0.1)["leg_l"][0] != motion.leg_targets("walk", 0.1)["leg_r"][0]


def test_the_planted_foot_goes_backwards_and_the_travel_is_small():
    travel = motion.WALK_TRAVEL
    ys = [motion.leg_targets("walk", i / 200)["leg_l"][0] for i in range(200)]
    assert max(ys) - min(ys) == pytest.approx(travel, rel=0.05)
    assert 0.03 <= travel <= 0.12


def test_the_beak_touches_the_ground_when_pecking_and_is_up_otherwise():
    eat = [motion.beak_height("eat", i / 96) for i in range(97)]
    idle = [motion.beak_height("idle", i / 96) for i in range(97)]
    assert min(eat) <= 0.04
    assert max(eat) >= 0.25  # it lifts the head between pecks
    assert min(idle) >= 0.38
    assert min(motion.beak_height("walk", i / 96) for i in range(97)) >= 0.38


def test_the_hen_pecks_twice_per_loop():
    heights = [motion.beak_height("eat", i / 240) for i in range(240)]
    minima = [
        i for i in range(240)
        if heights[i] < heights[i - 1] and heights[i] <= heights[(i + 1) % 240] and heights[i] < 0.06
    ]
    assert len(minima) == 2


def test_the_head_bobs_forward_and_back_while_walking():
    ys = [motion.pose("walk", i / 40)["head"]["location"][1] for i in range(41)]
    assert max(ys) - min(ys) >= 0.02


def test_the_implied_speed_of_the_walk_is_recorded():
    speed = motion.implied_walk_speed()
    assert speed == pytest.approx(motion.WALK_TRAVEL / (motion.WALK_DUTY * 0.8 / motion.WALK_CYCLES), rel=1e-6)
    assert math.isfinite(speed) and speed > 0
