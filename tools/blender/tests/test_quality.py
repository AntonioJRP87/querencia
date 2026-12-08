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
