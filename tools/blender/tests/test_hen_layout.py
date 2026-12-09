"""The numbers of the hen (spec 007b, T15): its marker points and its parts, checked
before Blender builds them. RF-2, RF-4, RF-9."""
import importlib
import json
import math
import sys

import pytest

from conftest import TOOL_DIR
from sprite_export import model_measure as mm

sys.path.insert(0, str(TOOL_DIR / "models"))
layout = importlib.import_module("hen.layout")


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


def test_the_height_with_the_crest_is_25_percent_of_the_player(config):
    low, high = extremes()
    measures = mm.hen_measures({"crest": layout.MARKERS["Crest"]}, low[2])
    assert measures["height"] == pytest.approx(0.5, abs=0.01)
    assert all(r.ok for r in mm.hen_checks(measures, 0.0, config))


def test_the_crest_is_the_highest_point_of_the_model():
    _, high = extremes()
    assert layout.MARKERS["Crest"][2] == pytest.approx(high[2], abs=1e-6)


def test_the_hen_looks_at_minus_y_with_the_beak_in_front_and_is_symmetric_in_x():
    markers = layout.MARKERS
    assert markers["Beak"][1] < markers["Crest"][1]
    assert markers["Crest"][0] == markers["Beak"][0] == 0
    low, high = extremes()
    assert markers["Beak"][1] == pytest.approx(low[1], abs=0.03)
    for part in layout.PARTS:
        if part.name.endswith("L"):
            twin = next(p for p in layout.PARTS if p.name == part.name[:-1] + "R")
            assert twin.center[0] == pytest.approx(-part.center[0])


def test_the_parts_have_a_name_a_kind_and_natural_colours():
    names = [part.name for part in layout.PARTS]
    assert len(names) == len(set(names))
    expected = {"Body", "Neck", "Head", "Crest", "Beak", "Wattle", "WingL", "WingR", "LegL", "LegR", "Tail"}
    assert expected <= set(names)
    for part in layout.PARTS:
        assert part.kind in ("ellipsoid", "cylinder")
        assert all(0.02 <= c <= 0.9 for c in part.color), part.name
        assert layout.COAT_ALT[part.color] != part.color


def test_the_legs_touch_the_floor_and_reach_into_the_body():
    body = next(p for p in layout.PARTS if p.name == "Body")
    for leg in (p for p in layout.PARTS if p.name.startswith("Leg")):
        assert leg.low[2] == pytest.approx(0.0, abs=1e-9)
        assert body.low[2] < leg.high[2] < body.high[2]


def test_the_body_is_one_natural_colour_and_the_crest_and_the_beak_have_their_own():
    colours = {p.name: p.color for p in layout.PARTS}
    assert colours["Body"] == colours["Neck"] == colours["Head"] == colours["Tail"]
    assert colours["Crest"] != colours["Body"] and colours["Beak"] != colours["Body"]


def test_the_manifest_names_the_collection_and_the_rig_of_the_build():
    manifest = json.loads((TOOL_DIR / "models" / "hen.json").read_text())
    assert manifest["source"]["collection"] == layout.COLLECTION_NAME
    assert manifest["armature"] == layout.RIG_NAME


# ---- plumage and feathers (spec 007b, T17; RF-3, RF-5, RF-7) ----------------------------


def test_every_colour_of_the_plumage_is_within_the_hue_tolerance_of_the_base(config):
    colours = [part.color for part in layout.PARTS if part.color == layout.PLUMAGE]
    colours += [layout.COAT_ALT[layout.PLUMAGE]]
    assert colours and mm.plumage_hue_check(colours, layout.PLUMAGE, config).ok


def test_the_crest_the_beak_and_the_legs_keep_their_own_colours():
    own = {part.name: part.color for part in layout.PARTS if part.color != layout.PLUMAGE}
    assert {"Crest", "Wattle", "Beak", "LegL", "LegR"} <= set(own)
    assert own["Crest"] == layout.RED and own["Beak"] == layout.BEAK and own["LegL"] == layout.LEG


def test_no_colour_of_the_hen_is_a_pure_black_or_white():
    for colour in [part.color for part in layout.PARTS] + list(layout.COAT_ALT.values()):
        assert all(0.01 < c < 0.99 for c in colour)


def test_the_feathers_have_fixed_distinct_seeds_on_parts_that_exist_and_overlap():
    parts = {part.name for part in layout.PARTS}
    assert layout.FUR and {spec.part for spec in layout.FUR} <= parts
    seeds = [spec.seed for spec in layout.FUR]
    assert len(set(seeds)) == len(seeds)
    assert len({spec.part for spec in layout.FUR}) == len(layout.FUR)
    assert not ({spec.part for spec in layout.FUR} & {"Crest", "Beak", "Wattle", "LegL", "LegR"})


def test_the_feathers_lie_towards_the_tail_and_are_short_next_to_the_hen():
    for spec in layout.FUR:
        assert 0.02 <= spec.length <= 0.10
        assert spec.align[1] > 0  # + Y is towards the tail
        assert spec.count > 0 and spec.children >= 0


def test_the_feather_count_keeps_the_render_cost_below_the_dog():
    strands = sum(spec.count * (1 + spec.children) for spec in layout.FUR)
    assert 3000 <= strands <= 12000
