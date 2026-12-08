"""GIF of an animation for the art review (spec 007, RF-25).

Pillow is only used here, in the CI and in the local test environment; Blender's
own Python does not need it. A GIF has 256 colours, one of them transparent:
the palette is shared by all the frames of an animation so the colours do not
flicker, and a pixel is transparent when its alpha is under 128.
"""
from __future__ import annotations

import io
from pathlib import Path
from typing import Sequence

import numpy as np
from PIL import Image

from .errors import ExitCode, ExportError
from .exported import ExportedModel
from .png_io import require_rgba

TRANSPARENT = 255  # palette index kept for transparency
ALPHA_LIMIT = 128
_SAMPLE_LIMIT = 200_000  # pixels used to build the palette


def encode_gif(frames: Sequence[np.ndarray], fps: float) -> bytes:
    """The animation as an endlessly looping GIF with transparency.

    A GIF measures time in hundredths of a second, so frames last 80 or 90 ms at
    12 fps: the durations are spread so the total stays exact. Consecutive
    identical frames may be merged by the encoder into one that lasts as long.
    """
    if len(frames) == 0:
        raise ExportError("gif.no_frames", "Un GIF necesita al menos un fotograma.", exit_code=ExitCode.USAGE)
    if not 0 < fps <= 100:
        raise ExportError(
            "gif.invalid_fps",
            f"Los fotogramas por segundo del GIF deben estar entre 0 y 100 y son {fps}.",
            exit_code=ExitCode.USAGE,
        )
    for frame in frames:
        require_rgba(frame)
    if any(frame.shape != frames[0].shape for frame in frames):
        raise ExportError(
            "gif.shape_mismatch",
            "Todos los fotogramas de un GIF deben medir lo mismo.",
            exit_code=ExitCode.USAGE,
        )

    palette = _palette(frames)
    images = [_indexed(frame, palette) for frame in frames]
    durations = [
        (round(100 * (i + 1) / fps) - round(100 * i / fps)) * 10 for i in range(len(images))
    ]
    buffer = io.BytesIO()
    images[0].save(
        buffer,
        format="GIF",
        save_all=True,
        append_images=images[1:],
        duration=durations,
        loop=0,
        transparency=TRANSPARENT,
        disposal=2,
    )
    return buffer.getvalue()


def write_gifs(model: ExportedModel, folder: Path | str) -> list[Path]:
    """One GIF per animation and direction, named ``<model>_<animation>_<direction>.gif``.
    Returns the files written."""
    folder = Path(folder)
    folder.mkdir(parents=True, exist_ok=True)
    written = []
    for animation in model.animations:
        count = model.frame_count(animation)
        for direction in model.directions:
            frames = [model.frame(animation, direction, i) for i in range(count)]
            path = folder / f"{model.name}_{animation}_{direction}.gif"
            path.write_bytes(encode_gif(frames, fps=_FPS))
            written.append(path)
    return written


_FPS = 12  # the frame rate of the sprites (GDD section 13)


# ---- helpers ------------------------------------------------------------


def _palette(frames: Sequence[np.ndarray]) -> Image.Image:
    """A 255-colour palette image for all the frames, from their opaque pixels."""
    pixels = np.concatenate(
        [frame[frame[:, :, 3] >= ALPHA_LIMIT][:, :3] for frame in frames]
    )
    if len(pixels) == 0:
        pixels = np.zeros((1, 3), dtype=np.uint8)
    if len(pixels) > _SAMPLE_LIMIT:
        pixels = pixels[:: len(pixels) // _SAMPLE_LIMIT + 1]
    sample = Image.fromarray(pixels.reshape(1, -1, 3), mode="RGB")
    return sample.quantize(colors=TRANSPARENT, method=Image.Quantize.MEDIANCUT)


def _indexed(frame: np.ndarray, palette: Image.Image) -> Image.Image:
    """The frame as an indexed image of the shared palette, with the transparent
    pixels on the reserved index."""
    rgb = Image.fromarray(np.ascontiguousarray(frame[:, :, :3]), mode="RGB")
    indices = np.array(rgb.quantize(palette=palette, dither=Image.Dither.NONE))
    indices[frame[:, :, 3] < ALPHA_LIMIT] = TRANSPARENT
    image = Image.fromarray(indices, mode="P")
    colours = palette.getpalette()[: 3 * TRANSPARENT]
    image.putpalette(colours + [0] * (768 - len(colours)))
    image.info["transparency"] = TRANSPARENT
    return image
