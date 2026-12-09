"""The numbers of the border collie (spec 007b, T11): its marker points and
its parts, checked here before Blender builds them. RF-1, RF-3, RF-8, RF-9."""
import importlib
import math
import sys

import pytest

from conftest import TOOL_DIR
from sprite_export import model_measure as mm

sys.path.insert(0, str(TOOL_DIR / "models"))
layout = importlib.import_module("border_collie.layout")


def extremes():
    low, high = [math.inf] * 3, [-math.inf] * 3
    for part in layout.PARTS:
        for axis in range(3):
            low[axis] = min(low[axis], part.low[axis])
            high[axis] = max(high[axis], part.high[axis])
    return tuple(low), tuple(high)


def test_the_markers_have_the_fixed_names():
    assert set(layout.MARKERS) == {"Withers", "Chest", "Rump", "Nape", "Nose", "Elbow"}


def test_the_origin_is_the_centre_of_the_base_on_the_floor(config):
    low, high = extremes()
    assert mm.origin_offset(low, high) <= config.origin_tolerance_tiles


def test_the_measures_are_inside_the_agreed_ranges(config):
    measures = mm.dog_measures({k.lower(): v for k, v in layout.MARKERS.items()}, extremes()[0][2])
    assert all(r.ok for r in mm.dog_checks(measures, 0.0, config)), measures


def test_the_nominal_values_are_the_ones_of_the_spec():
    measures = mm.dog_measures({k.lower(): v for k, v in layout.MARKERS.items()}, 0.0)
    assert measures["height"] == pytest.approx(0.6, abs=0.01)
    assert measures["head_ratio"] == pytest.approx(0.35, abs=0.01)
    assert measures["leg_ratio"] == pytest.approx(0.55, abs=0.01)


def test_the_dog_looks_at_minus_y_and_is_symmetric_in_x():
    markers = layout.MARKERS
    assert markers["Nose"][1] < markers["Withers"][1] < markers["Rump"][1]
    for name in ("Withers", "Chest", "Rump", "Nape", "Nose"):
        assert markers[name][0] == 0


def test_every_part_has_a_name_a_kind_and_a_colour_without_pure_black_or_white():
    names = [part.name for part in layout.PARTS]
    assert len(names) == len(set(names))
    for part in layout.PARTS:
        assert part.kind in ("ellipsoid", "cylinder")
        assert all(0.02 <= channel <= 0.98 for channel in part.color), part.name


def test_the_four_legs_touch_the_floor():
    legs = [p for p in layout.PARTS if p.name.startswith("Leg")]
    assert len(legs) == 4
    for leg in legs:
        assert leg.low[2] == pytest.approx(0.0, abs=1e-9)


def test_every_part_belongs_to_exactly_one_bone_and_the_bones_form_a_tree():
    owned = [name for bone in layout.BONES for name in bone.parts]
    assert sorted(owned) == sorted(part.name for part in layout.PARTS)
    names = [bone.name for bone in layout.BONES]
    assert names[0] == "root" and len(set(names)) == len(names)
    for bone in layout.BONES[1:]:
        assert bone.parent in names[: names.index(bone.name)], bone.name


def test_the_legs_are_bones_from_the_hip_to_the_floor_that_hang_from_the_root():
    legs = {bone.name: bone for bone in layout.BONES if bone.name.startswith("leg_")}
    assert set(legs) == {"leg_fl", "leg_fr", "leg_bl", "leg_br"}
    for bone in legs.values():
        assert bone.parent == "root"
        assert bone.tail[2] == pytest.approx(0.0, abs=1e-9)
        assert bone.head[:2] == bone.tail[:2] and bone.head[2] > bone.tail[2]


def test_the_head_and_the_tail_follow_the_body_and_the_markers_follow_their_bones():
    parents = {bone.name: bone.parent for bone in layout.BONES}
    assert parents["body"] == "root" and parents["head"] == "body" and parents["tail"] == "body"
    assert set(layout.MARKER_BONES) == set(layout.MARKERS)
    assert set(layout.MARKER_BONES.values()) <= set(parents)


# ---- fur and coat (T13; RF-3, RF-5, RF-6, RF-7) --------------------------------------------


def test_the_fur_covers_parts_that_exist_with_distinct_fixed_seeds():
    parts = {part.name for part in layout.PARTS}
    assert layout.FUR, "the dog needs fur"
    assert {spec.part for spec in layout.FUR} <= parts
    seeds = [spec.seed for spec in layout.FUR]
    assert len(set(seeds)) == len(seeds)
    assert len({spec.part for spec in layout.FUR}) == len(layout.FUR)


def test_the_fur_is_dense_enough_to_hide_the_surface_and_short_enough_to_keep_the_shape():
    for spec in layout.FUR:
        assert spec.count > 0 and spec.children >= 0
        assert 0.01 <= spec.length <= 0.08, spec.part  # tiles: 1.5 to 12 px
        assert len(spec.align) == 3


def test_the_total_number_of_strands_stays_within_the_budget_of_the_render():
    strands = sum(spec.count * (1 + spec.children) for spec in layout.FUR)
    assert strands <= 60000


def test_every_coat_colour_has_a_natural_alternative_without_pure_black_or_white():
    for part in layout.PARTS:
        alternative = layout.COAT_ALT[part.color]
        assert all(0.02 <= c <= 0.9 for c in alternative), part.name
        assert alternative != part.color


def test_the_legs_start_inside_the_trunk_so_that_no_hip_shows_when_a_leg_swings():
    torso = next(p for p in layout.PARTS if p.name == "Torso")
    for leg in (p for p in layout.PARTS if p.name.startswith("Leg")):
        assert torso.low[2] < leg.high[2] < torso.high[2], leg.name  # the top hides in the body
        assert leg.high[2] >= 0.45, leg.name


def test_the_coat_is_light_enough_for_the_blocks_to_show_texture():
    def luminance(c):
        return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]

    assert luminance(layout.BLACK) >= 0.06 and luminance(layout.COAT_ALT[layout.BLACK]) >= 0.11
    assert luminance(layout.WHITE) >= 0.7
