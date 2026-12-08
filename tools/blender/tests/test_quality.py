"""Image checks of the vertical slice (spec 007, RF-7, RF-10, RF-19): they
return the measured value, not only pass or fail."""
import dataclasses

import numpy as np
import pytest

from sprite_export import quality
from sprite_export.errors import ExportError


def blank(width=32, height=32):
    return np.zeros((height, width, 4), dtype=np.uint8)


def paint(image, x0, y0, x1, y1, rgba=(120, 90, 60, 255)):
    """Fill the rectangle [x0, x1] x [y0, y1] (both ends included)."""
    image[y0 : y1 + 1, x0 : x1 + 1] = rgba
    return image


# ---- edge margin --------------------------------------------------------


def test_a_frame_that_touches_the_border_fails_with_zero(config):
    image = paint(blank(), 0, 10, 20, 20)
    result = quality.edge_margin(image, config.quality)
    assert result.name == "edge_margin"
    assert not result.ok
    assert result.value == 0
    assert result.limit == 4
    assert result.details


def test_three_pixels_from_the_border_fail(config):
    image = paint(blank(), 3, 10, 20, 20)
    result = quality.edge_margin(image, config.quality)
    assert not result.ok
    assert result.value == 3


def test_four_pixels_from_the_border_pass(config):
    image = paint(blank(), 4, 4, 27, 27)
    result = quality.edge_margin(image, config.quality)
    assert result.ok
    assert result.value == 4
    assert not result.details


def test_the_margin_is_the_closest_side(config):
    image = paint(blank(40, 30), 10, 12, 33, 24)  # left 10, right 6, top 12, bottom 5
    assert quality.edge_margin(image, config.quality).value == 5


def test_a_faint_pixel_at_the_border_counts(config):
    image = paint(blank(), 8, 8, 20, 20)
    image[31, 15] = (0, 0, 0, 1)  # alpha 1 is still painted
    result = quality.edge_margin(image, config.quality)
    assert not result.ok
    assert result.value == 0


def test_an_empty_frame_has_the_widest_margin(config):
    result = quality.edge_margin(blank(32, 20), config.quality)
    assert result.ok
    assert result.value == 10


def test_a_zero_margin_threshold_always_passes(config):
    q = dataclasses.replace(config.quality, edge_margin_px=0)
    image = paint(blank(), 0, 0, 31, 31)
    result = quality.edge_margin(image, q)
    assert result.ok
    assert result.value == 0


# ---- pure pixels --------------------------------------------------------


def test_an_opaque_black_pixel_is_counted(config):
    image = paint(blank(), 8, 8, 20, 20)
    image[10, 10] = (0, 0, 0, 255)
    result = quality.pure_pixels(image, config.quality)
    assert result.name == "pure_pixels"
    assert not result.ok
    assert result.value == 1
    assert result.limit == 0
    assert result.details


def test_an_opaque_white_pixel_is_counted(config):
    image = paint(blank(), 8, 8, 20, 20)
    image[12, 9] = (255, 255, 255, 255)
    result = quality.pure_pixels(image, config.quality)
    assert not result.ok
    assert result.value == 1


def test_black_and_white_count_together(config):
    image = paint(blank(), 8, 8, 20, 20)
    image[9, 9] = (0, 0, 0, 200)
    image[9, 10] = (255, 255, 255, 128)
    assert quality.pure_pixels(image, config.quality).value == 2


def test_a_black_pixel_with_low_alpha_does_not_count(config):
    image = paint(blank(), 8, 8, 20, 20)
    image[10, 10] = (0, 0, 0, 100)
    result = quality.pure_pixels(image, config.quality)
    assert result.ok
    assert result.value == 0


def test_the_alpha_threshold_is_included(config):
    image = paint(blank(), 8, 8, 20, 20)
    image[10, 10] = (0, 0, 0, 128)
    image[10, 11] = (0, 0, 0, 127)
    assert quality.pure_pixels(image, config.quality).value == 1


def test_grey_and_dark_colours_do_not_count(config):
    image = paint(blank(), 8, 8, 20, 20, rgba=(1, 0, 0, 255))
    image[10, 10] = (128, 128, 128, 255)
    image[11, 11] = (254, 255, 255, 255)
    result = quality.pure_pixels(image, config.quality)
    assert result.ok


def test_transparent_black_background_does_not_count(config):
    result = quality.pure_pixels(blank(), config.quality)
    assert result.ok
    assert result.value == 0


def test_the_alpha_threshold_comes_from_the_configuration(config):
    q = dataclasses.replace(config.quality, pure_pixel_alpha_min=50)
    image = paint(blank(), 8, 8, 20, 20)
    image[10, 10] = (0, 0, 0, 100)
    assert quality.pure_pixels(image, q).value == 1


# ---- invalid images -----------------------------------------------------


@pytest.mark.parametrize("function", [quality.edge_margin, quality.pure_pixels])
def test_an_image_that_is_not_rgba_is_refused(config, function):
    with pytest.raises(ExportError) as raised:
        function(np.zeros((8, 8, 3), dtype=np.uint8), config.quality)
    assert raised.value.code == "image.invalid"


# ---- flat blocks --------------------------------------------------------


def textured(image, x0, y0, x1, y1, seed=1, spread=10):
    """Fill a rectangle with a colour plus noise (a painted-looking surface)."""
    rng = np.random.default_rng(seed)
    height, width = y1 - y0 + 1, x1 - x0 + 1
    noise = rng.integers(-spread, spread + 1, size=(height, width, 1))
    rgb = np.clip(np.array([120, 90, 60]) + noise, 0, 255)
    image[y0 : y1 + 1, x0 : x1 + 1, :3] = rgb.astype(np.uint8)
    image[y0 : y1 + 1, x0 : x1 + 1, 3] = 255
    return image


def test_a_plain_fill_is_flat(config):
    image = paint(blank(64, 64), 16, 16, 47, 47)
    result = quality.flat_blocks(image, config.quality)
    assert result.name == "flat_blocks"
    assert not result.ok
    assert result.value == 1.0
    assert result.limit == 0.15
    assert result.details


def test_a_textured_fill_is_not_flat(config):
    image = textured(blank(64, 64), 16, 16, 47, 47)
    result = quality.flat_blocks(image, config.quality)
    assert result.ok
    assert result.value == 0.0
    assert not result.details


def test_the_value_is_the_fraction_of_flat_blocks(config):
    image = textured(blank(64, 64), 16, 16, 47, 47)
    paint(image, 16, 16, 31, 31)  # one of the four blocks becomes flat
    result = quality.flat_blocks(image, config.quality)
    assert result.value == 0.25
    assert not result.ok


def test_a_few_flat_blocks_are_allowed(config):
    image = textured(blank(80, 32), 0, 0, 79, 31)  # 5 x 2 = 10 blocks
    paint(image, 0, 0, 15, 15)  # 1 of 10 is flat: 0.1 <= 0.15
    result = quality.flat_blocks(image, config.quality)
    assert result.value == 0.1
    assert result.ok


def test_blocks_that_are_not_fully_opaque_are_ignored(config):
    image = textured(blank(64, 64), 16, 16, 47, 47)
    image[20, 20, 3] = 249  # one pixel below the opaque limit spoils its block
    paint(image, 32, 32, 47, 47)  # flat but still counted: the block is opaque
    result = quality.flat_blocks(image, config.quality)
    assert result.value == 1 / 3


def test_partial_blocks_at_the_edge_are_ignored(config):
    image = textured(blank(40, 16), 0, 0, 39, 15)
    paint(image, 32, 0, 39, 15)  # the 8 px wide leftover is not a block
    result = quality.flat_blocks(image, config.quality)
    assert result.ok
    assert result.value == 0.0


def test_the_deviation_threshold_comes_from_the_configuration(config):
    image = textured(blank(64, 64), 16, 16, 47, 47, spread=10)
    q = dataclasses.replace(config.quality, flat_block_std_min=50.0)
    assert quality.flat_blocks(image, q).value == 1.0


def test_the_block_size_comes_from_the_configuration(config):
    image = paint(blank(64, 64), 0, 0, 63, 63)
    q = dataclasses.replace(config.quality, flat_block_px=32)
    assert quality.flat_blocks(image, q).value == 1.0


def test_an_image_without_an_opaque_block_is_an_error(config):
    image = paint(blank(64, 64), 10, 10, 20, 20)  # smaller than a block
    with pytest.raises(ExportError) as raised:
        quality.flat_blocks(image, config.quality)
    assert raised.value.code == "quality.no_opaque_blocks"
    assert raised.value.exit_code == 4


def test_an_empty_image_has_no_opaque_block(config):
    with pytest.raises(ExportError) as raised:
        quality.flat_blocks(blank(), config.quality)
    assert raised.value.code == "quality.no_opaque_blocks"


# ---- dark outline -------------------------------------------------------


def with_ring(rgba_inside, rgba_ring, size=32):
    """A square body of 16 px with a one pixel ring around it."""
    image = blank(size, size)
    paint(image, 7, 7, 24, 24, rgba_ring)
    paint(image, 8, 8, 23, 23, rgba_inside)
    return image


def test_a_black_one_pixel_edge_around_a_light_body_fails(config):
    image = with_ring((200, 200, 200, 255), (0, 0, 0, 128))
    result = quality.dark_outline(image, config.quality)
    assert result.name == "dark_outline"
    assert not result.ok
    assert result.value == 1.0
    assert result.limit == 0.10
    assert result.details


def test_an_edge_painted_like_the_interior_passes(config):
    image = with_ring((200, 200, 200, 255), (200, 200, 200, 128))
    result = quality.dark_outline(image, config.quality)
    assert result.ok
    assert result.value == 0.0
    assert not result.details


def test_a_slightly_darker_edge_passes(config):
    image = with_ring((200, 200, 200, 255), (150, 150, 150, 128))  # 0.75 of the interior
    assert quality.dark_outline(image, config.quality).ok


def test_an_edge_just_under_the_ratio_fails(config):
    image = with_ring((200, 200, 200, 255), (139, 139, 139, 128))  # 0.695 < 0.7
    assert not quality.dark_outline(image, config.quality).ok


def test_a_dark_body_has_no_dark_outline_against_itself(config):
    image = with_ring((30, 30, 30, 255), (28, 28, 28, 128))
    assert quality.dark_outline(image, config.quality).ok


def test_a_hard_edge_without_partial_alpha_has_no_edge_pixels(config):
    image = paint(blank(), 8, 8, 23, 23, (200, 200, 200, 255))
    result = quality.dark_outline(image, config.quality)
    assert result.ok
    assert result.value == 0.0


def test_a_faint_pixel_far_from_the_body_is_not_an_edge(config):
    image = with_ring((200, 200, 200, 255), (200, 200, 200, 128))
    image[1, 1] = (0, 0, 0, 128)  # a speck of noise with no opaque neighbour
    assert quality.dark_outline(image, config.quality).value == 0.0


def test_the_fraction_counts_only_the_dark_edge_pixels(config):
    image = with_ring((200, 200, 200, 255), (200, 200, 200, 128))
    for x in range(8, 16):
        image[7, x] = (0, 0, 0, 128)  # eight dark pixels in the top ring
    result = quality.dark_outline(image, config.quality)
    ring = 18 * 18 - 16 * 16
    assert result.value == pytest.approx(8 / ring)
    assert not result.ok


def test_a_small_share_of_dark_edge_pixels_is_allowed(config):
    image = with_ring((200, 200, 200, 255), (200, 200, 200, 128))
    for x in range(8, 11):
        image[7, x] = (0, 0, 0, 128)  # 3 / 64 = 0.047
    assert quality.dark_outline(image, config.quality).ok


def test_the_ratio_comes_from_the_configuration(config):
    image = with_ring((200, 200, 200, 255), (150, 150, 150, 128))
    q = dataclasses.replace(config.quality, outline_luminance_ratio=0.9)
    assert not quality.dark_outline(image, q).ok


def test_the_edge_alpha_range_comes_from_the_configuration(config):
    image = with_ring((200, 200, 200, 255), (0, 0, 0, 128))
    q = dataclasses.replace(config.quality, outline_alpha_min=140, outline_alpha_max=200)
    assert quality.dark_outline(image, q).value == 0.0


def test_an_empty_image_has_no_outline(config):
    result = quality.dark_outline(blank(), config.quality)
    assert result.ok
    assert result.value == 0.0


@pytest.mark.parametrize("function", [quality.flat_blocks, quality.dark_outline])
def test_the_new_checks_refuse_images_that_are_not_rgba(config, function):
    with pytest.raises(ExportError) as raised:
        function(np.zeros((8, 8), dtype=np.uint8), config.quality)
    assert raised.value.code == "image.invalid"
