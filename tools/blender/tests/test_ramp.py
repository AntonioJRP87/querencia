"""The ramp of a tinted layer (spec 010, RF-14), the same rule as the
`RampSampler` of the game: checked against the vector shared with Dart."""
import json
from pathlib import Path

import numpy as np
import pytest

from sprite_export import ramp
from sprite_export.errors import ExportError

VECTOR = Path(__file__).resolve().parents[3] / "test" / "fixtures" / "player" / "ramp_vector.json"

THREE = [(0, 0, 0), (100, 50, 200), (255, 255, 255)]


def test_the_vector_is_the_one_dart_reads():
    assert VECTOR.is_file()
    assert json.loads(VECTOR.read_text(encoding="utf-8"))["rule"] == "spec 010 RF-14"


def test_gives_the_colours_of_the_shared_vector():
    cases = json.loads(VECTOR.read_text(encoding="utf-8"))["cases"]
    assert len(cases) == 144
    for case in cases:
        got = ramp.color_at(case["luminance"], case["colors"])
        assert got == pytest.approx(tuple(case["expected"]), abs=1e-9), case


def test_the_ends_are_the_first_and_the_last_colours():
    assert ramp.color_at(0.0, THREE) == (0.0, 0.0, 0.0)
    assert ramp.color_at(1.0, THREE) == (255.0, 255.0, 255.0)


def test_the_middle_of_a_ramp_of_three_is_its_second_colour():
    assert ramp.color_at(0.5, THREE) == (100.0, 50.0, 200.0)


def test_between_two_colours_it_is_their_straight_mix():
    assert ramp.color_at(0.25, THREE) == pytest.approx((50.0, 25.0, 100.0))


@pytest.mark.parametrize(("luminance", "end"), [(-0.5, 0.0), (1.5, 1.0)])
def test_a_luminance_outside_0_to_1_is_clamped(luminance, end):
    assert ramp.color_at(luminance, THREE) == ramp.color_at(end, THREE)


@pytest.mark.parametrize(
    "colors",
    [[], [(0, 0, 0)], [(0, 0, 0), (1, 2)], [(0, 0, 0), (0, 0, 256)], [(0, 0, 0), (0, -1, 0)]],
)
def test_a_ramp_needs_two_or_more_colours_of_0_to_255(colors):
    with pytest.raises(ExportError) as raised:
        ramp.color_at(0.5, colors)
    assert raised.value.code == "ramp.invalid"


def test_a_luminance_that_is_not_a_number_is_an_error():
    with pytest.raises(ExportError) as raised:
        ramp.color_at(float("nan"), THREE)
    assert raised.value.code == "ramp.invalid"


# ---- tinting an image ---------------------------------------------------------------------------


def grey(value, alpha):
    return np.array([[[value, value, value, alpha]]], dtype=np.uint8)


def test_tinting_maps_each_grey_to_its_colour_and_keeps_the_alpha():
    image = np.concatenate([grey(0, 255), grey(128, 255), grey(255, 90)], axis=1)

    tinted = ramp.tint(image, THREE)

    assert tinted.dtype == np.uint8
    assert tinted.shape == image.shape
    expected_middle = np.rint(np.array(ramp.color_at(128 / 255, THREE)))
    assert tinted[0, 0].tolist() == [0, 0, 0, 255]
    assert tinted[0, 1, :3].tolist() == expected_middle.astype(int).tolist()
    assert tinted[0, 2].tolist() == [255, 255, 255, 90]


def test_a_transparent_pixel_stays_transparent():
    tinted = ramp.tint(grey(200, 0), THREE)
    assert tinted.tolist() == [[[0, 0, 0, 0]]]


def test_tinting_reads_the_grey_as_the_shader_does_from_premultiplied_pixels():
    # The shader gets r × a and a, and takes the luminance as their quotient:
    # with straight alpha the luminance is the grey itself, whatever the alpha.
    half = ramp.tint(grey(128, 128), THREE)
    full = ramp.tint(grey(128, 255), THREE)
    assert half[0, 0, :3].tolist() == full[0, 0, :3].tolist()


def test_tinting_does_not_change_its_input():
    image = grey(128, 255)
    before = image.copy()
    ramp.tint(image, THREE)
    assert np.array_equal(image, before)


def test_tinting_needs_an_rgba_image():
    with pytest.raises(ExportError):
        ramp.tint(np.zeros((2, 2, 3), dtype=np.uint8), THREE)


def test_tinting_a_whole_image_gives_the_same_as_each_pixel():
    values = np.arange(256, dtype=np.uint8).reshape(16, 16)
    image = np.stack([values, values, values, np.full_like(values, 255)], axis=-1)

    tinted = ramp.tint(image, THREE)

    for value in (0, 1, 63, 64, 127, 191, 254, 255):
        y, x = divmod(value, 16)
        wanted = np.rint(np.array(ramp.color_at(value / 255, THREE))).astype(int)
        assert tinted[y, x, :3].tolist() == wanted.tolist()
