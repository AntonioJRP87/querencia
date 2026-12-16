"""The shared garments and the first batch of outfits (spec 010f, T2). RF-5, RF-6, RF-7."""
import importlib
import sys

import pytest

from conftest import TOOL_DIR

sys.path.insert(0, str(TOOL_DIR / "models"))
layout = importlib.import_module("player.layout")
cloth = importlib.import_module("player.outfits.cloth")
pieces = importlib.import_module("player.outfits.pieces")

SILHOUETTES = tuple(layout.SILHOUETTES)
FIRST_BATCH = ("garden", "apron", "overalls", "summer")
EXTRA = 6 * cloth.MARGIN  # how far a tight garment may stand from the body
LOOSE_EXTRA = 0.15


def make(outfit_id, silhouette):
    return layout.outfit_of(outfit_id, silhouette)


def body_box(silhouette):
    parts = layout.body_of(silhouette).body_parts
    return (
        [min(p.low[a] for p in parts) for a in range(3)],
        [max(p.high[a] for p in parts) for a in range(3)],
    )


def test_the_first_batch_is_registered_in_catalog_order():
    assert set(FIRST_BATCH) <= set(layout.OUTFIT_MODULES)
    catalog = list(layout.OUTFIT_MODULES)
    order = ["workwear", "garden", "herding", "rain", "winter", "summer", "market", "festive", "woodland", "apron", "overalls", "knitwear"]
    assert catalog == [i for i in order if i in catalog]


@pytest.mark.parametrize("silhouette", SILHOUETTES)
@pytest.mark.parametrize("outfit_id", FIRST_BATCH)
def test_a_tight_piece_stays_near_the_body_and_a_loose_one_declares_it(outfit_id, silhouette):
    outfit = make(outfit_id, silhouette)
    low, high = body_box(silhouette)
    names = {p.name for p in outfit.parts}
    assert set(outfit.loose) <= names
    for piece in outfit.parts:
        extra = LOOSE_EXTRA if piece.name in outfit.loose else EXTRA
        # a sole under the foot may touch the floor, nothing goes under it
        assert piece.low[2] >= -1e-9, piece.name
        for axis in range(3):
            assert piece.low[axis] >= low[axis] - extra - 1e-9, (piece.name, axis)
            assert piece.high[axis] <= high[axis] + extra + 1e-9, (piece.name, axis)


@pytest.mark.parametrize("outfit_id", FIRST_BATCH)
def test_the_outfit_dresses_the_whole_body_or_declares_what_is_bare(outfit_id):
    outfit = make(outfit_id, "s1")
    names = {p.name for p in outfit.parts}
    assert any(n.startswith("Shirt") for n in names)  # every outfit has a top
    assert {"leg_l", "leg_r"} <= set(outfit.bones)  # and something on both legs
    assert {"body"} <= set(outfit.bones)


def test_every_outfit_differs_from_the_others():
    shapes = {}
    for outfit_id in layout.OUTFIT_MODULES:
        outfit = make(outfit_id, "s1")
        shapes[outfit_id] = (tuple(p.name for p in outfit.parts), tuple(p.color for p in outfit.parts))
    assert len(set(shapes.values())) == len(shapes)
    palettes = [frozenset(c for c in colours) for _, colours in shapes.values()]
    assert len(set(palettes)) == len(palettes)


def test_the_palettes_do_not_clash_over_a_dark_tone():
    seen = {}
    for outfit_id, module in layout.OUTFIT_MODULES.items():
        for colour, dark in module.ALT.items():
            assert seen.setdefault(colour, dark) == dark, f"{outfit_id}: dos tonos oscuros para un color"


def test_a_bib_has_straps_and_the_pocket_only_when_asked():
    plain = pieces.bib(layout.cloth_of("s1"), (0.1, 0.1, 0.3))
    pocket = pieces.bib(layout.cloth_of("s1"), (0.1, 0.1, 0.3), pocket=(0.2, 0.2, 0.4))
    assert [p.name for p in plain.parts] == ["BibPanel", "BibStrapL", "BibStrapR"]
    assert [p.name for p in pocket.parts][-1] == "BibPocket"
    assert plain.bones == {"body": ("BibPanel", "BibStrapL", "BibStrapR")}


def test_a_long_garment_is_split_by_bone_and_does_not_cross_to_the_other_leg():
    for silhouette in SILHOUETTES:
        apron = make("apron", silhouette)
        panels = {p.name: p for p in apron.parts if p.name.startswith("ApronSkirt")}
        assert apron.bones["leg_l"].count("ApronSkirtL") == 1 and apron.bones["leg_r"].count("ApronSkirtR") == 1
        assert panels["ApronSkirtL"].center[0] * panels["ApronSkirtR"].center[0] < 0
        for piece in panels.values():
            assert piece.low[2] > 0.3  # the panel ends above the boots


def test_the_apron_panel_is_in_front_of_the_leg():
    for silhouette in SILHOUETTES:
        body = {p.name: p for p in layout.body_of(silhouette).body_parts}
        for suffix in ("L", "R"):
            panel = {p.name: p for p in make("apron", silhouette).parts}[f"ApronSkirt{suffix}"]
            assert panel.center[1] < body[f"Thigh{suffix}"].center[1]  # -Y is the front


def test_shorts_end_at_the_knee_and_leave_the_shin_bare():
    outfit = make("summer", "s1")
    body = {p.name: p for p in layout.body_of("s1").body_parts}
    names = {p.name for p in outfit.parts}
    assert not any("Shin" in n for n in names)
    leg = {p.name: p for p in outfit.parts}["ShortsLegL"]
    thigh = body["ThighL"]
    assert leg.low[2] == pytest.approx(thigh.low[2], abs=1e-6)
    assert leg.high[2] == pytest.approx(thigh.high[2], abs=1e-6)


def test_sandals_have_a_sole_on_the_floor_and_a_band_over_the_foot():
    outfit = make("summer", "s1")
    parts = {p.name: p for p in outfit.parts}
    assert parts["SoleL"].low[2] == pytest.approx(0.0, abs=1e-9)
    assert parts["StrapL"].high[2] > parts["SoleL"].high[2]
    assert outfit.bones["leg_l"].count("SoleL") == 1


def test_long_sleeves_reach_the_wrist_and_short_ones_do_not():
    cl = layout.cloth_of("s1")
    long_group = pieces.shirt(cl, (0.1, 0.2, 0.1), long_sleeves=True)
    short_group = pieces.shirt(cl, (0.1, 0.2, 0.1))
    assert "ShirtCuffL" in long_group.bones["arm_l"] and "ShirtCuffL" not in short_group.bones["arm_l"]
    body = {p.name: p for p in layout.body_of("s1").body_parts}
    cuff = {p.name: p for p in long_group.parts}["ShirtCuffL"]
    assert cuff.low[2] <= body["ForearmL"].low[2] + 1e-6


def test_section_checks_its_arguments():
    cl = layout.cloth_of("s1")
    with pytest.raises(ValueError):
        cl.section("Torso", "X", (0.1, 0.1, 0.1), 0.0, 1.0)
    with pytest.raises(ValueError):
        cl.section("ThighL", "X", (0.1, 0.1, 0.1), 0.6, 0.4)
    half = cl.section("ThighL", "X", (0.1, 0.1, 0.1), 0.0, 0.5)
    whole = cl.section("ThighL", "X", (0.1, 0.1, 0.1), 0.0, 1.0)
    assert half.size[2] == pytest.approx(whole.size[2] / 2)


def test_two_pieces_with_the_same_name_in_an_outfit_are_an_error():
    cl = layout.cloth_of("s1")
    with pytest.raises(ValueError):
        pieces.assemble("x", pieces.shirt(cl, (0.1, 0.2, 0.1)), pieces.shirt(cl, (0.1, 0.2, 0.1)))
