"""The numbers of the test player (spec 008b, T7): its markers and parts, checked
before Blender builds them. RF-30."""
import importlib
import math
import sys

import pytest

from conftest import TOOL_DIR
from sprite_export import model_measure as mm

sys.path.insert(0, str(TOOL_DIR / "models"))
layout = importlib.import_module("test_player.layout")


def extremes():
    low, high = [math.inf] * 3, [-math.inf] * 3
    for part in layout.PARTS:
        for axis in range(3):
            low[axis] = min(low[axis], part.low[axis])
            high[axis] = max(high[axis], part.high[axis])
    return tuple(low), tuple(high)


def test_the_origin_is_the_centre_of_the_base_on_the_floor(config):
    low, high = extremes()
    assert mm.origin_offset(low, high) <= config.origin_tolerance_tiles


def test_it_is_two_tiles_high_to_the_crown(config):
    low, high = extremes()
    measures = mm.player_measures({"crown": layout.MARKERS["Crown"]}, low[2])
    assert measures["height"] == pytest.approx(2.0, abs=0.01)
    assert all(r.ok for r in mm.player_checks(measures, 0.0, config))


def test_the_crown_is_the_highest_point_of_the_model():
    _, high = extremes()
    assert layout.MARKERS["Crown"][2] == pytest.approx(high[2], abs=1e-6)


def test_it_looks_at_minus_y_and_is_symmetric_in_x():
    markers = layout.MARKERS
    assert markers["Face"][1] < markers["Crown"][1]
    assert markers["Face"][0] == markers["Crown"][0] == 0
    low, high = extremes()
    assert abs(low[0] + high[0]) < 1e-6
    for part in layout.PARTS:
        if part.name.endswith("L"):
            twin = next(p for p in layout.PARTS if p.name == part.name[:-1] + "R")
            assert twin.center[0] == pytest.approx(-part.center[0])
            assert twin.center[1:] == pytest.approx(part.center[1:])


def test_the_parts_have_a_name_a_kind_and_natural_colours():
    names = [part.name for part in layout.PARTS]
    assert len(names) == len(set(names))
    expected = {
        "Pelvis", "Torso", "Neck", "Head", "Hair", "EyeL", "EyeR", "Nose",
        "UpperArmL", "ForearmL", "HandL", "UpperArmR", "ForearmR", "HandR",
        "ThighL", "ShinL", "FootL", "ThighR", "ShinR", "FootR",
    }
    assert expected <= set(names)
    for part in layout.PARTS:
        assert part.kind in ("ellipsoid", "cylinder")
        assert all(s > 0 for s in part.size)
        assert all(0.0 < c < 1.0 for c in part.color), part.name  # never pure black or white
        assert part.color in layout.COAT_ALT, part.name


def test_the_limbs_hang_in_one_piece_without_gaps():
    """Each limb piece touches or overlaps the next one: a gap would show as a cut."""
    part = {p.name: p for p in layout.PARTS}
    for side in "LR":
        for upper, lower in (
            ("Pelvis", f"Thigh{side}"),
            (f"Thigh{side}", f"Shin{side}"),
            (f"Shin{side}", f"Foot{side}"),
            ("Torso", f"UpperArm{side}"),
            (f"UpperArm{side}", f"Forearm{side}"),
            (f"Forearm{side}", f"Hand{side}"),
        ):
            a, b = part[upper], part[lower]
            assert a.low[2] <= b.high[2] + 1e-6 and b.low[2] <= a.high[2] + 1e-6, (upper, lower)
            assert abs(a.center[0] - b.center[0]) <= a.size[0] + b.size[0], (upper, lower)


def test_the_marker_names_are_the_ones_the_ci_reads():
    assert set(layout.MARKERS) == {"Crown", "Face"}


# ---- skeleton and animations (T8) -----------------------------------------------------------


def test_every_part_follows_exactly_one_bone():
    owned = [name for bone in layout.BONES for name in bone.parts]
    assert sorted(owned) == sorted(p.name for p in layout.PARTS)


def test_the_bones_have_a_root_and_parents_that_exist():
    names = [bone.name for bone in layout.BONES]
    assert names[0] == "root" and layout.BONES[0].parent is None
    assert len(names) == len(set(names))
    for bone in layout.BONES[1:]:
        assert bone.parent in names[: names.index(bone.name)]
    assert {"body", "head", "arm_l", "arm_r", "leg_l", "leg_r"} <= set(names)


def test_the_legs_hang_from_the_hip_to_the_floor_and_the_arms_from_the_shoulder():
    bones = {bone.name: bone for bone in layout.BONES}
    for side in "lr":
        leg, arm = bones[f"leg_{side}"], bones[f"arm_{side}"]
        assert leg.parent == "root" and leg.tail[2] == pytest.approx(0.0, abs=1e-9)
        assert 0.9 < leg.head[2] < 1.1
        assert arm.parent == "body" and arm.head[2] > arm.tail[2] > 0.8
        assert leg.head[0] == leg.tail[0] and arm.head[0] == arm.tail[0]  # vertical, in the plane of the limb


def test_the_markers_follow_bones_that_exist():
    assert set(layout.MARKER_BONES) == set(layout.MARKERS)
    assert set(layout.MARKER_BONES.values()) <= {bone.name for bone in layout.BONES}


def test_the_animations_last_what_the_game_needs():
    assert layout.ANIMATION_FRAMES == {"idle": (1, 24), "walk": (1, 24), "run": (1, 16)}
    for name, seconds in layout.DURATION_SECONDS.items():
        start, end = layout.ANIMATION_FRAMES[name]
        assert (end + 1 - start) / 24 == pytest.approx(seconds, abs=1 / 24)


def test_cloth_and_skin_get_a_coarse_grain_and_a_relief_because_the_denoiser_flattens_a_fine_one():
    """CI of 10 dec: with the fine grain of the animals 59 % of the blocks of the
    player were flat (limit 15 %), and 47 % with a soft coarser grain; the cloth has no hair to give it texture."""
    anatomy = (TOOL_DIR / "models" / "test_player" / "anatomy.py").read_text(encoding="utf-8")
    materials = (TOOL_DIR / "models" / "common" / "materials.py").read_text(encoding="utf-8")
    assert "grain_scale=GRAIN_SCALE" in anatomy and "bump=RELIEF" in anatomy
    assert "GRAIN_SCALE = 24.0" in anatomy and "PATCH_CONTRAST = 0.3" in anatomy and "RELIEF = 0.5" in anatomy
    assert "patch_contrast=PATCH_CONTRAST" in anatomy and "patch_contrast" in materials
    assert "ShaderNodeBump" in materials and 'shader.inputs["Normal"]' in materials
    assert "grain_scale=GRAIN_SCALE" not in (TOOL_DIR / "models" / "hen" / "anatomy.py").read_text(encoding="utf-8")
