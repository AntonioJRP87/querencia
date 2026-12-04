"""A slow, plain reference implementation of the PNG pieces the tests need.

It is written independently of sprite_export.png_io (simple Python loops, one
byte at a time) so that the tool's reader and writer are checked against
something that does not share their code.
"""
import struct
import zlib

import numpy as np

SIGNATURE = b"\x89PNG\r\n\x1a\n"
BPP = 4


def chunk(kind: bytes, data: bytes, *, crc: int | None = None) -> bytes:
    if crc is None:
        crc = zlib.crc32(kind + data) & 0xFFFFFFFF
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", crc)


def _paeth(a: int, b: int, c: int) -> int:
    p = a + b - c
    pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
    if pa <= pb and pa <= pc:
        return a
    return b if pb <= pc else c


def _predictor(ftype: int, a: int, b: int, c: int) -> int:
    return {0: 0, 1: a, 2: b, 3: (a + b) // 2, 4: _paeth(a, b, c)}[ftype]


def filter_row(ftype: int, row: list[int], prev: list[int]) -> list[int]:
    out = []
    for i, x in enumerate(row):
        a = row[i - BPP] if i >= BPP else 0
        b = prev[i]
        c = prev[i - BPP] if i >= BPP else 0
        out.append((x - _predictor(ftype, a, b, c)) & 255)
    return out


def unfilter_row(ftype: int, filtered: list[int], prev: list[int]) -> list[int]:
    out: list[int] = []
    for i, x in enumerate(filtered):
        a = out[i - BPP] if i >= BPP else 0
        b = prev[i]
        c = prev[i - BPP] if i >= BPP else 0
        out.append((x + _predictor(ftype, a, b, c)) & 255)
    return out


def build_png(
    image: np.ndarray,
    *,
    filters: int | list[int] = 0,
    color_type: int = 6,
    bit_depth: int = 8,
    interlace: int = 0,
    idat_parts: int = 1,
    extra_chunks_before_idat: list[bytes] | None = None,
    include_iend: bool = True,
    ihdr_crc: int | None = None,
) -> bytes:
    """A PNG of an RGBA uint8 image whose rows use the given filter types."""
    height, width, _ = image.shape
    rows = [list(map(int, image[y].reshape(-1))) for y in range(height)]
    if isinstance(filters, int):
        filters = [filters] * height
    raw = bytearray()
    prev = [0] * (width * BPP)
    for y, row in enumerate(rows):
        raw.append(filters[y])
        raw.extend(filter_row(filters[y], row, prev))
        prev = row
    compressed = zlib.compress(bytes(raw))
    ihdr = struct.pack(">IIBBBBB", width, height, bit_depth, color_type, 0, 0, interlace)
    out = SIGNATURE + chunk(b"IHDR", ihdr, crc=ihdr_crc)
    for extra in extra_chunks_before_idat or []:
        out += extra
    size = max(1, -(-len(compressed) // idat_parts))
    for start in range(0, len(compressed), size):
        out += chunk(b"IDAT", compressed[start : start + size])
    if include_iend:
        out += chunk(b"IEND", b"")
    return out


def decode(png: bytes) -> np.ndarray:
    """Reference decoder for RGBA 8-bit non-interlaced PNGs."""
    assert png[:8] == SIGNATURE
    pos = 8
    idat = b""
    width = height = 0
    while pos < len(png):
        (length,) = struct.unpack(">I", png[pos : pos + 4])
        kind = png[pos + 4 : pos + 8]
        data = png[pos + 8 : pos + 8 + length]
        pos += 12 + length
        if kind == b"IHDR":
            width, height, depth, ctype, _, _, inter = struct.unpack(">IIBBBBB", data)
            assert (depth, ctype, inter) == (8, 6, 0)
        elif kind == b"IDAT":
            idat += data
    raw = zlib.decompress(idat)
    stride = width * BPP
    assert len(raw) == height * (stride + 1)
    out = np.zeros((height, width, 4), dtype=np.uint8)
    prev = [0] * stride
    for y in range(height):
        base = y * (stride + 1)
        row = unfilter_row(raw[base], list(raw[base + 1 : base + 1 + stride]), prev)
        out[y] = np.array(row, dtype=np.uint8).reshape(width, 4)
        prev = row
    return out


def filter_types_used(png: bytes) -> set[int]:
    """The filter byte of every row of a PNG."""
    pos = 8
    idat = b""
    width = 0
    while pos < len(png):
        (length,) = struct.unpack(">I", png[pos : pos + 4])
        kind = png[pos + 4 : pos + 8]
        data = png[pos + 8 : pos + 8 + length]
        pos += 12 + length
        if kind == b"IHDR":
            width = struct.unpack(">I", data[:4])[0]
        elif kind == b"IDAT":
            idat += data
    raw = zlib.decompress(idat)
    stride = width * BPP + 1
    return {raw[i] for i in range(0, len(raw), stride)}


def random_image(width: int, height: int, seed: int = 1) -> np.ndarray:
    rng = np.random.default_rng(seed)
    return rng.integers(0, 256, size=(height, width, 4), dtype=np.uint8)


def gradient_image(width: int, height: int) -> np.ndarray:
    xs = np.arange(width, dtype=np.uint16)
    ys = np.arange(height, dtype=np.uint16)
    image = np.zeros((height, width, 4), dtype=np.uint8)
    image[..., 0] = (xs[None, :] * 3 % 256).astype(np.uint8)
    image[..., 1] = (ys[:, None] * 2 % 256).astype(np.uint8)
    image[..., 2] = ((xs[None, :] + ys[:, None]) % 256).astype(np.uint8)
    image[..., 3] = 255
    return image
