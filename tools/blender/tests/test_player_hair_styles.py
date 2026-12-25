"""The shapes of the hairstyles (spec 010g, T2 and T3): the pieces cover the crown and the
nape of the skull, stay out of the face and keep the figure under the height limit."""
import importlib
import sys

import pytest

from conftest import TOOL_DIR

sys.path.insert(0, str(TOOL_DIR / "models"))
layout = importlib.import_module("player.layout")
from sprite_export import model_measure  # noqa: E402

SILHOUETTES = tuple(layout.SILHOUETTES)
HAIR_IDS = tuple(layout.HAIR_MODULES)
NEW = ("buzz", "bob", "curly")
STRAND_OPTIONS = {"radius_scale", "clump_factor", "roughness", "end_roughness"}


def box(part):
    return (part.low, part.high)


def skull_of(silhouette):
    return box(next(p for p in layout.body_of(silhouette).parts if p.name == "Head"))


@pytest.mark.parametrize("silhouette", SILHOUETTES)
@pytest.mark.parametrize("hair_id", HAIR_IDS)
def test_the_hair_covers_the_crown_and_the_nape_and_leaves_the_face_free(hair_id, silhouette):
    hair = layout.hair_of(hair_id, silhouette)
    result = model_measure.hair_fit_check(hair_id, skull_of(silhouette), [box(p) for p in hair.parts])
    assert result.ok, result.details


@pytest.mark.parametrize("silhouette", SILHOUETTES)
@pytest.mark.parametrize("hair_id", HAIR_IDS)
def test_the_figure_with_the_hair_stays_under_the_height_limit(hair_id, silhouette):
    hair = layout.hair_of(hair_id, silhouette)
    longest = max(spec.length for spec in hair.fur)
    result = model_measure.hair_height_check(hair_id, [box(p) for p in hair.parts], longest)
    assert result.ok, result.details


def test_the_fit_check_reports_each_problem():
    skull = ((-0.1, -0.12, 1.7), (0.1, 0.12, 2.0))
    bare = model_measure.hair_fit_check("none", skull, [((-0.1, -0.1, 1.7), (0.1, 0.1, 1.8))])
    assert not bare.ok and bare.value == 1 and len(bare.details) == 2
    masked = model_measure.hair_fit_check("mask", skull, [((-0.1, -0.2, 1.7), (0.1, 0.13, 2.01))])
    assert not masked.ok and masked.value == 2 and "cara" in masked.details[0]


def test_the_height_check_adds_the_longest_strand():
    low = model_measure.hair_height_check("a", [((0, 0, 1.7), (0.1, 0.1, 2.10))], 0.1)
    high = model_measure.hair_height_check("b", [((0, 0, 1.7), (0.1, 0.1, 2.20))], 0.1)
    assert low.ok and not high.ok
    assert not model_measure.hair_height_check("c", [((0, 0, 0), (0, 0, float("nan")))], 0.1).ok


@pytest.mark.parametrize("hair_id", HAIR_IDS)
def test_the_strand_options_are_known_to_the_fur_builder(hair_id):
    assert set(layout.hair_of(hair_id, "s1").strand) <= STRAND_OPTIONS


@pytest.mark.parametrize("hair_id", NEW)
def test_the_new_hairstyles_are_in_the_registry_with_a_seed_of_their_own(hair_id):
    assert hair_id in layout.HAIR_MODULES
    seeds = [spec.seed for spec in layout.hair_of(hair_id, "s1").fur]
    assert all(seed > 1301 for seed in seeds)


def test_buzz_is_shorter_than_short_and_curly_is_the_longest_and_fullest():
    fur = {h: layout.hair_of(h, "s1").fur for h in HAIR_IDS}
    assert max(s.length for s in fur["buzz"]) < max(s.length for s in fur["short"])
    assert max(s.length for s in fur["curly"]) > max(s.length for s in fur["short"])
    assert sum(s.count for s in fur["curly"]) > sum(s.count for s in fur["short"])
    assert layout.hair_of("curly", "s1").strand["roughness"] > layout.hair_of("short", "s1").strand.get("roughness", 0.04)


def test_the_bob_has_a_skirt_that_follows_the_head_and_stays_above_the_shoulders():
    hair = layout.hair_of("bob", "s1")
    names = [p.name for p in hair.parts]
    assert names == ["Scalp", "BobSkirt"] and hair.bones == {"head": ("Scalp", "BobSkirt")}
    skirt = hair.parts[1]
    torso = next(p for p in layout.body_of("s1").parts if p.name == "Torso")
    assert skirt.low[2] >= torso.high[2] - 0.03
    assert skirt.low[2] < skull_of("s1")[0][2]  # it falls past the chin
