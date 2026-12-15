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


# ---- frame jump ---------------------------------------------------------


def solid(value, alpha=255, size=8):
    image = np.zeros((size, size, 4), dtype=np.uint8)
    image[:, :, :3] = value
    image[:, :, 3] = alpha
    return image


def test_the_jump_between_equal_frames_is_zero():
    assert quality.frame_jump(solid(100), solid(100)) == 0.0


def test_the_jump_is_the_mean_absolute_rgb_difference():
    assert quality.frame_jump(solid(100), solid(110)) == pytest.approx(10.0)


def test_the_jump_averages_the_channels():
    a = solid(100)
    b = solid(100)
    b[:, :, 0] = 130  # only red changes: (30 + 0 + 0) / 3
    assert quality.frame_jump(a, b) == pytest.approx(10.0)


def test_pixels_transparent_in_both_frames_do_not_count():
    a = solid(100)
    b = solid(110)
    a[:4] = 0
    b[:4] = 0
    assert quality.frame_jump(a, b) == pytest.approx(10.0)


def test_the_jump_is_weighted_by_the_larger_alpha():
    a = solid(100, alpha=255)
    b = solid(100, alpha=255)
    a[:4, :, :3] = 100
    b[:4, :, :3] = 120  # half the pixels change by 20
    b[4:, :, 3] = 0
    a[4:, :, 3] = 0  # the other half is transparent in both
    assert quality.frame_jump(a, b) == pytest.approx(20.0)


def test_a_pixel_that_appears_counts_with_its_alpha():
    a = blank(4, 1)
    b = blank(4, 1)
    b[0, 0] = (90, 90, 90, 255)
    assert quality.frame_jump(a, b) == pytest.approx(90.0)


def test_two_empty_frames_have_no_jump():
    assert quality.frame_jump(blank(), blank()) == 0.0


def test_frames_of_different_sizes_are_an_error():
    with pytest.raises(ExportError) as raised:
        quality.frame_jump(solid(1, size=8), solid(1, size=9))
    assert raised.value.code == "quality.shape_mismatch"


# ---- loop check ---------------------------------------------------------


def ramp(values):
    return [solid(v) for v in values]


def test_a_smooth_loop_passes(config):
    # 100, 104, 108, 104: the closing jump (104 -> 100) is 4, like the others
    result = quality.loop_check(ramp([100, 104, 108, 104]), config.quality)
    assert result.name == "loop_jump"
    assert result.ok
    assert result.value == pytest.approx(4.0)
    assert result.limit == pytest.approx(6.0)  # 1.5 x the largest consecutive jump
    assert not result.details


def test_a_loop_with_a_jerk_fails(config):
    result = quality.loop_check(ramp([100, 104, 108, 112]), config.quality)
    assert not result.ok
    assert result.value == pytest.approx(12.0)
    assert result.limit == pytest.approx(6.0)
    assert result.details


def test_the_closing_jump_may_reach_the_limit_exactly(config):
    result = quality.loop_check(ramp([100, 104, 108, 100 + 6]), config.quality)
    # consecutive jumps 4, 4, 2; closing 6 = 1.5 x 4
    assert result.value == pytest.approx(6.0)
    assert result.ok


def test_a_nearly_static_rest_passes_thanks_to_the_floor(config):
    # each frame changes one more pixel: consecutive jumps of 1/64 and a closing
    # jump of 3/64, over 1.5 x 1/64 but far under 1.5 x the floor of 0.5
    frames = [solid(100) for _ in range(4)]
    for index in range(1, 4):
        for pixel in range(index):
            frames[index][0, pixel, :3] = 101
    result = quality.loop_check(frames, config.quality)
    assert result.value == pytest.approx(3 / 64)
    assert result.limit == pytest.approx(0.75)
    assert result.ok


def test_the_floor_has_a_limit_too(config):
    # steps of 0.5 each (half the pixels change by 1): the closing jump of 1.5
    # is over 1.5 x the floor of 0.5, so a slow drift is not accepted
    frames = [solid(100) for _ in range(4)]
    frames[1][:4, :, :3] = 101
    frames[2][:, :, :3] = 101
    frames[3][:, :, :3] = 101
    frames[3][:4, :, :3] = 102
    result = quality.loop_check(frames, config.quality)
    assert result.value == pytest.approx(1.5)
    assert result.limit == pytest.approx(0.75)
    assert not result.ok


def test_two_frames_have_a_defined_result(config):
    result = quality.loop_check(ramp([100, 110]), config.quality)
    assert result.ok  # the closing jump equals the only consecutive jump
    assert result.value == pytest.approx(10.0)
    assert result.limit == pytest.approx(15.0)


def test_one_frame_is_a_static_loop(config):
    result = quality.loop_check(ramp([100]), config.quality)
    assert result.ok
    assert result.value == 0.0
    assert result.limit == pytest.approx(0.75)


def test_no_frames_is_an_error(config):
    with pytest.raises(ExportError) as raised:
        quality.loop_check([], config.quality)
    assert raised.value.code == "quality.no_frames"


def test_the_ratio_and_the_floor_come_from_the_configuration(config):
    q = dataclasses.replace(config.quality, loop_jump_ratio=3.0, loop_jump_floor=2.0)
    result = quality.loop_check(ramp([100, 104, 108, 112]), q)  # closing 12, limit 3 x 4
    assert result.ok
    assert result.limit == pytest.approx(12.0)
    q = dataclasses.replace(q, loop_jump_floor=10.0)
    assert quality.loop_check(ramp([100, 100, 100, 100]), q).limit == pytest.approx(30.0)


# ---- ratio in range -----------------------------------------------------


def test_a_value_inside_the_range_passes():
    result = quality.ratio_in_range("dog_height", 0.6, (0.5, 0.7))
    assert result.name == "dog_height"
    assert result.ok
    assert result.value == 0.6
    assert not result.details


def test_the_bounds_are_included():
    assert quality.ratio_in_range("x", 0.5, (0.5, 0.7)).ok
    assert quality.ratio_in_range("x", 0.7, (0.5, 0.7)).ok


def test_a_value_under_the_range_fails_with_the_low_bound():
    result = quality.ratio_in_range("dog_height", 0.45, (0.5, 0.7))
    assert not result.ok
    assert result.limit == 0.5
    assert "0.45" in result.details[0]


def test_a_value_over_the_range_fails_with_the_high_bound():
    result = quality.ratio_in_range("dog_height", 0.8, (0.5, 0.7))
    assert not result.ok
    assert result.limit == 0.7


@pytest.mark.parametrize("value", [float("nan"), float("inf")])
def test_a_value_that_is_not_finite_fails(value):
    assert not quality.ratio_in_range("x", value, (0.5, 0.7)).ok


def test_the_model_ranges_are_read_from_the_configuration(config):
    q = config.quality
    assert quality.ratio_in_range("dog_height", 0.6, q.dog_height_tiles).ok
    assert quality.ratio_in_range("hen_height", 0.5, q.hen_height_tiles).ok
    assert quality.ratio_in_range("dog_head_ratio", 0.35, q.dog_head_ratio).ok
    assert quality.ratio_in_range("dog_leg_ratio", 0.55, q.dog_leg_ratio).ok
    assert not quality.ratio_in_range("dog_head_ratio", 0.25, q.dog_head_ratio).ok


def test_pure_pixels_up_to_the_allowed_number_pass(config):
    import dataclasses

    image = paint(blank(), 8, 8, 20, 20)
    image[10, 10] = (0, 0, 0, 255)
    image[11, 10] = (255, 255, 255, 255)
    loose = dataclasses.replace(config.quality, pure_pixels_max=2)
    result = quality.pure_pixels(image, loose)
    assert result.ok and result.value == 2 and result.limit == 2 and not result.details
    tight = dataclasses.replace(config.quality, pure_pixels_max=1)
    assert not quality.pure_pixels(image, tight).ok
