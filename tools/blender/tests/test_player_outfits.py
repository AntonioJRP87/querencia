"""The numbers of the outfits, per silhouette (spec 010f, T1). RF-5, RF-6, RF-7."""
import importlib
import sys

import pytest

from conftest import TOOL_DIR

sys.path.insert(0, str(TOOL_DIR / "models"))
layout = importlib.import_module("player.layout")
cloth = importlib.import_module("player.outfits.cloth")
layers = importlib.import_module("player.layers")
from sprite_export import player_index  # noqa: E402

SILHOUETTES = tuple(layout.SILHOUETTES)
IDS = tuple(layout.OUTFIT_MODULES)


def outfit(outfit_id, silhouette):
    return layout.outfit_of(outfit_id, silhouette)


def test_the_registry_only_has_outfits_of_the_catalog():
    catalog = layers.load()
    assert set(IDS) <= set(catalog.outfits)
    assert "workwear" in IDS


def test_the_collection_is_named_after_the_outfit():
    for outfit_id in IDS:
        assert outfit(outfit_id, "s1").collection == f"Outfit_{outfit_id}" == cloth.collection_name(outfit_id)


def test_workwear_on_silhouette_1_is_the_one_of_the_pilot():
    found = outfit("workwear", "s1")
    assert found.parts == layout.OUTFIT_PARTS
    assert found.bones == layout.OUTFIT_BONES
    assert found.collection == layout.OUTFIT_COLLECTION == "Outfit_workwear"


@pytest.mark.parametrize("outfit_id", IDS)
def test_both_silhouettes_have_the_same_pieces_with_the_same_names_and_bones(outfit_id):
    first, second = outfit(outfit_id, "s1"), outfit(outfit_id, "s2")
    assert [p.name for p in first.parts] == [p.name for p in second.parts]
    assert first.bones == second.bones
    assert [(p.kind, p.color) for p in first.parts] == [(p.kind, p.color) for p in second.parts]


def test_the_slimmer_silhouette_has_narrower_cloth():
    first, second = outfit("workwear", "s1"), outfit("workwear", "s2")
    by_name = {p.name: p for p in first.parts}
    for piece in second.parts:
        assert piece.size[0] <= by_name[piece.name].size[0] + 1e-9
    assert {p.name: p for p in second.parts}["ShirtTorso"].size[0] < by_name["ShirtTorso"].size[0]
    assert {p.name: p for p in second.parts}["TrousersPelvis"].size[0] < by_name["TrousersPelvis"].size[0]


@pytest.mark.parametrize("silhouette", SILHOUETTES)
@pytest.mark.parametrize("outfit_id", IDS)
def test_the_cloth_wraps_the_body_of_its_silhouette(outfit_id, silhouette):
    body = layout.body_of(silhouette)
    low = min(p.low[2] for p in outfit(outfit_id, silhouette).parts)
    high = max(p.high[2] for p in outfit(outfit_id, silhouette).parts)
    assert low >= -1e-9
    assert high <= max(p.high[2] for p in body.body_parts)
    names = {p.name: p for p in body.body_parts}
    for piece in outfit(outfit_id, silhouette).parts:
        # every piece sits on the body: its centre is within the body's own box
        assert any(abs(piece.center[0] - n.center[0]) < 0.2 and abs(piece.center[2] - n.center[2]) < 0.45 for n in names.values())


def test_the_cloth_of_each_silhouette_is_centred_like_its_body():
    for silhouette in SILHOUETTES:
        body = {p.name: p for p in layout.body_of(silhouette).body_parts}
        torso = {p.name: p for p in outfit("workwear", silhouette).parts}["ShirtTorso"]
        assert torso.center == pytest.approx(body["Torso"].center, abs=1e-9)
        boot = {p.name: p for p in outfit("workwear", silhouette).parts}["BootL"]
        assert boot.center[2] == pytest.approx(body["FootL"].center[2] + cloth.MARGIN, abs=1e-9)


@pytest.mark.parametrize("silhouette", SILHOUETTES)
@pytest.mark.parametrize("outfit_id", IDS)
def test_colours_are_final_never_pure_and_have_a_darker_tone(outfit_id, silhouette):
    for piece in outfit(outfit_id, silhouette).parts:
        assert piece.color in layout.CLOTH_ALT
        assert all(0.0 < c < 1.0 for c in piece.color + layout.CLOTH_ALT[piece.color])
        assert sum(layout.CLOTH_ALT[piece.color]) < sum(piece.color)


@pytest.mark.parametrize("silhouette", SILHOUETTES)
@pytest.mark.parametrize("outfit_id", IDS)
def test_every_piece_follows_exactly_one_existing_bone(outfit_id, silhouette):
    found = outfit(outfit_id, silhouette)
    bones = {b.name for b in layout.body_of(silhouette).bones}
    assert set(found.bones) <= bones
    held = [name for names in found.bones.values() for name in names]
    assert sorted(held) == sorted(p.name for p in found.parts)


def test_an_unknown_outfit_is_an_error():
    with pytest.raises(KeyError):
        layout.outfit_of("nothing", "s1")
    with pytest.raises(KeyError):
        layout.outfit_of("workwear", "s9")


def test_the_layers_of_the_catalog_include_the_outfits_of_both_silhouettes():
    ids = {player_index.layer_id(l.model) for l in layers.all_layers(layers.load())}
    for outfit_id in IDS:
        assert {f"outfit-{outfit_id}-s1", f"outfit-{outfit_id}-s2"} <= ids


def test_in_the_scene_every_piece_name_is_unique_across_all_the_outfits():
    for silhouette in SILHOUETTES:
        names = []
        for outfit_id in IDS:
            scene = outfit(outfit_id, silhouette).in_scene()
            assert all(n.startswith(f"{outfit_id}_") for n in (p.name for p in scene.parts))
            held = sorted(n for group in scene.bones.values() for n in group)
            assert held == sorted(p.name for p in scene.parts)
            assert set(scene.loose) <= {p.name for p in scene.parts}
            names += [p.name for p in scene.parts]
        assert len(names) == len(set(names))
    # the numbers do not change: only the scene gets prefixed names
    assert outfit("workwear", "s1").parts == layout.OUTFIT_PARTS


# ---- the contrast of the second tone (spec 010f, T6) --------------------------------------------

def test_luma_is_the_measure_of_the_flat_blocks_check():
    assert cloth.luma((0.0, 0.0, 0.0)) == 0
    assert cloth.luma((1.0, 1.0, 1.0)) == pytest.approx(255, abs=0.01)
    assert cloth.luma((0.0, 1.0, 0.0)) == pytest.approx(0.7152 * 255, abs=0.01)


def test_with_gap_darkens_only_what_is_needed():
    colour = (0.25, 0.025, 0.04)
    enough = (0.05, 0.005, 0.008)
    assert cloth.with_gap(colour, enough) == enough  # already further than the gap
    darker = cloth.with_gap(colour, (0.18, 0.015, 0.028))
    assert cloth.luma(colour) - cloth.luma(darker) == pytest.approx(cloth.MIN_LUMA_GAP, abs=0.05)
    assert all(a <= b for a, b in zip(darker, (0.18, 0.015, 0.028)))
    with pytest.raises(ValueError):
        cloth.with_gap((0.001, 0.001, 0.001), (0.0, 0.0, 0.0))


def test_every_colour_of_every_outfit_has_a_dark_tone_far_enough_in_luminance():
    for outfit_id, module in layout.OUTFIT_MODULES.items():
        for colour in module.ALT:
            gap = cloth.luma(colour) - cloth.luma(layout.CLOTH_ALT[colour])
            assert gap >= cloth.MIN_LUMA_GAP - 0.05, (outfit_id, colour, gap)


def test_grain_contrast_is_the_least_that_moves_the_luminance_enough():
    yellow, garnet = (0.62, 0.45, 0.02), (0.25, 0.025, 0.04)
    assert cloth.grain_contrast(yellow) == cloth.GRAIN_BASE  # a yellow moves enough with the base
    strong = cloth.grain_contrast(garnet)
    assert cloth.GRAIN_BASE < strong <= cloth.GRAIN_CAP
    moved = cloth.luma(garnet) - cloth.luma(tuple(c * (1 - strong) for c in garnet))
    assert moved == pytest.approx(cloth.GRAIN_LUMA_STEP, abs=0.1)
    # a dark colour needs a stronger grain than a light one
    assert cloth.grain_contrast((0.02, 0.04, 0.14)) > cloth.grain_contrast((0.5, 0.42, 0.28))
    # and nothing can ask for more than the cap
    assert cloth.grain_contrast((0.004, 0.004, 0.004)) == cloth.GRAIN_CAP


def test_every_outfit_colour_gets_a_grain_that_moves_it_by_the_step_unless_capped():
    for outfit_id, module in layout.OUTFIT_MODULES.items():
        for colour in module.ALT:
            contrast = cloth.grain_contrast(colour)
            assert cloth.GRAIN_BASE <= contrast <= cloth.GRAIN_CAP, (outfit_id, colour)
            moved = cloth.luma(colour) - cloth.luma(tuple(c * (1 - contrast) for c in colour))
            assert moved >= cloth.GRAIN_LUMA_STEP - 0.2 or contrast == cloth.GRAIN_CAP, (outfit_id, colour, moved)
