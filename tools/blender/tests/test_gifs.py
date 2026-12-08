"""GIF of every animation and direction for the art review (spec 007, RF-25)."""
import io
import json
import re
from pathlib import Path

import numpy as np
import pytest
from PIL import Image

from fake_renderer import FakeRenderer
from sprite_export import gifs
from sprite_export.errors import ExportError
from sprite_export.exported import ExportedModel
from sprite_export.pipeline import run
from sprite_export.progress import Progress

TOOL_DIR = Path(__file__).resolve().parent.parent


def moving_frames(count=6, size=32):
    """A red square that moves to the right over a transparent canvas."""
    frames = []
    for i in range(count):
        frame = np.zeros((size, size, 4), dtype=np.uint8)
        frame[10:20, 2 + 3 * i : 12 + 3 * i] = (200, 40, 30, 255)
        frames.append(frame)
    return frames


def read_gif(data):
    image = Image.open(io.BytesIO(data))
    frames, durations = [], []
    for index in range(image.n_frames):
        image.seek(index)
        frames.append(np.array(image.convert("RGBA")))
        durations.append(image.info["duration"])
    return image, frames, durations


# ---- encoding -----------------------------------------------------------


def test_the_gif_has_every_frame_and_loops_forever():
    image, frames, _ = read_gif(gifs.encode_gif(moving_frames(6), fps=12))
    assert image.format == "GIF"
    assert len(frames) == 6
    assert image.info["loop"] == 0
    assert image.size == (32, 32)


def test_the_duration_is_one_twelfth_of_a_second_per_frame():
    _, _, durations = read_gif(gifs.encode_gif(moving_frames(12, size=64), fps=12))
    # a GIF counts in hundredths of a second: 83.3 ms becomes 80 and 90 ms
    assert set(durations) <= {80, 90}
    assert sum(durations) == 1000


@pytest.mark.parametrize("fps,count", [(12, 5), (10, 7), (25, 9)])
def test_the_total_duration_matches_the_frame_rate(fps, count):
    _, _, durations = read_gif(gifs.encode_gif(moving_frames(count, size=64), fps=fps))
    assert abs(sum(durations) - count * 1000 / fps) <= 10


def test_transparent_pixels_stay_transparent_and_painted_ones_keep_their_colour():
    _, frames, _ = read_gif(gifs.encode_gif(moving_frames(3), fps=12))
    first = frames[0]
    assert first[0, 0, 3] == 0
    assert first[15, 5, 3] == 255
    red, green, blue = first[15, 5, :3].astype(int)
    assert abs(red - 200) < 8 and abs(green - 40) < 8 and abs(blue - 30) < 8


def test_each_frame_keeps_its_own_content():
    _, frames, _ = read_gif(gifs.encode_gif(moving_frames(4), fps=12))
    for index, frame in enumerate(frames):
        assert frame[15, 2 + 3 * index + 1, 3] == 255  # the square of this frame
    assert frames[3][15, 3, 3] == 0  # the square of frame 0 is gone in frame 3


def test_a_semitransparent_pixel_is_decided_by_half_alpha():
    frames = moving_frames(2)
    frames[0][0, 0] = (10, 10, 10, 127)
    frames[0][0, 1] = (10, 10, 10, 128)
    _, decoded, _ = read_gif(gifs.encode_gif(frames, fps=12))
    assert decoded[0][0, 0, 3] == 0
    assert decoded[0][0, 1, 3] == 255


def test_many_colours_are_reduced_to_a_shared_palette():
    rng = np.random.default_rng(3)
    frames = []
    for _ in range(3):
        frame = np.zeros((32, 32, 4), dtype=np.uint8)
        frame[4:28, 4:28, :3] = rng.integers(0, 256, size=(24, 24, 3))
        frame[4:28, 4:28, 3] = 255
        frames.append(frame)
    image, decoded, _ = read_gif(gifs.encode_gif(frames, fps=12))
    assert len(decoded) == 3
    assert all(f[10, 10, 3] == 255 for f in decoded)


def test_a_completely_transparent_animation_is_still_a_valid_gif():
    frames = [np.zeros((16, 16, 4), dtype=np.uint8) for _ in range(2)]
    # identical frames may be merged into one that lasts as long as both
    _, decoded, durations = read_gif(gifs.encode_gif(frames, fps=12))
    assert all(f[..., 3].max() == 0 for f in decoded)
    assert abs(sum(durations) - 2 * 1000 / 12) <= 10


def test_a_single_frame_is_a_valid_gif():
    _, decoded, _ = read_gif(gifs.encode_gif(moving_frames(1), fps=12))
    assert len(decoded) == 1


@pytest.mark.parametrize(
    "frames,fps,code",
    [
        ([], 12, "gif.no_frames"),
        (moving_frames(2), 0, "gif.invalid_fps"),
        (moving_frames(2), -3, "gif.invalid_fps"),
    ],
)
def test_invalid_arguments_are_an_error(frames, fps, code):
    with pytest.raises(ExportError) as raised:
        gifs.encode_gif(frames, fps=fps)
    assert raised.value.code == code


def test_frames_of_different_sizes_are_an_error():
    frames = moving_frames(2) + [np.zeros((8, 8, 4), dtype=np.uint8)]
    with pytest.raises(ExportError) as raised:
        gifs.encode_gif(frames, fps=12)
    assert raised.value.code == "gif.shape_mismatch"


# ---- one GIF per animation and direction ----------------------------------


@pytest.fixture(scope="module")
def critter(tmp_path_factory):
    from conftest import CONFIG_PATH
    from sprite_export.config import load_config

    config = load_config(CONFIG_PATH)
    base = tmp_path_factory.mktemp("gif")
    (base / "model.blend").write_bytes(b"b")
    manifest = {
        "model": "critter",
        "type": "wildlife",
        "blend": "model.blend",
        "source": {"collection": "C"},
        "directions": 4,
        "shadow": False,
        "animations": [
            {"name": "idle", "action": "idle", "start": 1, "end": 12, "loop": True},
            {"name": "walk", "action": "walk", "start": 1, "end": 6, "loop": True},
        ],
    }
    (base / "m.json").write_text(json.dumps(manifest))
    run(base / "m.json", config, FakeRenderer(), base / "out", progress=Progress(lambda s: None))
    return ExportedModel(base / "out")


def test_a_gif_is_written_for_every_animation_and_direction(critter, tmp_path):
    paths = gifs.write_gifs(critter, tmp_path / "gifs")
    names = sorted(p.name for p in paths)
    expected = sorted(
        f"critter_{animation}_{direction}.gif"
        for animation in ("idle", "walk")
        for direction in ("sw", "nw", "ne", "se")
    )
    assert names == expected
    assert all(re.fullmatch(r"critter_[a-z]+_[a-z]{2}\.gif", n) for n in names)


def test_the_written_gifs_have_the_frames_of_their_animation(critter, tmp_path):
    paths = {p.name: p for p in gifs.write_gifs(critter, tmp_path / "gifs")}
    with Image.open(paths["critter_idle_sw.gif"]) as idle:
        assert idle.n_frames == critter.frame_count("idle") == 6
        assert idle.size == (512, 512)
    with Image.open(paths["critter_walk_ne.gif"]) as walk:
        assert walk.n_frames == critter.frame_count("walk") == 3


def test_the_gif_frames_are_the_exported_frames(critter, tmp_path):
    paths = {p.name: p for p in gifs.write_gifs(critter, tmp_path / "gifs")}
    with Image.open(paths["critter_idle_nw.gif"]) as image:
        image.seek(2)
        decoded = np.array(image.convert("RGBA"))
    expected = critter.frame("idle", "nw", 2)
    assert np.array_equal(decoded[..., 3] > 0, expected[..., 3] >= 128)


def test_the_output_folder_is_created(critter, tmp_path):
    folder = tmp_path / "a" / "b"
    gifs.write_gifs(critter, folder)
    assert folder.is_dir()


# ---- the dependency ------------------------------------------------------


def test_pillow_is_pinned_for_the_ci_only():
    ci = (TOOL_DIR / "requirements-ci.txt").read_text()
    assert re.search(r"^pillow==13\.0\.0$", ci, re.MULTILINE)
    # Blender's own Python does not need it: nothing in the Blender adapters imports it
    for name in ("blender_scene.py", "blender_render.py"):
        assert "PIL" not in (TOOL_DIR / "sprite_export" / name).read_text()
    assert "PIL" not in (TOOL_DIR / "export_sprites.py").read_text()


def test_a_large_opaque_animation_builds_its_palette_from_a_sample():
    rng = np.random.default_rng(5)
    frames = []
    for _ in range(2):
        frame = np.empty((400, 400, 4), dtype=np.uint8)
        frame[..., :3] = rng.integers(0, 256, size=(400, 400, 3))
        frame[..., 3] = 255
        frames.append(frame)
    _, decoded, _ = read_gif(gifs.encode_gif(frames, fps=12))  # 320 000 opaque pixels
    assert len(decoded) == 2
    assert decoded[0][200, 200, 3] == 255
