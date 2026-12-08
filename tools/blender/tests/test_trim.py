import numpy as np
import pytest

from sprite_export import trim
from sprite_export.errors import ExitCode, ExportError


def canvas(width=16, height=12):
    return np.zeros((height, width, 4), dtype=np.uint8)


def paint(image, x0, y0, x1, y1, rgba=(200, 100, 50, 255)):
    image[y0:y1, x0:x1] = rgba
    return image


# ---- alpha box --------------------------------------------------------------


def test_the_box_of_a_painted_rectangle():
    image = paint(canvas(), 3, 2, 8, 6)
    assert trim.alpha_box(image) == (3, 2, 8, 6)


def test_a_single_pixel_box():
    image = canvas()
    image[5, 7] = (1, 2, 3, 255)
    assert trim.alpha_box(image) == (7, 5, 8, 6)


def test_an_alpha_of_one_counts_as_painted():
    image = canvas()
    image[4, 4, 3] = 1
    assert trim.alpha_box(image) == (4, 4, 5, 5)


def test_colour_without_alpha_does_not_count():
    image = canvas()
    image[4, 4] = (255, 255, 255, 0)
    assert trim.alpha_box(image) is None


def test_a_transparent_canvas_has_no_box():
    assert trim.alpha_box(canvas()) is None


def test_the_box_of_a_full_canvas_is_the_canvas():
    image = paint(canvas(16, 12), 0, 0, 16, 12)
    assert trim.alpha_box(image) == (0, 0, 16, 12)


@pytest.mark.parametrize(
    "image",
    [
        np.zeros((4, 4, 3), dtype=np.uint8),
        np.zeros((4, 4, 4), dtype=np.int16),
        np.zeros((4, 4), dtype=np.uint8),
        "not an image",
    ],
)
def test_something_that_is_not_an_rgba_uint8_image_is_an_error(image):
    with pytest.raises(ExportError) as raised:
        trim.alpha_box(image)
    assert raised.value.code == "image.invalid"


# ---- trimming ---------------------------------------------------------------


def test_trim_crops_to_the_box_and_records_the_offset():
    image = paint(canvas(), 3, 2, 8, 6)
    result = trim.trim_image(image)
    assert not result.empty
    assert result.offset == (3, 2)
    assert result.size == (5, 4)
    assert result.canvas_size == (16, 12)
    assert result.pixels.shape == (4, 5, 4)
    assert np.array_equal(result.pixels, image[2:6, 3:8])


def test_trimmed_pixels_are_a_copy_that_does_not_share_memory_with_the_canvas():
    image = paint(canvas(), 3, 2, 8, 6)
    result = trim.trim_image(image)
    image[2, 3] = (0, 0, 0, 0)
    assert tuple(result.pixels[0, 0]) == (200, 100, 50, 255)


def test_trimming_a_transparent_canvas_gives_an_empty_result():
    result = trim.trim_image(canvas())
    assert result.empty
    assert result.size == (0, 0)
    assert result.offset == (0, 0)
    assert result.pixels.shape == (0, 0, 4)
    assert result.canvas_size == (16, 12)


def test_untrim_puts_the_pixels_back_where_they_were():
    image = paint(canvas(), 3, 2, 8, 6)
    image[3, 4] = (9, 9, 9, 128)
    restored = trim.untrim(trim.trim_image(image))
    assert np.array_equal(restored, image)


def test_untrim_of_an_empty_result_is_a_transparent_canvas():
    restored = trim.untrim(trim.trim_image(canvas(10, 6)))
    assert restored.shape == (6, 10, 4)
    assert not restored.any()


@pytest.mark.parametrize(
    "rect",
    [(0, 5, 4, 8), (12, 5, 16, 8), (5, 0, 8, 3), (5, 9, 8, 12)],
    ids=["left", "right", "top", "bottom"],
)
def test_touching_each_border_is_detected(rect):
    result = trim.trim_image(paint(canvas(16, 12), *rect))
    assert result.touches_border


def test_a_gap_of_one_pixel_to_every_border_is_not_touching():
    result = trim.trim_image(paint(canvas(16, 12), 1, 1, 15, 11))
    assert not result.touches_border


def test_an_empty_result_does_not_touch_the_border():
    assert not trim.trim_image(canvas()).touches_border


# ---- body (RF-13, RF-14) ----------------------------------------------------


def test_a_body_that_fits_is_trimmed():
    result = trim.trim_body(paint(canvas(), 4, 3, 9, 8), "cow_walk_s_000")
    assert result.size == (5, 5)


def test_an_empty_body_aborts_naming_the_frame():
    with pytest.raises(ExportError) as raised:
        trim.trim_body(canvas(), "cow_walk_s_000")
    assert raised.value.code == "trim.empty_body"
    assert raised.value.context["frame"] == "cow_walk_s_000"
    assert raised.value.exit_code == ExitCode.RENDER


@pytest.mark.parametrize("rect", [(0, 5, 4, 8), (12, 5, 16, 8), (5, 0, 8, 3), (5, 9, 8, 12)])
def test_a_body_touching_the_canvas_border_aborts_naming_the_frame(rect):
    with pytest.raises(ExportError) as raised:
        trim.trim_body(paint(canvas(16, 12), *rect), "cow_walk_n_003")
    assert raised.value.code == "trim.body_touches_border"
    assert raised.value.context["frame"] == "cow_walk_n_003"
    assert raised.value.exit_code == ExitCode.RENDER


def test_the_body_keeps_its_colours_untouched():
    image = paint(canvas(), 4, 3, 9, 8, rgba=(12, 34, 56, 200))
    result = trim.trim_body(image, "cow_idle_s_000")
    assert tuple(result.pixels[0, 0]) == (12, 34, 56, 200)


# ---- body alpha noise (spec 007, T7) ------------------------------------------


def test_clean_body_drops_the_alpha_under_the_floor_and_keeps_the_rest():
    image = paint(canvas(), 4, 3, 9, 8, rgba=(12, 34, 56, 200))
    image[0, 0] = (0, 0, 0, 12)  # 12 / 255 = 0.047, noise under 0.05
    image[0, 1] = (9, 9, 9, 13)  # 13 / 255 = 0.051, kept
    cleaned = trim.clean_body(image, 0.05)
    assert tuple(cleaned[0, 0]) == (0, 0, 0, 0)
    assert tuple(cleaned[0, 1]) == (9, 9, 9, 13)
    assert tuple(cleaned[5, 5]) == (12, 34, 56, 200)


def test_clean_body_does_not_change_its_input():
    image = canvas()
    image[2, 2] = (5, 5, 5, 4)
    trim.clean_body(image, 0.05)
    assert image[2, 2, 3] == 4


def test_a_floor_of_zero_keeps_everything():
    image = canvas()
    image[2, 2] = (5, 5, 5, 1)
    assert trim.clean_body(image, 0.0)[2, 2, 3] == 1


def test_noise_on_the_border_is_not_a_body_cut_by_the_canvas():
    image = paint(canvas(), 4, 3, 9, 8)
    image[0, 5] = (0, 0, 0, 3)
    image[11, 15] = (0, 0, 0, 12)
    result = trim.trim_body(image, "dog_idle_s_000", 0.05)
    assert result.size == (5, 5)
    assert result.offset == (4, 3)


def test_without_a_floor_the_same_noise_cuts_the_body():
    image = paint(canvas(), 4, 3, 9, 8)
    image[0, 5] = (0, 0, 0, 3)
    with pytest.raises(ExportError) as raised:
        trim.trim_body(image, "dog_idle_s_000")
    assert raised.value.code == "trim.body_touches_border"


def test_a_body_that_is_only_noise_is_empty():
    image = canvas()
    image[5, 5] = (0, 0, 0, 10)
    with pytest.raises(ExportError) as raised:
        trim.trim_body(image, "dog_idle_s_000", 0.05)
    assert raised.value.code == "trim.empty_body"


# ---- shadow (RF-15, RF-16, RF-24) ---------------------------------------------


def test_a_shadow_loses_its_colour_and_keeps_only_alpha():
    image = paint(canvas(), 4, 3, 9, 8, rgba=(200, 100, 50, 120))
    result, warning = trim.trim_shadow(image, "cow_walk_s_000", 0.03)
    assert warning is None
    assert not result.pixels[..., :3].any()
    assert (result.pixels[..., 3] == 120).all()


def test_the_alpha_floor_zeroes_the_faint_noise_of_the_shadow():
    image = canvas()
    image[5, 5] = (0, 0, 0, 7)  # 7/255 = 0.027 < 0.03 -> noise
    image[5, 6] = (0, 0, 0, 8)  # 8/255 = 0.031 >= 0.03 -> shadow
    cleaned = trim.clean_shadow(image, 0.03)
    assert cleaned[5, 5, 3] == 0
    assert cleaned[5, 6, 3] == 8


def test_clean_shadow_does_not_change_its_input():
    image = paint(canvas(), 4, 3, 9, 8, rgba=(200, 100, 50, 120))
    before = image.copy()
    trim.clean_shadow(image, 0.03)
    assert np.array_equal(image, before)


def test_a_floor_of_zero_keeps_every_alpha():
    image = canvas()
    image[5, 5] = (0, 0, 0, 1)
    assert trim.clean_shadow(image, 0.0)[5, 5, 3] == 1


def test_the_shadow_is_trimmed_after_cleaning():
    image = paint(canvas(), 4, 3, 9, 8, rgba=(0, 0, 0, 120))
    image[0, 0] = (0, 0, 0, 5)  # noise far from the shadow must not widen the box
    result, _ = trim.trim_shadow(image, "cow_walk_s_000", 0.03)
    assert result.offset == (4, 3)
    assert result.size == (5, 5)


def test_an_empty_shadow_is_allowed_and_marked():
    result, warning = trim.trim_shadow(canvas(), "cow_walk_s_000", 0.03)
    assert result.empty
    assert warning is None


def test_a_shadow_with_only_faint_noise_is_empty():
    image = canvas()
    image[5, 5] = (0, 0, 0, 3)
    result, warning = trim.trim_shadow(image, "cow_walk_s_000", 0.03)
    assert result.empty
    assert warning is None


def test_a_shadow_touching_the_border_is_a_warning_naming_the_frame():
    image = paint(canvas(16, 12), 0, 5, 4, 8, rgba=(0, 0, 0, 100))
    result, warning = trim.trim_shadow(image, "cow_walk_w_010", 0.03)
    assert result.touches_border
    assert not result.empty
    assert isinstance(warning, str)
    assert "cow_walk_w_010" in warning
