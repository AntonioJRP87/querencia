import numpy as np
import pytest

from sprite_export import atlas, packer, trim
from sprite_export.atlas import AtlasFrame
from sprite_export.errors import ExitCode, ExportError
from sprite_export.packer import AtlasSize, PackItem


def solid(width, height, rgba=(200, 100, 50, 255)):
    image = np.zeros((height, width, 4), dtype=np.uint8)
    image[:] = rgba
    return image


def gradient(width, height):
    """Every pixel different, so any misplacement or bad extrusion shows."""
    image = np.zeros((height, width, 4), dtype=np.uint8)
    xs = np.arange(width, dtype=np.uint16)[None, :]
    ys = np.arange(height, dtype=np.uint16)[:, None]
    image[..., 0] = (xs * 7 + 1) % 256
    image[..., 1] = (ys * 11 + 2) % 256
    image[..., 2] = (xs + ys * 3 + 3) % 256
    image[..., 3] = 255
    return image


# ---- placing frames ----------------------------------------------------------


def test_a_frame_is_placed_at_its_inner_rectangle():
    frame = gradient(6, 4)
    result = atlas.compose_atlas(AtlasSize(20, 16), [AtlasFrame(frame, 5, 7)], margin=2)
    assert result.shape == (16, 20, 4)
    assert result.dtype == np.uint8
    assert np.array_equal(result[7:11, 5:11], frame)


def test_the_atlas_is_transparent_outside_the_frames_and_their_margins():
    frame = gradient(6, 4)
    result = atlas.compose_atlas(AtlasSize(30, 20), [AtlasFrame(frame, 5, 7)], margin=2)
    covered = np.zeros((20, 30), dtype=bool)
    covered[5:13, 3:13] = True  # the frame (5..11, 7..11) plus the 2 px margin
    assert not result[~covered].any()


def test_no_frames_give_a_transparent_atlas_of_the_asked_size():
    result = atlas.compose_atlas(AtlasSize(8, 12), [], margin=2)
    assert result.shape == (12, 8, 4)
    assert not result.any()


def test_the_inputs_are_not_modified():
    frame = gradient(6, 4)
    before = frame.copy()
    atlas.compose_atlas(AtlasSize(20, 16), [AtlasFrame(frame, 5, 7)], margin=2)
    assert np.array_equal(frame, before)


# ---- margin extrusion --------------------------------------------------------


def test_the_margin_repeats_the_edge_pixels_of_the_frame():
    frame = gradient(6, 4)
    result = atlas.compose_atlas(AtlasSize(20, 16), [AtlasFrame(frame, 5, 7)], margin=2)
    x, y, w, h = 5, 7, 6, 4
    for k in (1, 2):
        # rows above and below
        assert np.array_equal(result[y - k, x : x + w], frame[0])
        assert np.array_equal(result[y + h - 1 + k, x : x + w], frame[-1])
        # columns left and right
        assert np.array_equal(result[y : y + h, x - k], frame[:, 0])
        assert np.array_equal(result[y : y + h, x + w - 1 + k], frame[:, -1])
    # the four corners repeat the corner pixel of the frame
    assert (result[y - 2 : y, x - 2 : x] == frame[0, 0]).all()
    assert (result[y - 2 : y, x + w : x + w + 2] == frame[0, -1]).all()
    assert (result[y + h : y + h + 2, x - 2 : x] == frame[-1, 0]).all()
    assert (result[y + h : y + h + 2, x + w : x + w + 2] == frame[-1, -1]).all()


def test_a_margin_of_zero_adds_nothing():
    frame = gradient(3, 3)
    result = atlas.compose_atlas(AtlasSize(8, 8), [AtlasFrame(frame, 0, 0)], margin=0)
    assert np.array_equal(result[:3, :3], frame)
    assert not result[3:, :].any()
    assert not result[:, 3:].any()


def test_a_frame_in_the_corner_of_the_atlas_keeps_its_margin_inside():
    frame = gradient(4, 4)
    result = atlas.compose_atlas(AtlasSize(8, 8), [AtlasFrame(frame, 2, 2)], margin=2)
    assert np.array_equal(result[2:6, 2:6], frame)
    assert (result[0:2, 0:2] == frame[0, 0]).all()


def test_the_extruded_margin_of_a_shadow_stays_black_with_only_alpha():
    shadow = np.zeros((3, 3, 4), dtype=np.uint8)
    shadow[..., 3] = 90
    result = atlas.compose_atlas(AtlasSize(12, 12), [AtlasFrame(shadow, 4, 4)], margin=2)
    assert not result[..., :3].any()
    assert result[2, 2, 3] == 90


# ---- errors --------------------------------------------------------------------


@pytest.mark.parametrize(
    "x,y",
    [(1, 4), (4, 1), (8, 4), (4, 8), (-1, 4)],
    ids=["margin left", "margin top", "past right", "past bottom", "negative"],
)
def test_a_frame_whose_margin_leaves_the_atlas_is_an_error(x, y):
    with pytest.raises(ExportError) as raised:
        atlas.compose_atlas(AtlasSize(12, 12), [AtlasFrame(solid(4, 4), x, y)], margin=2)
    assert raised.value.code == "atlas.out_of_bounds"
    assert raised.value.exit_code == ExitCode.RENDER


def test_two_frames_that_overlap_are_an_error():
    frames = [AtlasFrame(solid(4, 4), 4, 4), AtlasFrame(solid(4, 4), 7, 4)]
    with pytest.raises(ExportError) as raised:
        atlas.compose_atlas(AtlasSize(30, 30), frames, margin=2)
    assert raised.value.code == "atlas.overlap"


def test_two_frames_closer_than_their_margins_overlap_even_if_the_pixels_do_not():
    frames = [AtlasFrame(solid(4, 4), 2, 2), AtlasFrame(solid(4, 4), 7, 2)]
    with pytest.raises(ExportError) as raised:
        atlas.compose_atlas(AtlasSize(30, 30), frames, margin=2)
    assert raised.value.code == "atlas.overlap"


def test_frames_exactly_one_margin_pair_apart_are_fine():
    frames = [AtlasFrame(solid(4, 4), 2, 2), AtlasFrame(solid(4, 4), 10, 2)]
    atlas.compose_atlas(AtlasSize(30, 30), frames, margin=2)


def test_a_frame_that_is_not_rgba_is_an_error():
    bad = np.zeros((4, 4, 3), dtype=np.uint8)
    with pytest.raises(ExportError) as raised:
        atlas.compose_atlas(AtlasSize(20, 20), [AtlasFrame(bad, 4, 4)], margin=2)
    assert raised.value.code == "image.invalid"


@pytest.mark.parametrize("size", [AtlasSize(0, 10), AtlasSize(10, 0), AtlasSize(-1, 10)])
def test_an_atlas_without_area_is_an_error(size):
    with pytest.raises(ExportError) as raised:
        atlas.compose_atlas(size, [], margin=2)
    assert raised.value.code == "atlas.invalid_size"


def test_a_negative_margin_is_an_error():
    with pytest.raises(ExportError) as raised:
        atlas.compose_atlas(AtlasSize(10, 10), [], margin=-1)
    assert raised.value.code == "atlas.invalid_size"


# ---- whole chain: trim, pack, compose and put back ---------------------------


def _random_canvas(rng, canvas=96):
    image = np.zeros((canvas, canvas, 4), dtype=np.uint8)
    width, height = (int(v) for v in rng.integers(8, 60, size=2))
    x0 = int(rng.integers(1, canvas - width - 1))
    y0 = int(rng.integers(1, canvas - height - 1))
    block = rng.integers(0, 256, size=(height, width, 4), dtype=np.uint8)
    block[..., 3] = np.maximum(block[..., 3], 1)  # every pixel painted: the box is exact
    image[y0 : y0 + height, x0 : x0 + width] = block
    return image


def test_every_frame_goes_back_to_its_canvas_pixel_for_pixel():
    rng = np.random.default_rng(11)
    canvases = {f"f{i:03d}": _random_canvas(rng) for i in range(40)}
    trimmed = {name: trim.trim_image(image) for name, image in canvases.items()}
    items = [PackItem(name, *result.size) for name, result in trimmed.items()]
    margin = 2
    layout = packer.pack(items, 2048, margin)
    assert len(layout.atlases) == 1

    frames = [
        AtlasFrame(trimmed[name].pixels, p.x, p.y) for name, p in layout.placements.items()
    ]
    composed = atlas.compose_atlas(layout.atlases[0], frames, margin)
    assert composed.shape[0] <= 2048 and composed.shape[1] <= 2048

    for name, placement in layout.placements.items():
        window = composed[
            placement.y : placement.y + placement.height,
            placement.x : placement.x + placement.width,
        ]
        rebuilt = trim.TrimResult(
            pixels=window.copy(),
            offset=trimmed[name].offset,
            canvas_size=trimmed[name].canvas_size,
            empty=False,
            touches_border=False,
        )
        assert np.array_equal(trim.untrim(rebuilt), canvases[name]), name


def test_composing_twice_gives_identical_pixels():
    rng = np.random.default_rng(3)
    trimmed = [trim.trim_image(_random_canvas(rng)) for _ in range(10)]
    items = [PackItem(f"f{i}", *t.size) for i, t in enumerate(trimmed)]
    layout = packer.pack(items, 2048, 2)

    def compose():
        frames = [
            AtlasFrame(trimmed[int(k[1:])].pixels, p.x, p.y)
            for k, p in layout.placements.items()
        ]
        return atlas.compose_atlas(layout.atlases[0], frames, 2)

    assert np.array_equal(compose(), compose())
