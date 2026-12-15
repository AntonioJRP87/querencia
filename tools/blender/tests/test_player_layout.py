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


def test_the_pilot_has_seven_layers_with_only_its_animations():
    catalog = layers.load()
    pilot = layers.pilot_layers(catalog)
    assert sorted(player_index.layer_id(l.model) for l in pilot) == sorted(layers.PILOT_LAYERS)
    for layer in pilot:
        names = [a.name for a in layer.animations]
        assert set(names) <= set(layers.PILOT_ANIMATIONS)
    by_id = {player_index.layer_id(l.model): l for l in pilot}
    for body in ("body-s1", "body-s2"):
        assert [a.name for a in by_id[body].animations] == ["idle", "walk", "run", "walk-tired", "dig"]
    assert [a.name for a in by_id["tool-hoe"].animations] == ["dig"]


def test_the_pilot_filter_can_be_changed_and_drops_empty_layers():
    catalog = layers.load()
    only_idle = layers.pilot_layers(catalog, animations=("idle",))
    assert sorted(player_index.layer_id(l.model) for l in only_idle) == sorted(set(layers.PILOT_LAYERS) - {"tool-hoe"})  # the hoe has no idle
    assert layers.pilot_layers(catalog, layers=("body-s2",)) != []
    assert layers.pilot_layers(catalog, layers=()) == []


def test_the_pilot_asks_only_for_what_the_catalog_has():
    catalog = layers.load()
    names = {a.name for a in catalog.animations}
    assert set(layers.PILOT_ANIMATIONS) <= names
    assert set(layers.PILOT_LAYERS) <= {player_index.layer_id(l.model) for l in layers.all_layers(catalog)}


# ---- the layers over the body (T3) ----------------------------------------------------------

def _extremes(parts):
    return extremes(parts)


def test_the_outfit_wraps_the_body_without_going_under_the_floor():
    low, high = _extremes(layout.OUTFIT_PARTS)
    assert low[2] >= -1e-9
    body_low, body_high = _extremes(layout.BODY_PARTS)
    assert high[2] <= body_high[2]
    assert all(abs(a - b) < 0.1 for a, b in zip(low[:2], body_low[:2]))


def test_every_outfit_piece_is_thicker_than_the_body_part_it_covers():
    body = {p.name: p for p in layout.BODY_PARTS}
    cover = {"ShirtTorso": "Torso", "ShirtSleeveL": "UpperArmL", "TrousersPelvis": "Pelvis", "BootR": "FootR"}
    pieces = {p.name: p for p in layout.OUTFIT_PARTS}
    for piece, part in cover.items():
        assert all(a > b for a, b in zip(pieces[piece].size, body[part].size))


def test_the_layers_keep_their_final_colours_and_the_hair_is_grey():
    for part in layout.OUTFIT_PARTS + layout.HOE_PARTS:
        assert part.color in layout.CLOTH_ALT
        assert all(0.0 < c < 1.0 for c in part.color + layout.CLOTH_ALT[part.color])
    for tone in (layout.HAIR_LIGHT, layout.HAIR_DARK):
        assert max(tone) - min(tone) == 0
    assert layout.HAIR_LIGHT[0] - layout.HAIR_DARK[0] >= layout.GREY_RANGE_MIN - 0.1


def test_every_part_of_a_layer_follows_exactly_one_bone():
    bones = {b.name for b in layout.BONES}
    for parts, groups in (
        (layout.OUTFIT_PARTS, layout.OUTFIT_BONES),
        (layout.HAIR_PARTS, layout.HAIR_BONES),
        (layout.HOE_PARTS, layout.TOOL_BONES),
    ):
        assert set(groups) <= bones
        held = [name for names in groups.values() for name in names]
        assert sorted(held) == sorted(p.name for p in parts)


def test_the_hair_covers_the_skull_and_has_a_fixed_seed_of_its_own():
    head = next(p for p in layout.BODY_PARTS if p.name == "Head")
    scalp = layout.HAIR_PARTS[0]
    assert scalp.size[0] > head.size[0] and scalp.size[1] > head.size[1]
    assert scalp.high[2] > head.high[2] - 0.01
    spec = layout.HAIR_FUR[0]
    assert spec.part == scalp.name and spec.count > 0 and spec.seed == 1301
    from conftest import TOOL_DIR as tool
    for other in ("border_collie", "hen"):
        text = (tool / "models" / other / ("layout.py" if other == "border_collie" else "feathers.py")).read_text()
        assert "1301" not in text


def test_the_hoe_is_in_the_right_hand_with_the_blade_at_its_foot():
    hand = next(p for p in layout.BODY_PARTS if p.name == "HandR")
    handle, blade = layout.HOE_PARTS
    assert handle.low[0] < hand.center[0] < handle.high[0]
    assert handle.low[2] < hand.center[2] < handle.high[2]
    assert blade.center[2] < hand.center[2] - 0.4
    assert blade.center[1] < handle.center[1]  # towards the front, -Y
    assert layout.TOOL_BONES == {"hand_r": ("HoeHandle", "HoeBlade")}


# ---- the two silhouettes (spec 010e, T1) ---------------------------------------------------

S1_GOLDEN = "a0b0b4043c8460d77a262865b2fc3b1e30da69cb0f1f2b13a02b28af50942496"


def test_silhouette_1_did_not_change_when_the_numbers_went_per_silhouette():
    import hashlib

    h = hashlib.sha256(
        repr((layout.PARTS, layout.MARKERS, layout.BONES, layout.OUTFIT_PARTS, layout.HAIR_PARTS, layout.HOE_PARTS)).encode()
    ).hexdigest()
    assert h == S1_GOLDEN


def test_there_are_two_silhouettes_named_as_the_catalog():
    catalog = player_index.load_catalog(layers.CATALOG)
    assert tuple(layout.SILHOUETTES) == tuple(catalog.silhouettes)
    assert layout.blend_name("s2") == "player-s2.blend" and layout.BLEND_NAME == layout.blend_name("s1")


def test_an_unknown_silhouette_is_an_error():
    with pytest.raises(KeyError):
        layout.body_of("s3")


@pytest.fixture(scope="module", params=["s1", "s2"])
def sil(request):
    return layout.body_of(request.param)


def test_every_silhouette_is_two_tiles_and_seven_heads(sil, config):
    low, _ = extremes(sil.parts)
    measures = mm.player_layer_measures({k.lower(): v for k, v in sil.markers.items()}, low[2])
    assert measures["height"] == pytest.approx(2.0, abs=1e-6)
    assert measures["heads"] == pytest.approx(7.0, abs=1e-6)
    assert all(r.ok for r in mm.player_layer_checks(measures, 0.0, {}, {}, config))
    low, high = extremes(sil.parts)
    assert mm.origin_offset(low, high) <= config.origin_tolerance_tiles


def test_every_silhouette_has_the_same_parts_markers_and_bones(sil):
    s1 = layout.body_of("s1")
    assert [p.name for p in sil.parts] == [p.name for p in s1.parts]
    assert [p.name for p in sil.feature_parts] == ["EyeL", "EyeR", "Mouth"]
    assert set(sil.markers) == set(s1.markers)
    assert [(b.name, b.parent, b.parts) for b in sil.bones] == [(b.name, b.parent, b.parts) for b in s1.bones]


def test_every_silhouette_keeps_the_leg_length_the_stride_relies_on(sil):
    from player import gait

    leg = [b for b in sil.bones if b.name == "leg_l"][0]
    s1_leg = [b for b in layout.body_of("s1").bones if b.name == "leg_l"][0]
    assert leg.head[2] - leg.tail[2] == pytest.approx(gait.LEG_LENGTH, abs=0.05)
    assert leg.head[2] - leg.tail[2] == pytest.approx(s1_leg.head[2] - s1_leg.tail[2], abs=1e-6)


def test_every_silhouette_is_in_grey_with_the_range_of_luminance(sil):
    for part in sil.body_parts:
        assert part.color[0] == part.color[1] == part.color[2]
    assert layout.SKIN_LIGHT[0] - layout.SKIN_DARK[0] >= layout.GREY_RANGE_MIN


def widths(sil):
    """Full width on X of each part of the body."""
    return {p.name: 2 * p.size[0] for p in sil.body_parts}


def test_silhouette_2_is_slimmer_than_silhouette_1_with_the_same_height_and_head():
    a, b = widths(layout.body_of("s1")), widths(layout.body_of("s2"))
    for name in ("Pelvis", "Torso", "Neck", "UpperArmL", "ForearmL", "ThighL", "ShinL", "FootL"):
        assert b[name] < a[name], name
    s1, s2 = layout.body_of("s1"), layout.body_of("s2")
    head = lambda s: next(p for p in s.body_parts if p.name == "Head")
    assert head(s2).size[2] == head(s1).size[2]
    assert layout.body_of("s2").markers["Crown"][2] == pytest.approx(layout.body_of("s1").markers["Crown"][2])


def test_silhouette_2_has_a_narrower_stance_and_shoulder_span():
    def x(s, name):
        return next(p for p in s.body_parts if p.name == name).center[0]

    s1, s2 = layout.body_of("s1"), layout.body_of("s2")
    assert abs(x(s2, "UpperArmR")) < abs(x(s1, "UpperArmR"))
    assert abs(x(s2, "ThighR")) < abs(x(s1, "ThighR"))


def test_silhouette_2_is_visibly_different_not_a_rounding():
    a, b = widths(layout.body_of("s1")), widths(layout.body_of("s2"))
    assert b["Torso"] <= 0.9 * a["Torso"] and b["ThighL"] <= 0.9 * a["ThighL"]
    assert b["Torso"] >= 0.6 * a["Torso"]  # slim, not a stick


def test_the_features_of_each_silhouette_sit_on_its_own_head(sil):
    head = next(p for p in sil.body_parts if p.name == "Head")
    for part in sil.feature_parts:
        assert part.center[1] < head.center[1]
        assert head.low[2] < part.center[2] < head.high[2]
        assert abs(part.center[0]) < head.size[0]
        assert head.low[1] - 0.02 < part.low[1] and part.center[1] > head.low[1]
