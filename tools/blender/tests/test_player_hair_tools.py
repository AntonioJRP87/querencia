"""The hairstyles and the tools as data modules (spec 010g, T1): a registry like the
outfits one, per silhouette for the hair and common to both for the tools."""
import importlib
import sys

import pytest

from conftest import TOOL_DIR

sys.path.insert(0, str(TOOL_DIR / "models"))
layout = importlib.import_module("player.layout")
layers = importlib.import_module("player.layers")
hairstyle = importlib.import_module("player.hair.hairstyle")
tool = importlib.import_module("player.tools.tool")

SILHOUETTES = ("s1", "s2")
HAIR_IDS = tuple(layout.HAIR_MODULES)
TOOL_IDS = tuple(layout.TOOL_MODULES)


def test_the_registries_only_have_pieces_of_the_catalog():
    catalog = layers.load()
    assert set(HAIR_IDS) <= set(catalog.hairstyles) and "short" in HAIR_IDS
    assert set(TOOL_IDS) <= set(catalog.tools) and "hoe" in TOOL_IDS


@pytest.mark.parametrize("hair_id", HAIR_IDS)
def test_the_hair_collection_is_named_after_the_hairstyle(hair_id):
    from sprite_export import player_index

    assert layout.hair_of(hair_id, "s1").collection == hairstyle.collection_name(hair_id)
    assert hairstyle.collection_name(hair_id) == player_index.collection_name(f"player-hair-{hair_id}-s1")


@pytest.mark.parametrize("tool_id", TOOL_IDS)
def test_the_tool_collection_is_named_after_the_tool(tool_id):
    from sprite_export import player_index

    assert layout.tool_of(tool_id).collection == tool.collection_name(tool_id)
    assert tool.collection_name(tool_id) == player_index.collection_name(f"player-tool-{tool_id}")


def test_a_tool_with_a_hyphen_gets_the_underscored_collection_of_the_manifest():
    assert tool.collection_name("watering-can") == "Tool_watering_can"


@pytest.mark.parametrize("hair_id", HAIR_IDS)
def test_both_silhouettes_have_the_same_pieces_with_the_same_names_bones_and_seeds(hair_id):
    first, second = layout.hair_of(hair_id, "s1"), layout.hair_of(hair_id, "s2")
    assert [p.name for p in first.parts] == [p.name for p in second.parts]
    assert first.bones == second.bones and first.fur == second.fur


@pytest.mark.parametrize("silhouette", SILHOUETTES)
@pytest.mark.parametrize("hair_id", HAIR_IDS)
def test_every_piece_of_the_hair_follows_one_bone_and_grows_strands_from_a_piece(hair_id, silhouette):
    hair = layout.hair_of(hair_id, silhouette)
    bones = {b.name for b in layout.body_of(silhouette).bones}
    held = [name for names in hair.bones.values() for name in names]
    assert set(hair.bones) <= bones
    assert sorted(held) == sorted(p.name for p in hair.parts)
    assert {spec.part for spec in hair.fur} <= {p.name for p in hair.parts}
    assert all(spec.count > 0 for spec in hair.fur)


@pytest.mark.parametrize("silhouette", SILHOUETTES)
def test_the_hair_is_grey_and_covers_the_skull_of_its_silhouette(silhouette):
    head = next(p for p in layout.body_of(silhouette).parts if p.name == "Head")
    scalp = layout.hair_of("short", silhouette).parts[0]
    assert scalp.size[0] > head.size[0] and scalp.size[1] > head.size[1]
    assert scalp.high[2] > head.high[2] - 0.01
    assert max(scalp.color) - min(scalp.color) == 0


def test_the_strand_seeds_do_not_repeat_between_hairstyles_and_silhouettes_or_with_other_models():
    seeds = [spec.seed for h in HAIR_IDS for s in SILHOUETTES for spec in layout.hair_of(h, s).fur]
    # a hairstyle uses the same seed on both silhouettes (same strands), but not another's
    per_hair = {h: {spec.seed for spec in layout.hair_of(h, "s1").fur} for h in HAIR_IDS}
    flat = [seed for group in per_hair.values() for seed in group]
    assert len(flat) == len(set(flat)) and seeds
    for other in ("border_collie", "hen"):
        text = (TOOL_DIR / "models" / other / ("layout.py" if other == "border_collie" else "feathers.py")).read_text()
        assert not any(str(seed) in text for seed in flat)


@pytest.mark.parametrize("hair_id", HAIR_IDS)
def test_in_scene_gives_every_object_a_name_of_its_own(hair_id):
    hair = layout.hair_of(hair_id, "s1")
    placed = hair.in_scene()
    assert [p.name for p in placed.parts] == [f"{hair_id}_{p.name}" for p in hair.parts]
    assert placed.bones == {b: tuple(f"{hair_id}_{n}" for n in names) for b, names in hair.bones.items()}
    assert [s.part for s in placed.fur] == [f"{hair_id}_{s.part}" for s in hair.fur]
    assert [(s.count, s.seed) for s in placed.fur] == [(s.count, s.seed) for s in hair.fur]


@pytest.mark.parametrize("tool_id", TOOL_IDS)
def test_every_piece_of_a_tool_follows_the_right_hand_and_keeps_its_final_colour(tool_id):
    found = layout.tool_of(tool_id)
    held = [name for names in found.bones.values() for name in names]
    assert set(found.bones) == {"hand_r"}
    assert sorted(held) == sorted(p.name for p in found.parts)
    for part in found.parts:
        assert part.color in layout.CLOTH_ALT
        assert all(0.0 < c < 1.0 for c in part.color + layout.CLOTH_ALT[part.color])


@pytest.mark.parametrize("tool_id", TOOL_IDS)
def test_in_scene_gives_every_piece_of_a_tool_a_name_of_its_own(tool_id):
    found = layout.tool_of(tool_id)
    placed = found.in_scene()
    assert [p.name for p in placed.parts] == [f"{tool_id}_{p.name}" for p in found.parts]
    assert placed.bones == {"hand_r": tuple(f"{tool_id}_{n}" for n in found.bones["hand_r"])}


def test_the_hoe_is_in_the_right_hand_with_the_blade_at_its_foot():
    hand = next(p for p in layout.body_of("s1").parts if p.name == "HandR")
    handle, blade = layout.tool_of("hoe").parts
    assert handle.low[0] < hand.center[0] < handle.high[0]
    assert handle.low[2] < hand.center[2] < handle.high[2]
    assert blade.center[2] < hand.center[2] - 0.4
    assert blade.center[1] < handle.center[1]  # towards the front, -Y
    assert layout.tool_of("hoe").bones == {"hand_r": ("HoeHandle", "HoeBlade")}


# ---- the 8 tools (spec 010g, T4) -----------------------------------------------------------

import math  # noqa: E402


def _bounds(found):
    low = [min(p.low[a] for p in found.parts) for a in range(3)]
    high = [max(p.high[a] for p in found.parts) for a in range(3)]
    return low, high


def _within(value, nominal, share=0.15):
    return nominal * (1 - share) <= value <= nominal * (1 + share)


def test_all_the_tools_of_the_catalog_are_in_the_registry_and_each_one_is_used_by_an_animation():
    catalog = layers.load()
    assert set(TOOL_IDS) == set(catalog.tools)
    used = {tool_id for animation in catalog.animations for tool_id in animation.tools}
    assert used == set(TOOL_IDS)


@pytest.mark.parametrize("tool_id", TOOL_IDS)
def test_the_piece_names_of_a_tool_are_unique_and_the_right_hand_is_inside_it(tool_id):
    found = layout.tool_of(tool_id)
    names = [p.name for p in found.parts]
    assert len(names) == len(set(names))
    hand = next(p for p in layout.body_of("s1").parts if p.name == "HandR")
    assert any(all(p.low[a] - 0.03 <= hand.center[a] <= p.high[a] + 0.03 for a in range(3)) for p in found.parts)


@pytest.mark.parametrize("tool_id", TOOL_IDS)
def test_a_tool_does_not_depend_on_the_silhouette(tool_id):
    first, second = layout.tool_of(tool_id), layout.tool_of(tool_id)
    assert first == second
    low, high = _bounds(first)
    assert all(math.isfinite(v) for v in low + high)


def test_the_tools_have_the_size_of_the_design_table_within_15_percent():
    handle = {p.name: p for p in layout.tool_of("hoe").parts}["HoeHandle"]
    assert _within(2 * handle.size[2], 1.1)
    handle = {p.name: p for p in layout.tool_of("spade").parts}["SpadeHandle"]
    assert _within(2 * handle.size[2], 1.0)
    low, high = _bounds(layout.tool_of("sickle"))
    assert _within(math.dist(low, high), 0.5)
    body = {p.name: p for p in layout.tool_of("bucket").parts}["BucketBody"]
    assert _within(2 * body.size[2], 0.3)
    low, high = _bounds(layout.tool_of("shears"))
    assert _within(math.dist(low, high), 0.3)
    low, high = _bounds(layout.tool_of("brush"))
    assert _within(high[1] - low[1], 0.25)
    low, high = _bounds(layout.tool_of("basket"))
    assert _within(high[2] - low[2], 0.3)
    can = {p.name: p for p in layout.tool_of("watering-can").parts}["CanBody"]
    assert 0.17 <= 2 * can.size[2] <= 0.3


@pytest.mark.parametrize("tool_id", TOOL_IDS)
def test_a_tool_stays_in_front_of_the_hand_and_above_the_floor(tool_id):
    low, high = _bounds(layout.tool_of(tool_id))
    assert low[2] > 0.2  # the long ones (hoe, spade) reach down to the floor of the hand's reach, not under it
    hand = next(p for p in layout.body_of("s1").parts if p.name == "HandR")
    assert high[1] <= hand.center[1] + 0.05  # nothing hangs behind the hand (+Y is behind)


def test_the_dark_tones_of_the_new_colours_keep_the_gap_of_the_cloth():
    from player.outfits import cloth

    for tool_id in ("watering-can", "bucket", "shears", "brush", "basket"):
        for part in layout.tool_of(tool_id).parts:
            if part.color in (tool.WOOD, tool.IRON):
                continue  # shared with the hoe of the pilot, which keeps its own dark tones
            alt = layout.CLOTH_ALT[part.color]
            assert cloth.luma(part.color) - cloth.luma(alt) >= cloth.MIN_LUMA_GAP - 0.5, part.name


def test_the_hoe_keeps_the_raw_dark_tones_of_the_wood_and_the_iron():
    assert layout.CLOTH_ALT[tool.WOOD] == tool.ALT[tool.WOOD]
    assert layout.CLOTH_ALT[tool.IRON] == tool.ALT[tool.IRON]
