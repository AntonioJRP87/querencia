import pytest

from sprite_export import render_box
from sprite_export.errors import ExportError
from sprite_export.render_box import RenderBox


def test_the_box_holds_the_points_with_the_margin():
    box = render_box.box_from_points([(100.2, 200.7), (300.9, 400.1)], canvas=1024, margin=64)
    # floor of the minimum, ceiling of the maximum, then the margin
    assert box == RenderBox(100 - 64, 200 - 64, 301 + 64, 401 + 64, 1024)


def test_the_box_is_cut_to_the_canvas():
    box = render_box.box_from_points([(10, 20), (1020, 1010)], canvas=1024, margin=64)
    assert box == RenderBox(0, 0, 1024, 1024, 1024)


def test_points_outside_the_canvas_give_a_cut_box():
    box = render_box.box_from_points([(-500, 300), (-300, 400)], canvas=1024, margin=64)
    assert box.empty


def test_a_point_on_an_exact_pixel_edge_is_inside_with_zero_margin():
    box = render_box.box_from_points([(5.0, 6.0), (9.0, 12.0)], canvas=64, margin=0)
    assert box == RenderBox(5, 6, 9, 12, 64) and box.width == 4 and box.height == 6


def test_a_single_point_has_a_box_of_one_pixel_plus_margin():
    box = render_box.box_from_points([(10.5, 10.5)], canvas=64, margin=2)
    assert box == RenderBox(8, 8, 13, 13, 64)


def test_no_points_is_an_error():
    with pytest.raises(ExportError) as error:
        render_box.box_from_points([], canvas=64, margin=2)
    assert error.value.code == "render_box.no_points"


@pytest.mark.parametrize("canvas,margin", [(0, 1), (-4, 1), (64, -1)])
def test_a_wrong_canvas_or_margin_is_an_error(canvas, margin):
    with pytest.raises(ExportError) as error:
        render_box.box_from_points([(1, 1)], canvas=canvas, margin=margin)
    assert error.value.code == "render_box.invalid"


@pytest.mark.parametrize("point", [(float("nan"), 1.0), (1.0, float("inf"))])
def test_a_point_that_is_not_finite_is_an_error(point):
    with pytest.raises(ExportError) as error:
        render_box.box_from_points([point], canvas=64, margin=2)
    assert error.value.code == "render_box.invalid"


def test_the_border_render_fractions_are_in_the_unit_square():
    box = RenderBox(256, 128, 768, 640, 1024)
    assert box.border_fractions() == (0.25, 1 - 640 / 1024, 0.75, 1 - 128 / 1024)


def test_contains_an_alpha_box_inside_and_on_the_edge():
    box = RenderBox(10, 10, 50, 40, 64)
    assert box.contains((10, 10, 50, 40))
    assert box.contains((20, 20, 30, 30))
    assert not box.contains((9, 20, 30, 30))
    assert not box.contains((20, 20, 51, 30))
    assert not box.contains((20, 20, 30, 41))
    assert not box.contains((20, 9, 30, 30))


def test_an_empty_frame_is_contained_by_any_box():
    assert RenderBox(10, 10, 50, 40, 64).contains(None)


def test_the_spill_is_how_far_the_drawing_leaves_the_box():
    box = RenderBox(10, 10, 50, 40, 64)
    assert box.spill((20, 20, 30, 30)) == 0
    assert box.spill((5, 20, 30, 30)) == 5
    assert box.spill((20, 20, 58, 47)) == 8
    assert box.spill(None) == 0


def test_the_box_area_fraction():
    assert RenderBox(0, 0, 32, 32, 64).area_fraction == 0.25
    assert RenderBox(0, 0, 0, 0, 64).area_fraction == 0


# ---- a drawing cut by the box -------------------------------------------------


def painted(canvas=64):
    import numpy as np

    return np.zeros((canvas, canvas, 4), dtype=np.uint8)


def test_a_drawing_inside_the_box_is_not_cut():
    image = painted()
    image[20:30, 20:30, 3] = 255
    assert render_box.clipped_sides(image, RenderBox(10, 10, 40, 40, 64), 0.05) == ()


@pytest.mark.parametrize(
    "paint,side",
    [((10, 11, 20, 30), "top"), ((39, 40, 20, 30), "bottom"), ((20, 30, 10, 11), "left"), ((20, 30, 39, 40), "right")],
)
def test_a_drawing_on_the_edge_of_the_box_is_cut_on_that_side(paint, side):
    image = painted()
    y0, y1, x0, x1 = paint
    image[y0:y1, x0:x1, 3] = 255
    assert render_box.clipped_sides(image, RenderBox(10, 10, 40, 40, 64), 0.05) == (side,)


def test_the_edge_of_the_canvas_is_not_a_cut():
    image = painted()
    image[0:5, 0:30, 3] = 255
    assert render_box.clipped_sides(image, RenderBox(0, 0, 40, 40, 64), 0.05) == ()


def test_alpha_noise_under_the_floor_is_not_a_cut():
    image = painted()
    image[10, 10:40, 3] = 5  # 5/255 is under a floor of 0.05
    assert render_box.clipped_sides(image, RenderBox(10, 10, 40, 40, 64), 0.05) == ()


def test_a_floor_of_zero_counts_any_painted_pixel():
    image = painted()
    image[10, 20, 3] = 1
    assert render_box.clipped_sides(image, RenderBox(10, 10, 40, 40, 64), 0.0) == ("top",)


def test_an_empty_box_cuts_nothing():
    assert render_box.clipped_sides(painted(), RenderBox(0, 0, 0, 0, 64), 0.05) == ()
