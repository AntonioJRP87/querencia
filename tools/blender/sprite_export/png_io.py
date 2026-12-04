"""Reads and writes RGBA 8-bit PNG files with zlib and numpy only (spec 006,
RF-25). Pillow is not an approved dependency.

Images are ``numpy`` arrays of shape (height, width, 4) and dtype uint8, with
straight (not premultiplied) alpha. The reader supports the five PNG filters
but only non-interlaced RGBA 8-bit files; anything else is reported as
unsupported. The writer picks, per row, the filter with the smallest sum of
absolute residuals, which makes atlases of mostly empty or smooth sprites much
smaller; the choice is deterministic (ties go to the lowest filter number).
"""
from __future__ import annotations

import struct
import zlib
from pathlib import Path

import numpy as np

from .errors import ExitCode, ExportError

SIGNATURE = b"\x89PNG\r\n\x1a\n"
_BPP = 4  # bytes per pixel
_BLOCK_ROWS = 128  # rows filtered at once, to keep memory bounded


def require_rgba(image: object) -> np.ndarray:
    """Check that ``image`` is a non-empty (height, width, 4) uint8 array."""
    if (
        not isinstance(image, np.ndarray)
        or image.dtype != np.uint8
        or image.ndim != 3
        or image.shape[2] != _BPP
        or image.shape[0] < 1
        or image.shape[1] < 1
    ):
        raise ExportError(
            "image.invalid",
            "La imagen debe ser una matriz RGBA de 8 bits (alto × ancho × 4) con al menos un píxel.",
            exit_code=ExitCode.RENDER,
        )
    return image


# ---- writing ----------------------------------------------------------------


def encode_png(image: np.ndarray) -> bytes:
    """The bytes of a PNG for an RGBA uint8 image."""
    require_rgba(image)
    height, width = image.shape[:2]
    raw = np.ascontiguousarray(image).reshape(height, width * _BPP)
    filtered = np.empty((height, 1 + width * _BPP), dtype=np.uint8)
    for start in range(0, height, _BLOCK_ROWS):
        end = min(start + _BLOCK_ROWS, height)
        above = raw[start - 1] if start > 0 else np.zeros(width * _BPP, dtype=np.uint8)
        types, rows = _filter_block(raw[start:end], above)
        filtered[start:end, 0] = types
        filtered[start:end, 1:] = rows
    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    return (
        SIGNATURE
        + _chunk(b"IHDR", ihdr)
        + _chunk(b"IDAT", zlib.compress(filtered.tobytes(), 9))
        + _chunk(b"IEND", b"")
    )


def write_png(path: Path | str, image: np.ndarray) -> None:
    """Write an RGBA uint8 image as a PNG file."""
    data = encode_png(image)
    try:
        Path(path).write_bytes(data)
    except OSError as error:
        raise ExportError(
            "png.unwritable",
            f"No se puede escribir {path}: {error.strerror or error}.",
            exit_code=ExitCode.RENDER,
        ) from error


def _chunk(kind: bytes, data: bytes) -> bytes:
    crc = zlib.crc32(kind + data) & 0xFFFFFFFF
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", crc)


def _filter_block(rows: np.ndarray, above: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """The best filter type and the filtered bytes of a block of rows.

    ``above`` is the raw row just before the block (zeros for the first one).
    """
    current = rows.astype(np.int16)
    up = np.vstack([above[None, :].astype(np.int16), current[:-1]])
    left = np.zeros_like(current)
    left[:, _BPP:] = current[:, :-_BPP]
    up_left = np.zeros_like(current)
    up_left[:, _BPP:] = up[:, :-_BPP]

    candidates = np.stack(
        [
            current,
            current - left,
            current - up,
            current - ((left + up) // 2),
            current - _paeth(left, up, up_left),
        ]
    )
    candidates = (candidates & 255).astype(np.uint8)
    cost = np.abs(candidates.view(np.int8).astype(np.int16)).sum(axis=2)
    best = cost.argmin(axis=0)
    chosen = candidates[best, np.arange(rows.shape[0])]
    return best.astype(np.uint8), chosen


def _paeth(left: np.ndarray, up: np.ndarray, up_left: np.ndarray) -> np.ndarray:
    estimate = left + up - up_left
    distance_left = np.abs(estimate - left)
    distance_up = np.abs(estimate - up)
    distance_up_left = np.abs(estimate - up_left)
    return np.where(
        (distance_left <= distance_up) & (distance_left <= distance_up_left),
        left,
        np.where(distance_up <= distance_up_left, up, up_left),
    )


# ---- reading ----------------------------------------------------------------


def read_png(path: Path | str) -> np.ndarray:
    """Read a PNG file into an RGBA uint8 array."""
    try:
        data = Path(path).read_bytes()
    except OSError as error:
        raise ExportError(
            "png.unreadable",
            f"No se puede leer {path}: {error.strerror or error}.",
            exit_code=ExitCode.RENDER,
        ) from error
    return decode_png(data)


def decode_png(data: bytes) -> np.ndarray:
    """Decode the bytes of an RGBA 8-bit non-interlaced PNG."""
    if data[: len(SIGNATURE)] != SIGNATURE:
        raise _corrupt("no es un PNG")
    position = len(SIGNATURE)
    header: tuple[int, int] | None = None
    image_data = bytearray()
    seen_end = False
    while position < len(data) and not seen_end:
        if position + 8 > len(data):
            raise _corrupt("el archivo está cortado")
        (length,) = struct.unpack(">I", data[position : position + 4])
        kind = data[position + 4 : position + 8]
        body_end = position + 8 + length
        if body_end + 4 > len(data):
            raise _corrupt("el archivo está cortado")
        body = data[position + 8 : body_end]
        (stored_crc,) = struct.unpack(">I", data[body_end : body_end + 4])
        if zlib.crc32(kind + body) & 0xFFFFFFFF != stored_crc:
            raise _corrupt("un bloque tiene una suma de comprobación incorrecta")
        position = body_end + 4

        if header is None:
            if kind != b"IHDR" or length != 13:
                raise _corrupt("falta la cabecera")
            header = _read_header(body)
        elif kind == b"IDAT":
            image_data.extend(body)
        elif kind == b"IEND":
            seen_end = True
    if header is None or not seen_end:
        raise _corrupt("falta el final del archivo")
    if not image_data:
        raise _corrupt("no tiene datos de imagen")

    width, height = header
    try:
        raw = zlib.decompress(bytes(image_data))
    except zlib.error as error:
        raise _corrupt(f"los datos de imagen no se pueden descomprimir ({error})") from error
    stride = width * _BPP
    if len(raw) != height * (stride + 1):
        raise _corrupt("los datos de imagen no tienen el tamaño esperado")
    return _unfilter(np.frombuffer(raw, dtype=np.uint8).reshape(height, stride + 1), width)


def _read_header(body: bytes) -> tuple[int, int]:
    width, height, depth, color_type, compression, filter_method, interlace = struct.unpack(
        ">IIBBBBB", body
    )
    if (depth, color_type, interlace) != (8, 6, 0):
        raise ExportError(
            "png.unsupported",
            "Solo se admiten PNG RGBA de 8 bits sin entrelazar.",
            exit_code=ExitCode.RENDER,
            bit_depth=depth,
            color_type=color_type,
            interlaced=interlace,
        )
    if compression != 0 or filter_method != 0 or width < 1 or height < 1:
        raise _corrupt("la cabecera no es válida")
    return width, height


def _unfilter(rows: np.ndarray, width: int) -> np.ndarray:
    stride = width * _BPP
    out = np.zeros((rows.shape[0], stride), dtype=np.uint8)
    previous = np.zeros(stride, dtype=np.uint8)
    for y in range(rows.shape[0]):
        filter_type = int(rows[y, 0])
        line = rows[y, 1:]
        if filter_type == 0:
            current = line.copy()
        elif filter_type == 1:
            sums = np.cumsum(line.reshape(-1, _BPP), axis=0, dtype=np.uint32)
            current = (sums & 255).astype(np.uint8).reshape(-1)
        elif filter_type == 2:
            current = line + previous
        elif filter_type == 3:
            current = _unfilter_average(line, previous)
        elif filter_type == 4:
            current = _unfilter_paeth(line, previous)
        else:
            raise _corrupt(f"el filtro {filter_type} no existe")
        out[y] = current
        previous = current
    return out.reshape(rows.shape[0], width, _BPP)


def _unfilter_average(line: np.ndarray, previous: np.ndarray) -> np.ndarray:
    filtered = line.tolist()
    above = previous.tolist()
    out = [0] * len(filtered)
    for i, value in enumerate(filtered):
        left = out[i - _BPP] if i >= _BPP else 0
        out[i] = (value + ((left + above[i]) >> 1)) & 255
    return np.array(out, dtype=np.uint8)


def _unfilter_paeth(line: np.ndarray, previous: np.ndarray) -> np.ndarray:
    filtered = line.tolist()
    above = previous.tolist()
    out = [0] * len(filtered)
    for i, value in enumerate(filtered):
        if i >= _BPP:
            left = out[i - _BPP]
            up_left = above[i - _BPP]
        else:
            left = up_left = 0
        up = above[i]
        estimate = left + up - up_left
        d_left = abs(estimate - left)
        d_up = abs(estimate - up)
        d_up_left = abs(estimate - up_left)
        if d_left <= d_up and d_left <= d_up_left:
            predictor = left
        elif d_up <= d_up_left:
            predictor = up
        else:
            predictor = up_left
        out[i] = (value + predictor) & 255
    return np.array(out, dtype=np.uint8)


def _corrupt(reason: str) -> ExportError:
    return ExportError(
        "png.corrupt",
        f"El PNG no es válido: {reason}.",
        exit_code=ExitCode.RENDER,
    )
