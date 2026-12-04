import numpy as np
import pytest

from sprite_export import packer
from sprite_export.errors import ExitCode, ExportError
from sprite_export.packer import PackItem

MAX = 2048
MARGIN = 2


def items_from(sizes, prefix="f"):
    return [PackItem(f"{prefix}{i:04d}", w, h) for i, (w, h) in enumerate(sizes)]


def random_items(count, seed, low=10, high=600):
    rng = np.random.default_rng(seed)
    sizes = rng.integers(low, high, size=(count, 2))
    return items_from([(int(w), int(h)) for w, h in sizes])


def outer(placement, margin):
    return (
        placement.x - margin,
        placement.y - margin,
        placement.width + 2 * margin,
        placement.height + 2 * margin,
    )


def overlaps(a, b):
    ax, ay, aw, ah = a
    bx, by, bw, bh = b
    return ax < bx + bw and bx < ax + aw and ay < by + bh and by < ay + ah


def assert_valid(result, items, max_size=MAX, margin=MARGIN):
    """Everything the spec asks of a layout (RF-17, RF-26, RF-27, RF-28)."""
    assert {i.key for i in items} == set(result.placements)
    by_atlas = {}
    for item in items:
        placement = result.placements[item.key]
        assert (placement.width, placement.height) == (item.width, item.height)
        assert 0 <= placement.atlas < len(result.atlases)
        x, y, w, h = outer(placement, margin)
        atlas = result.atlases[placement.atlas]
        assert x >= 0 and y >= 0, "the margin must fit inside the atlas"
        assert x + w <= atlas.width and y + h <= atlas.height
        by_atlas.setdefault(placement.atlas, []).append((x, y, w, h))
    for rects in by_atlas.values():
        for i, a in enumerate(rects):
            for b in rects[i + 1 :]:
                assert not overlaps(a, b), (a, b)
    for index, atlas in enumerate(result.atlases):
        assert 1 <= atlas.width <= max_size and 1 <= atlas.height <= max_size
        assert atlas.width % 4 == 0 or atlas.width == max_size
        assert atlas.height % 4 == 0 or atlas.height == max_size
        rects = by_atlas.get(index, [])
        assert rects, "an atlas without frames must not exist"
        assert max(x + w for x, y, w, h in rects) <= atlas.width
        assert max(y + h for x, y, w, h in rects) <= atlas.height


# ---- basic layouts -----------------------------------------------------------


def test_no_frames_need_no_atlas():
    result = packer.pack([], MAX, MARGIN)
    assert result.atlases == ()
    assert result.placements == {}


def test_one_frame_gets_one_atlas_just_big_enough_rounded_to_a_multiple_of_four():
    result = packer.pack([PackItem("a", 10, 10)], MAX, MARGIN)
    assert len(result.atlases) == 1
    assert (result.atlases[0].width, result.atlases[0].height) == (16, 16)
    placement = result.placements["a"]
    assert (placement.atlas, placement.x, placement.y) == (0, MARGIN, MARGIN)


def test_the_atlas_size_follows_the_occupied_area_not_the_maximum():
    result = packer.pack([PackItem("a", 100, 30)], MAX, MARGIN)
    assert (result.atlases[0].width, result.atlases[0].height) == (104, 36)


def test_the_margin_is_a_parameter():
    result = packer.pack([PackItem("a", 10, 10)], MAX, 0)
    assert (result.atlases[0].width, result.atlases[0].height) == (12, 12)
    assert (result.placements["a"].x, result.placements["a"].y) == (0, 0)
    assert_valid(result, [PackItem("a", 10, 10)], margin=0)


def test_a_frame_of_2044_with_its_margin_fits_exactly():
    item = PackItem("big", 2044, 2044)
    result = packer.pack([item], MAX, MARGIN)
    assert len(result.atlases) == 1
    assert (result.atlases[0].width, result.atlases[0].height) == (2048, 2048)
    assert_valid(result, [item])


@pytest.mark.parametrize("size", [(2045, 10), (10, 2045), (2045, 2045), (5000, 5000)])
def test_a_frame_that_does_not_fit_with_its_margin_is_an_error_naming_it(size):
    items = [PackItem("small", 10, 10), PackItem("cow_walk_s_007", *size)]
    with pytest.raises(ExportError) as raised:
        packer.pack(items, MAX, MARGIN)
    assert raised.value.code == "packer.frame_too_big"
    assert raised.value.context["frame"] == "cow_walk_s_007"
    assert raised.value.exit_code == ExitCode.RENDER


def test_when_several_frames_are_too_big_the_first_by_name_is_reported():
    items = [PackItem("zebra", 3000, 10), PackItem("alpha", 3000, 10)]
    with pytest.raises(ExportError) as raised:
        packer.pack(items, MAX, MARGIN)
    assert raised.value.context["frame"] == "alpha"


def test_many_small_frames_share_one_atlas():
    items = items_from([(60, 60)] * 100)
    result = packer.pack(items, MAX, MARGIN)
    assert len(result.atlases) == 1
    assert_valid(result, items)


def test_sixteen_frames_that_tile_the_atlas_perfectly_use_one_atlas():
    items = items_from([(508, 508)] * 16)  # 512 each with the margin: a 4 x 4 grid
    result = packer.pack(items, MAX, MARGIN)
    assert len(result.atlases) == 1
    assert (result.atlases[0].width, result.atlases[0].height) == (2048, 2048)
    assert_valid(result, items)


def test_frames_that_do_not_fit_together_open_more_atlases():
    items = items_from([(1500, 1500)] * 3)
    result = packer.pack(items, MAX, MARGIN)
    assert len(result.atlases) == 3
    assert_valid(result, items)


def test_sixty_four_frames_of_256_need_two_atlases():
    items = items_from([(256, 256)] * 64)  # 260 with the margin: 7 x 7 = 49 per atlas
    result = packer.pack(items, MAX, MARGIN)
    assert len(result.atlases) == 2
    assert_valid(result, items)


def test_a_smaller_maximum_size_is_respected():
    items = items_from([(50, 50)] * 30)
    result = packer.pack(items, 256, MARGIN)
    assert len(result.atlases) > 1
    assert_valid(result, items, max_size=256)


def test_the_size_is_capped_at_a_maximum_that_is_not_a_multiple_of_four():
    # 96 + 2 * 1 = 98 rounds up to 100, which is capped at the maximum of 99.
    result = packer.pack([PackItem("a", 96, 96)], 99, 1)
    assert (result.atlases[0].width, result.atlases[0].height) == (99, 99)


# ---- random sets -----------------------------------------------------------


@pytest.mark.parametrize("seed", range(8))
def test_random_sets_give_valid_layouts(seed):
    items = random_items(80, seed)
    assert_valid(packer.pack(items, MAX, MARGIN), items)


@pytest.mark.parametrize("seed", range(4))
def test_random_sets_of_thin_and_tall_frames_give_valid_layouts(seed):
    rng = np.random.default_rng(100 + seed)
    sizes = [(int(rng.integers(5, 700)), int(rng.integers(5, 60))) for _ in range(40)]
    sizes += [(int(rng.integers(5, 60)), int(rng.integers(5, 700))) for _ in range(40)]
    items = items_from(sizes)
    assert_valid(packer.pack(items, MAX, MARGIN), items)


def test_the_result_is_deterministic():
    items = random_items(60, 42)
    first = packer.pack(items, MAX, MARGIN)
    second = packer.pack(items, MAX, MARGIN)
    assert first.atlases == second.atlases
    assert first.placements == second.placements
    assert first.strategy == second.strategy


@pytest.mark.parametrize("seed", range(5))
def test_the_best_strategy_never_uses_more_atlases_than_any_single_one(seed):
    items = random_items(120, seed, low=40, high=700)
    best = packer.pack(items, MAX, MARGIN)
    for heuristic in packer.HEURISTICS:
        for order in packer.ORDERS:
            single = packer.pack_once(items, MAX, MARGIN, heuristic, order)
            assert len(best.atlases) <= len(single.atlases), (heuristic, order)


@pytest.mark.parametrize("seed", range(3))
def test_among_equal_atlas_counts_the_smaller_total_area_wins(seed):
    items = random_items(60, seed + 50)
    best = packer.pack(items, MAX, MARGIN)

    def area(result):
        return sum(a.width * a.height for a in result.atlases)

    for heuristic in packer.HEURISTICS:
        for order in packer.ORDERS:
            single = packer.pack_once(items, MAX, MARGIN, heuristic, order)
            if len(single.atlases) == len(best.atlases):
                assert area(best) <= area(single)


def test_the_strategy_that_won_is_reported():
    result = packer.pack(random_items(20, 1), MAX, MARGIN)
    heuristic, order = result.strategy
    assert heuristic in packer.HEURISTICS
    assert order in packer.ORDERS


def test_pack_once_rejects_an_unknown_strategy():
    with pytest.raises(ValueError):
        packer.pack_once([PackItem("a", 5, 5)], MAX, MARGIN, "bogus", "area")
    with pytest.raises(ValueError):
        packer.pack_once([PackItem("a", 5, 5)], MAX, MARGIN, "bssf", "bogus")


def test_frames_with_the_same_size_and_different_names_get_different_places():
    items = [PackItem(name, 100, 100) for name in ("b", "a", "c")]
    result = packer.pack(items, MAX, MARGIN)
    places = {(p.atlas, p.x, p.y) for p in result.placements.values()}
    assert len(places) == 3


# ---- invalid input -----------------------------------------------------------


@pytest.mark.parametrize(
    "item",
    [
        PackItem("a", 0, 10),
        PackItem("a", 10, 0),
        PackItem("a", -5, 10),
        PackItem("a", 1.5, 10),
        PackItem("a", True, 10),
        PackItem("", 10, 10),
    ],
    ids=["zero width", "zero height", "negative", "float", "bool", "empty name"],
)
def test_an_invalid_frame_is_an_error(item):
    with pytest.raises(ExportError) as raised:
        packer.pack([item], MAX, MARGIN)
    assert raised.value.code == "packer.invalid_item"


def test_two_frames_with_the_same_name_are_an_error():
    with pytest.raises(ExportError) as raised:
        packer.pack([PackItem("a", 10, 10), PackItem("a", 20, 20)], MAX, MARGIN)
    assert raised.value.code == "packer.invalid_item"
    assert raised.value.context["frame"] == "a"


@pytest.mark.parametrize("max_size,margin", [(0, 2), (-1, 2), (100, -1), (4, 2), (100, 1.5)])
def test_invalid_limits_are_an_error(max_size, margin):
    with pytest.raises(ExportError) as raised:
        packer.pack([PackItem("a", 1, 1)], max_size, margin)
    assert raised.value.code == "packer.invalid_limits"
