"""The numbers of the player of the game (spec 010b2, T1): its parts and
markers, checked before Blender builds them. RF-5, RF-6, RF-7."""
import importlib
import math
import sys

import pytest

from conftest import TOOL_DIR
from sprite_export import model_measure as mm, player_index

sys.path.insert(0, str(TOOL_DIR / "models"))
layout = importlib.import_module("player.layout")
layers = importlib.import_module("player.layers")


def extremes(parts):
    low, high = [math.inf] * 3, [-math.inf] * 3
    for part in parts:
        for axis in range(3):
            low[axis] = min(low[axis], part.low[axis])
            high[axis] = max(high[axis], part.high[axis])
    return tuple(low), tuple(high)


def test_the_origin_is_the_centre_of_the_base_on_the_floor(config):
    low, high = extremes(layout.PARTS)
    assert mm.origin_offset(low, high) <= config.origin_tolerance_tiles
    assert low[2] == pytest.approx(0.0, abs=1e-6)


def test_the_body_is_two_tiles_from_the_sole_to_the_crown(config):
    low, _ = extremes(layout.PARTS)
    measures = mm.player_layer_measures({k.lower(): v for k, v in layout.MARKERS.items()}, low[2])
    assert measures["height"] == pytest.approx(2.0, abs=1e-6)
    assert measures["heads"] == pytest.approx(7.0, abs=1e-6)
    checks = mm.player_layer_checks(measures, 0.0, {}, {}, config)
    assert all(r.ok for r in checks)


def test_the_crown_is_the_highest_point_of_the_body():
    _, high = extremes(layout.BODY_PARTS)
    assert layout.MARKERS["Crown"][2] == pytest.approx(high[2], abs=1e-6)


def test_the_chin_is_the_bottom_of_the_head():
    head = next(p for p in layout.BODY_PARTS if p.name == "Head")
    assert layout.MARKERS["Chin"][2] == pytest.approx(head.low[2], abs=1e-6)
    assert layout.MARKERS["Crown"][2] == pytest.approx(head.high[2], abs=1e-6)


def test_the_features_are_on_the_front_of_the_head_and_inside_its_height():
    head = next(p for p in layout.BODY_PARTS if p.name == "Head")
    for part in layout.FEATURE_PARTS:
        assert part.center[1] < head.center[1]  # the player looks at -Y
        assert head.low[2] < part.center[2] < head.high[2]
        assert abs(part.center[0]) < head.size[0]


def test_the_features_stick_out_of_the_head_only_a_little():
    head = next(p for p in layout.BODY_PARTS if p.name == "Head")
    for part in layout.FEATURE_PARTS:
        front = part.low[1]
        assert head.low[1] - 0.02 < front  # not far in front of the head
        assert part.center[1] > head.low[1]  # the centre is inside


def test_the_parts_are_the_body_and_the_features_without_repeats():
    names = [p.name for p in layout.PARTS]
    assert len(names) == len(set(names))
    assert {p.name for p in layout.FEATURE_PARTS} == {"EyeL", "EyeR", "Mouth"}
    assert len(layout.BODY_PARTS) == 16


def test_the_body_is_in_grey_with_the_whole_range_of_luminance():
    for part in layout.BODY_PARTS:
        assert part.color[0] == part.color[1] == part.color[2]
    tones = [layout.SKIN_LIGHT, layout.SKIN_DARK]
    assert all(t[0] == t[1] == t[2] for t in tones)
    assert layout.SKIN_LIGHT[0] - layout.SKIN_DARK[0] >= layout.GREY_RANGE_MIN


def test_the_features_keep_their_final_colour_and_no_colour_is_pure():
    for part in layout.FEATURE_PARTS:
        assert part.color in layout.FEATURE_ALT
        for tone in (part.color, layout.FEATURE_ALT[part.color]):
            assert all(0.0 < c < 1.0 for c in tone)
    assert layout.MOUTH[0] > layout.MOUTH[2]  # not a grey


def test_the_collections_and_the_blend_follow_the_manifest_convention():
    assert layout.BODY_COLLECTION == player_index.collection_name("player-body-s1")
    assert layout.FEATURES_COLLECTION == player_index.collection_name("player-features-s1")
    assert layout.BLEND_NAME == "player-s1.blend"
    assert layout.RIG_NAME == "PlayerRig"


# ---- the layers and the pilot ---------------------------------------------


def test_the_layers_come_from_the_real_catalog():
    catalog = layers.load()
    assert len(layers.all_layers(catalog)) == 52
    assert layers.CATALOG.is_file()


def test_the_pilot_has_five_layers_with_only_its_animations():
    catalog = layers.load()
    pilot = layers.pilot_layers(catalog)
    assert [player_index.layer_id(l.model) for l in pilot] == list(layers.PILOT_LAYERS)
    for layer in pilot:
        names = [a.name for a in layer.animations]
        assert set(names) <= set(layers.PILOT_ANIMATIONS)
    by_id = {player_index.layer_id(l.model): l for l in pilot}
    assert [a.name for a in by_id["body-s1"].animations] == ["idle", "walk", "run", "walk-tired", "dig"]
    assert [a.name for a in by_id["tool-hoe"].animations] == ["dig"]


def test_the_pilot_filter_can_be_changed_and_drops_empty_layers():
    catalog = layers.load()
    only_idle = layers.pilot_layers(catalog, animations=("idle",))
    assert [player_index.layer_id(l.model) for l in only_idle] == list(layers.PILOT_LAYERS[:-1])  # the hoe has no idle
    assert layers.pilot_layers(catalog, layers=("body-s2",)) != []
    assert layers.pilot_layers(catalog, layers=()) == []


def test_the_pilot_asks_only_for_what_the_catalog_has():
    catalog = layers.load()
    names = {a.name for a in catalog.animations}
    assert set(layers.PILOT_ANIMATIONS) <= names
    assert set(layers.PILOT_LAYERS) <= {player_index.layer_id(l.model) for l in layers.all_layers(catalog)}
