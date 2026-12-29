"""The checks of the outfits over the body (spec 010f, T5): the arithmetic of
the scene checks and the cases of the render box. The parts that need Blender
(ci/player_checks.py, ci/box_checks.py) run in the CI of the PR."""
import importlib
import importlib.util
import math
import sys

import pytest

from conftest import TOOL_DIR
from sprite_export import model_measure as mm, player_index

sys.path.insert(0, str(TOOL_DIR / "models"))
layout = importlib.import_module("player.layout")
layers = importlib.import_module("player.layers")


def load_ci(name):
    spec = importlib.util.spec_from_file_location(name, TOOL_DIR / "ci" / f"{name}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


box_cases = load_ci("box_cases")

BOX = lambda lx, ly, lz, hx, hy, hz: ((lx, ly, lz), (hx, hy, hz))  # noqa: E731
TORSO = BOX(-0.2, -0.1, 1.1, 0.2, 0.1, 1.6)
PELVIS = BOX(-0.18, -0.1, 0.9, 0.18, 0.1, 1.15)


def boxes_of(outfit):
    return [(p.low, p.high) for p in outfit.parts]


# ---- the arithmetic -------------------------------------------------------------------------

def test_box_of_points():
    assert mm.box_of([(1, 2, 3), (-1, 5, 0)]) == ((-1, 2, 0), (1, 5, 3))


def test_a_piece_that_wraps_the_torso_and_the_hips_covers_them():
    result = mm.outfit_coverage_check("outfit_x", TORSO, PELVIS, [BOX(-0.22, -0.12, 1.08, 0.22, 0.12, 1.62), BOX(-0.2, -0.12, 0.88, 0.2, 0.12, 1.17)])
    assert result.ok and result.name == "outfit_x_coverage" and result.value == 2 and not result.details


def test_naked_hips_or_torso_are_a_failure_that_says_which():
    only_torso = mm.outfit_coverage_check("o", TORSO, PELVIS, [BOX(-0.22, -0.12, 1.08, 0.22, 0.12, 1.62)])
    assert not only_torso.ok and only_torso.value == 1 and "la cadera" in only_torso.details[0]
    nothing = mm.outfit_coverage_check("o", TORSO, PELVIS, [])
    assert not nothing.ok and nothing.value == 0 and "el torso y la cadera" in nothing.details[0]


def test_a_piece_narrower_than_the_part_or_too_short_does_not_cover_it():
    narrow = BOX(-0.1, -0.12, 1.08, 0.1, 0.12, 1.62)
    short = BOX(-0.22, -0.12, 1.4, 0.22, 0.12, 1.62)  # a third of the torso
    assert not mm.outfit_coverage_check("o", TORSO, PELVIS, [narrow, short]).ok
    just = BOX(-0.2, -0.1, 1.1, 0.2, 0.1, 1.5)  # 80 % of the height, the limit
    assert mm.outfit_coverage_check("o", TORSO, PELVIS, [just, BOX(-0.2, -0.1, 0.9, 0.2, 0.1, 1.15)]).ok


def test_the_height_with_the_outfit_must_stay_within_five_percent(config):
    body = BOX(-0.2, -0.1, 0.0, 0.2, 0.1, 2.0)
    assert mm.outfit_height_check("o", body, [BOX(-0.2, -0.1, 0.0, 0.2, 0.1, 2.04)], config).ok
    tall = mm.outfit_height_check("o", body, [BOX(-0.2, -0.1, 0.0, 0.2, 0.1, 2.2)], config)
    assert not tall.ok and tall.name == "o_height" and tall.value == pytest.approx(2.2)
    assert not mm.outfit_height_check("o", body, [BOX(-0.2, -0.1, -0.3, 0.2, 0.1, 1.0)], config).ok


def test_the_floor_check_compares_with_the_body_under_the_cloth():
    # the rigid foot of the body dips by itself when the leg swings: the cloth may do the same
    assert mm.outfit_floor_check("o", -0.039, 0.02, body_lowest=-0.039).ok
    assert mm.outfit_floor_check("o", -0.058, 0.02, body_lowest=-0.039).ok  # 0.019 more
    worse = mm.outfit_floor_check("o", -0.07, 0.02, body_lowest=-0.039)
    assert not worse.ok and worse.value == pytest.approx(-0.031) and "0.031 más que el cuerpo" in worse.details[0]


def test_the_floor_check_allows_the_tolerance_and_rejects_nan():
    assert mm.outfit_floor_check("o", -0.01, 0.02).ok
    low = mm.outfit_floor_check("o", -0.05, 0.02)
    assert not low.ok and low.name == "o_above_ground" and "más que el cuerpo" in low.details[0]
    assert not mm.outfit_floor_check("o", math.inf, 0.02).ok and not mm.outfit_floor_check("o", math.nan, 0.02).ok


# ---- the same checks over the real numbers of the 12 outfits --------------------------------

@pytest.mark.parametrize("silhouette", tuple(layout.SILHOUETTES))
@pytest.mark.parametrize("outfit_id", tuple(layout.OUTFIT_MODULES))
def test_every_outfit_covers_the_trunk_and_keeps_the_height(outfit_id, silhouette, config):
    body = layout.body_of(silhouette)
    parts = {p.name: p for p in body.body_parts}
    outfit = layout.outfit_of(outfit_id, silhouette)
    boxes = boxes_of(outfit)
    name = f"outfit_{outfit_id}"
    assert mm.outfit_coverage_check(name, (parts["Torso"].low, parts["Torso"].high), (parts["Pelvis"].low, parts["Pelvis"].high), boxes).ok
    figure = mm.box_of([c for p in body.body_parts for c in (p.low, p.high)])
    assert mm.outfit_height_check(name, figure, boxes, config).ok
    assert mm.outfit_floor_check(name, min(b[0][2] for b in boxes), 1e-6).ok


# ---- the cases of the render box -------------------------------------------------------------

def test_the_box_cases_keep_the_old_ones_and_add_the_loose_clothes_on_both_silhouettes():
    cases = dict(box_cases.CASES)
    for old in box_cases.BASE_CASES:
        assert box_cases.CASES[box_cases.BASE_CASES.index(old)] == old
    for outfit in ("winter", "rain", "woodland", "apron"):
        for silhouette in ("s1", "s2"):
            assert set(cases[f"outfit-{outfit}-{silhouette}"]) == {"walk", "run", "sleep", "celebrate"}
    assert len(box_cases.CASES) == len(box_cases.BASE_CASES) + 8 + 6 + 7


def test_the_box_cases_add_the_long_hair_on_both_silhouettes():
    cases = dict(box_cases.CASES)
    for hair in ("long", "ponytail", "braid"):
        for silhouette in ("s1", "s2"):
            assert set(cases[f"hair-{hair}-{silhouette}"]) == {"walk", "run", "sleep", "celebrate"}


def test_every_case_is_a_layer_and_animations_of_the_catalog():
    catalog = layers.load()
    known = {player_index.layer_id(l.model) for l in layers.all_layers(catalog)}
    animations = {a.name for a in catalog.animations}
    for layer, names in box_cases.CASES:
        assert layer in known, layer
        assert set(names) <= animations
    assert set(box_cases.DIRECTIONS) <= {"s", "ne", "w"}


def test_the_script_uses_the_table():
    text = (TOOL_DIR / "ci" / "box_checks.py").read_text()
    assert "from box_cases import CASES, DIRECTIONS" in text
    assert "\nCASES = [" not in text


def test_the_spill_is_measured_on_a_whole_frame():
    """With the border render the outside of the box is empty: the spill would be 0 by
    construction (reviewer of 010f)."""
    text = (TOOL_DIR / "ci" / "box_checks.py").read_text()
    loop = text.split("for layer, animations in CASES:")[1]
    assert 'data["render_box"] = False' in loop.split("load_and_validate")[0]


def test_the_box_cases_add_each_tool_in_the_gesture_that_uses_it():
    catalog = layers.load()
    uses = {}
    for animation in catalog.animations:
        for tool_id in animation.tools:
            uses.setdefault(tool_id, set()).add(animation.name)
    cases = dict(box_cases.CASES)
    for tool_id in uses:
        assert set(cases[f"tool-{tool_id}"]) <= uses[tool_id], tool_id


def test_the_scene_checks_measure_the_grip_of_every_tool():
    text = (TOOL_DIR / "ci" / "player_checks.py").read_text()
    assert "results.extend(tool_checks(rig))" in text and "GRIP_TOLERANCE = 0.03" in text
