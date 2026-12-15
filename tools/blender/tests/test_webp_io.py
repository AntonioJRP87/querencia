import numpy as np
import pytest

from sprite_export import webp_io
from sprite_export.errors import ExportError


def picture(seed=1, size=(24, 40)):
    rng = np.random.default_rng(seed)
    image = rng.integers(0, 256, size=(*size, 4), dtype=np.uint8)
    image[: size[0] // 2, : size[1] // 2, 3] = 0  # a transparent corner with colour under it
    return image


def test_the_lossless_round_trip_keeps_every_byte_including_colour_under_alpha_zero(tmp_path):
    image = picture()
    path = tmp_path / "a.webp"
    path.write_bytes(webp_io.encode_lossless(image))
    assert np.array_equal(webp_io.read_webp(path), image)


def test_the_same_picture_gives_the_same_bytes():
    assert webp_io.encode_lossless(picture()) == webp_io.encode_lossless(picture())


def test_a_flat_picture_is_much_smaller_than_the_raw_pixels():
    image = np.zeros((256, 256, 4), dtype=np.uint8)
    assert len(webp_io.encode_lossless(image)) < image.nbytes // 50


@pytest.mark.parametrize("bad", [np.zeros((4, 4, 3), dtype=np.uint8), np.zeros((4, 4, 4), dtype=np.float32)])
def test_only_rgba_8_bit_arrays_are_accepted(bad):
    with pytest.raises(ExportError) as error:
        webp_io.encode_lossless(bad)
    assert error.value.code == "image.invalid"


def test_a_missing_file_is_an_error(tmp_path):
    with pytest.raises(ExportError) as error:
        webp_io.read_webp(tmp_path / "none.webp")
    assert error.value.code == "webp.unreadable"


def test_a_file_that_is_not_a_webp_is_an_error(tmp_path):
    path = tmp_path / "bad.webp"
    path.write_bytes(b"not an image at all")
    with pytest.raises(ExportError) as error:
        webp_io.read_webp(path)
    assert error.value.code == "webp.corrupt"


def test_the_pixels_are_rgba_even_if_the_file_has_no_alpha(tmp_path):
    from PIL import Image

    path = tmp_path / "rgb.webp"
    Image.new("RGB", (4, 3), (10, 20, 30)).save(path, "WEBP", lossless=True)
    read = webp_io.read_webp(path)
    assert read.shape == (3, 4, 4) and tuple(read[0, 0]) == (10, 20, 30, 255)


def test_a_png_with_the_name_of_a_webp_is_an_error(tmp_path):
    from sprite_export import png_io

    path = tmp_path / "png.webp"
    png_io.write_png(path, picture())
    with pytest.raises(ExportError) as error:
        webp_io.read_webp(path)
    assert error.value.code == "webp.corrupt"
