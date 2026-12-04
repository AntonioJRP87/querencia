import numpy as np
import pytest

from png_reference import (
    SIGNATURE,
    build_png,
    chunk,
    decode,
    filter_types_used,
    gradient_image,
    random_image,
)
from sprite_export import png_io
from sprite_export.errors import ExitCode, ExportError


# ---- round trip -----------------------------------------------------------


@pytest.mark.parametrize("size", [(1, 1), (3, 5), (64, 48), (7, 1), (1, 9)])
def test_encode_then_decode_gives_the_same_pixels(size):
    image = random_image(*size)
    assert np.array_equal(png_io.decode_png(png_io.encode_png(image)), image)


def test_alpha_zero_full_and_partial_survive_without_changing_colour():
    image = np.zeros((2, 3, 4), dtype=np.uint8)
    image[0, 0] = (10, 20, 30, 0)
    image[0, 1] = (40, 50, 60, 255)
    image[0, 2] = (70, 80, 90, 128)
    image[1, 0] = (255, 255, 255, 1)
    image[1, 1] = (0, 0, 0, 254)
    image[1, 2] = (1, 2, 3, 7)
    assert np.array_equal(png_io.decode_png(png_io.encode_png(image)), image)


def test_the_decoded_image_is_a_writable_uint8_array():
    decoded = png_io.decode_png(png_io.encode_png(random_image(4, 4)))
    assert decoded.dtype == np.uint8
    assert decoded.shape == (4, 4, 4)
    decoded[0, 0, 0] = 1  # must not raise


def test_the_writer_output_is_read_by_the_independent_reference():
    image = random_image(33, 17, seed=5)
    assert np.array_equal(decode(png_io.encode_png(image)), image)


def test_the_writer_output_for_a_smooth_image_is_read_by_the_reference():
    image = gradient_image(40, 30)
    assert np.array_equal(decode(png_io.encode_png(image)), image)


def test_files_round_trip(tmp_path):
    image = random_image(20, 10, seed=3)
    path = tmp_path / "frame.png"
    png_io.write_png(path, image)
    assert path.read_bytes().startswith(SIGNATURE)
    assert np.array_equal(png_io.read_png(path), image)


def test_writing_twice_gives_identical_bytes():
    image = random_image(16, 16, seed=9)
    assert png_io.encode_png(image) == png_io.encode_png(image)


def test_the_writer_picks_filters_to_make_smooth_images_smaller():
    image = gradient_image(64, 64)
    adaptive = png_io.encode_png(image)
    unfiltered = build_png(image, filters=0)
    assert len(adaptive) < len(unfiltered)
    assert filter_types_used(adaptive) - {0}, "expected rows using a real filter"


def test_a_transparent_image_stays_tiny():
    assert len(png_io.encode_png(np.zeros((512, 512, 4), dtype=np.uint8))) < 2000


# ---- reading every filter type -------------------------------------------


@pytest.mark.parametrize("filter_type", [0, 1, 2, 3, 4], ids=["none", "sub", "up", "average", "paeth"])
def test_each_png_filter_is_read_correctly(filter_type):
    image = random_image(11, 9, seed=filter_type + 20)
    png = build_png(image, filters=filter_type)
    assert np.array_equal(png_io.decode_png(png), image)


def test_rows_with_different_filters_in_one_image():
    image = random_image(13, 10, seed=7)
    png = build_png(image, filters=[0, 1, 2, 3, 4, 4, 3, 2, 1, 0])
    assert np.array_equal(png_io.decode_png(png), image)


def test_a_bigger_image_with_paeth_rows_is_read_in_reasonable_time():
    image = random_image(128, 128, seed=2)
    png = build_png(image, filters=4)
    assert np.array_equal(png_io.decode_png(png), image)


def test_ancillary_chunks_are_ignored():
    image = random_image(5, 4, seed=4)
    png = build_png(
        image,
        extra_chunks_before_idat=[chunk(b"tEXt", b"Software\x00Blender"), chunk(b"gAMA", b"\x00\x01\x86\xa0")],
    )
    assert np.array_equal(png_io.decode_png(png), image)


def test_the_image_data_may_be_split_in_several_idat_chunks():
    image = random_image(30, 30, seed=6)
    png = build_png(image, idat_parts=5)
    assert np.array_equal(png_io.decode_png(png), image)


# ---- errors ----------------------------------------------------------------


def test_a_missing_file_is_an_error(tmp_path):
    with pytest.raises(ExportError) as raised:
        png_io.read_png(tmp_path / "nope.png")
    assert raised.value.code == "png.unreadable"
    assert raised.value.exit_code == ExitCode.RENDER


def test_bytes_that_are_not_a_png_are_corrupt():
    with pytest.raises(ExportError) as raised:
        png_io.decode_png(b"GIF89a not a png")
    assert raised.value.code == "png.corrupt"


@pytest.mark.parametrize(
    "options",
    [
        {"color_type": 2},  # RGB
        {"color_type": 0},  # grey
        {"color_type": 3},  # palette
        {"bit_depth": 16},
        {"interlace": 1},
    ],
    ids=["rgb", "grey", "palette", "16 bit", "interlaced"],
)
def test_png_variants_other_than_rgba_8_bit_are_unsupported(options):
    png = build_png(random_image(3, 3), **options)
    with pytest.raises(ExportError) as raised:
        png_io.decode_png(png)
    assert raised.value.code == "png.unsupported"


def test_a_wrong_checksum_is_corrupt():
    png = build_png(random_image(3, 3), ihdr_crc=12345)
    with pytest.raises(ExportError) as raised:
        png_io.decode_png(png)
    assert raised.value.code == "png.corrupt"


def test_truncated_data_is_corrupt():
    png = build_png(random_image(8, 8))
    with pytest.raises(ExportError) as raised:
        png_io.decode_png(png[: len(png) // 2])
    assert raised.value.code == "png.corrupt"


def test_a_png_without_iend_is_corrupt():
    png = build_png(random_image(3, 3), include_iend=False)
    with pytest.raises(ExportError) as raised:
        png_io.decode_png(png)
    assert raised.value.code == "png.corrupt"


def test_a_png_without_image_data_is_corrupt():
    from png_reference import SIGNATURE as signature
    import struct

    ihdr = struct.pack(">IIBBBBB", 2, 2, 8, 6, 0, 0, 0)
    png = signature + chunk(b"IHDR", ihdr) + chunk(b"IEND", b"")
    with pytest.raises(ExportError) as raised:
        png_io.decode_png(png)
    assert raised.value.code == "png.corrupt"


def test_image_data_of_the_wrong_length_is_corrupt():
    import struct
    import zlib

    ihdr = struct.pack(">IIBBBBB", 4, 4, 8, 6, 0, 0, 0)
    png = (
        SIGNATURE
        + chunk(b"IHDR", ihdr)
        + chunk(b"IDAT", zlib.compress(b"\x00" * 10))
        + chunk(b"IEND", b"")
    )
    with pytest.raises(ExportError) as raised:
        png_io.decode_png(png)
    assert raised.value.code == "png.corrupt"


@pytest.mark.parametrize(
    "image",
    [
        np.zeros((4, 4, 3), dtype=np.uint8),
        np.zeros((4, 4, 4), dtype=np.float32),
        np.zeros((4, 4), dtype=np.uint8),
        np.zeros((0, 4, 4), dtype=np.uint8),
        np.zeros((4, 0, 4), dtype=np.uint8),
        [[0, 0, 0, 0]],
    ],
    ids=["rgb", "float", "2d", "no rows", "no columns", "list"],
)
def test_encoding_something_that_is_not_an_rgba_uint8_image_is_an_error(image):
    with pytest.raises(ExportError) as raised:
        png_io.encode_png(image)
    assert raised.value.code == "image.invalid"


def test_writing_into_a_missing_folder_is_an_error(tmp_path):
    with pytest.raises(ExportError) as raised:
        png_io.write_png(tmp_path / "missing" / "frame.png", random_image(2, 2))
    assert raised.value.code == "png.unwritable"
    assert raised.value.exit_code == ExitCode.RENDER


# ---- more corrupt files ----------------------------------------------------


def _png_with(ihdr: bytes, *chunks: bytes) -> bytes:
    return SIGNATURE + chunk(b"IHDR", ihdr) + b"".join(chunks) + chunk(b"IEND", b"")


def _decode_error(png: bytes) -> ExportError:
    with pytest.raises(ExportError) as raised:
        png_io.decode_png(png)
    return raised.value


def test_a_file_cut_inside_a_chunk_header_is_corrupt():
    assert _decode_error(SIGNATURE + b"\x00\x00\x00").code == "png.corrupt"


def test_a_png_whose_first_chunk_is_not_the_header_is_corrupt():
    import zlib

    png = SIGNATURE + chunk(b"IDAT", zlib.compress(b"\x00" * 5)) + chunk(b"IEND", b"")
    assert _decode_error(png).code == "png.corrupt"


@pytest.mark.parametrize(
    "ihdr_fields",
    [(2, 2, 8, 6, 1, 0, 0), (2, 2, 8, 6, 0, 1, 0), (0, 2, 8, 6, 0, 0, 0), (2, 0, 8, 6, 0, 0, 0)],
    ids=["compression", "filter method", "zero width", "zero height"],
)
def test_an_invalid_header_is_corrupt(ihdr_fields):
    import struct
    import zlib

    ihdr = struct.pack(">IIBBBBB", *ihdr_fields)
    png = _png_with(ihdr, chunk(b"IDAT", zlib.compress(b"\x00" * 10)))
    assert _decode_error(png).code == "png.corrupt"


def test_image_data_that_zlib_cannot_read_is_corrupt():
    import struct

    ihdr = struct.pack(">IIBBBBB", 2, 2, 8, 6, 0, 0, 0)
    png = _png_with(ihdr, chunk(b"IDAT", b"this is not zlib data"))
    assert _decode_error(png).code == "png.corrupt"


def test_a_filter_type_that_does_not_exist_is_corrupt():
    import struct
    import zlib

    ihdr = struct.pack(">IIBBBBB", 1, 1, 8, 6, 0, 0, 0)
    png = _png_with(ihdr, chunk(b"IDAT", zlib.compress(bytes([7]) + b"\x00" * 4)))
    assert _decode_error(png).code == "png.corrupt"
