"""Review sheets of the vertical slice (spec 007, RF-25, RF-26): the first
frame of every animation in every direction at real size, with a 2-tile
reference bar and a provisional ground shadow."""
import json
import math

import numpy as np
import pytest

from fake_renderer import FakeRenderer
from sprite_export import sheet
from sprite_export.errors import ExportError
from sprite_export.exported import ExportedModel
from sprite_export.pipeline import run
from sprite_export.png_io import read_png
from sprite_export.progress import Progress

CELL = 512
HEAD = 314 - 256  # headroom above the pivot (at 256) for the 2-tile bar
ROW = CELL + HEAD


def build_export(base, config, model, animations, directions=4, model_type="wildlife", canvas=512):
    base.mkdir()
    (base / "model.blend").write_bytes(b"b")
    manifest = {
        "model": model,
        "type": model_type,
        "blend": "model.blend",
        "source": {"collection": "C"},
        "directions": directions,
        "canvas": canvas,
        "shadow": False,
        "animations": [
            {"name": n, "action": n, "start": 1, "end": 12, "loop": True} for n in animations
        ],
    }
    path = base / "m.json"
    path.write_text(json.dumps(manifest))
    out = base / "out"
    run(path, config, FakeRenderer(), out, progress=Progress(lambda s: None))
    return ExportedModel(out)


@pytest.fixture(scope="module")
def dog(tmp_path_factory):
    from conftest import CONFIG_PATH
    from sprite_export.config import load_config

    config = load_config(CONFIG_PATH)
    return build_export(tmp_path_factory.mktemp("dog") / "d", config, "dog-a", ["idle", "walk", "run"])


@pytest.fixture(scope="module")
def hen(tmp_path_factory):
    from conftest import CONFIG_PATH
    from sprite_export.config import load_config

    config = load_config(CONFIG_PATH)
    return build_export(tmp_path_factory.mktemp("hen") / "h", config, "hen-a", ["idle", "eat"])


# ---- the scale ----------------------------------------------------------


def test_a_tile_of_height_is_157_pixels_like_the_measured_cube():
    # the 1-tile cube of the template measures 285 px: 128 of diamond + 157 of height
    assert round(sheet.TILE_HEIGHT_PX) == 157


def test_the_reference_bar_is_two_tiles_of_height():
    assert sheet.PLAYER_HEIGHT_PX == 314
    assert sheet.PLAYER_HEIGHT_PX == round(2 * sheet.TILE_HEIGHT_PX)


# ---- the ground shadow --------------------------------------------------


def test_the_ground_shadow_is_a_soft_ellipse_under_the_pivot():
    layer = sheet.ground_shadow((200, 300), (150.0, 120.0), body_width=100)
    assert layer.shape == (200, 300, 4)
    alpha = layer[..., 3]
    assert alpha[120, 150] == alpha.max() > 0  # strongest under the pivot
    assert alpha[120, 150 + 44] > 0  # inside the ellipse (rx = 0.45 * 100)
    assert alpha[120, 150 + 47] == 0
    assert alpha[120 - 24, 150] == 0  # ry = rx / 2 = 22
    assert alpha[120 + 21, 150] > 0
    assert alpha[120, 150] > alpha[120, 150 + 30]  # soft: fades to the edge


def test_the_ground_shadow_is_tinted_not_black():
    layer = sheet.ground_shadow((100, 100), (50.0, 50.0), body_width=40)
    r, g, b, a = layer[50, 50]
    assert (r, g, b) == sheet.SHADOW_TINT != (0, 0, 0)
    assert 0 < a < 255


def test_the_shadow_is_clipped_to_the_canvas():
    layer = sheet.ground_shadow((60, 60), (5.0, 5.0), body_width=80)
    assert layer.shape == (60, 60, 4)
    assert layer[5, 5, 3] > 0


# ---- compositing --------------------------------------------------------


def test_compositing_uses_straight_alpha():
    base = np.full((1, 3, 4), (100, 100, 100, 255), dtype=np.uint8)
    top = np.zeros((1, 3, 4), dtype=np.uint8)
    top[0, 0] = (200, 0, 0, 255)  # opaque
    top[0, 1] = (200, 0, 0, 128)  # half
    result = sheet.composite(base, top)
    assert tuple(result[0, 0]) == (200, 0, 0, 255)
    assert tuple(result[0, 1]) == (150, 50, 50, 255)
    assert tuple(result[0, 2]) == (100, 100, 100, 255)


# ---- the model sheet ----------------------------------------------------


def test_the_sheet_has_a_row_per_animation_and_a_column_per_direction(dog):
    image = sheet.review_sheet(dog)
    assert image.shape == (3 * ROW, sheet.MARGIN + 4 * CELL, 4)
    assert image.dtype == np.uint8
    assert (image[..., 3] == 255).all()


def test_each_cell_holds_the_first_frame_over_the_ground_shadow(dog):
    image = sheet.review_sheet(dog)
    row, column = 1, 2  # walk, ne
    top = row * ROW + HEAD
    cell = image[top : top + CELL, sheet.MARGIN + column * CELL : sheet.MARGIN + (column + 1) * CELL]
    background = np.empty((CELL, CELL, 4), dtype=np.uint8)
    background[:] = sheet.BACKGROUND
    shadow = sheet.ground_shadow(
        (CELL, CELL), dog.pivot("walk", "ne", 0), dog.body_width("walk", "ne", 0)
    )
    expected = sheet.composite(sheet.composite(background, shadow), dog.frame("walk", "ne", 0))
    assert np.array_equal(cell, expected)


def test_the_order_of_the_columns_is_the_one_of_the_json(dog):
    image = sheet.review_sheet(dog)
    first = image[HEAD : HEAD + CELL, sheet.MARGIN : sheet.MARGIN + CELL]
    background = np.empty((CELL, CELL, 4), dtype=np.uint8)
    background[:] = sheet.BACKGROUND
    shadow = sheet.ground_shadow((CELL, CELL), dog.pivot("idle", "sw", 0), dog.body_width("idle", "sw", 0))
    expected = sheet.composite(sheet.composite(background, shadow), dog.frame("idle", "sw", 0))
    assert dog.directions[0] == "sw"
    assert np.array_equal(first, expected)


def test_the_reference_bar_is_two_tiles_tall_and_stands_on_the_ground_line(dog):
    image = sheet.review_sheet(dog)
    ground = HEAD + int(round(dog.pivot("idle", "sw", 0)[1]))
    x = sheet.BAR_X + sheet.BAR_WIDTH // 2
    painted = [y for y in range(ROW) if tuple(image[y, x]) == sheet.BAR_COLOR]
    assert min(painted) == ground - sheet.PLAYER_HEIGHT_PX == 0  # the headroom fits it exactly
    assert max(painted) == ground
    assert len(painted) == sheet.PLAYER_HEIGHT_PX + 1
    assert tuple(image[ground + 1, x]) == sheet.BACKGROUND


def test_the_bar_has_a_tick_at_every_tile(dog):
    image = sheet.review_sheet(dog)
    ground = HEAD + int(round(dog.pivot("idle", "sw", 0)[1]))
    x = sheet.MARGIN - 10  # outside the bar, inside a tick
    for offset in (0, round(sheet.TILE_HEIGHT_PX), sheet.PLAYER_HEIGHT_PX):
        assert tuple(image[ground - offset, x]) == sheet.BAR_COLOR
    assert tuple(image[ground - 40, x]) == sheet.BACKGROUND


def test_every_row_repeats_the_bar(dog):
    image = sheet.review_sheet(dog)
    ground = 2 * ROW + HEAD + int(round(dog.pivot("run", "sw", 0)[1]))
    x = sheet.BAR_X + 1
    assert tuple(image[ground, x]) == sheet.BAR_COLOR
    assert tuple(image[ground - sheet.PLAYER_HEIGHT_PX, x]) == sheet.BAR_COLOR


def test_a_model_without_animations_has_no_sheet(dog, monkeypatch):
    monkeypatch.setattr(type(dog), "animations", property(lambda self: ()))
    with pytest.raises(ExportError) as raised:
        sheet.review_sheet(dog)
    assert raised.value.code == "sheet.empty_model"


def test_a_canvas_with_room_above_the_pivot_needs_no_headroom(dog, monkeypatch):
    monkeypatch.setattr(type(dog), "pivot", lambda self, a, d, i: (256.0, 400.0))
    image = sheet.review_sheet(dog)
    assert image.shape[0] == 3 * CELL


# ---- the joint sheet ----------------------------------------------------


def test_the_joint_sheet_has_a_row_per_model_with_its_first_animation(dog, hen):
    image = sheet.joint_sheet([dog, hen])
    assert image.shape == (2 * ROW, sheet.MARGIN + 4 * CELL, 4)
    row = image[ROW + HEAD :, sheet.MARGIN : sheet.MARGIN + CELL]
    background = np.empty((CELL, CELL, 4), dtype=np.uint8)
    background[:] = sheet.BACKGROUND
    shadow = sheet.ground_shadow((CELL, CELL), hen.pivot("idle", "sw", 0), hen.body_width("idle", "sw", 0))
    expected = sheet.composite(sheet.composite(background, shadow), hen.frame("idle", "sw", 0))
    assert np.array_equal(row, expected)


def test_the_joint_sheet_shares_the_bar_and_the_ground_line(dog, hen):
    image = sheet.joint_sheet([dog, hen])
    x = sheet.BAR_X + 1
    for row in (0, 1):
        ground = row * ROW + HEAD + int(round(dog.pivot("idle", "sw", 0)[1]))
        assert tuple(image[ground, x]) == sheet.BAR_COLOR
        assert tuple(image[ground - sheet.PLAYER_HEIGHT_PX, x]) == sheet.BAR_COLOR


def test_a_joint_sheet_needs_at_least_one_model():
    with pytest.raises(ExportError) as raised:
        sheet.joint_sheet([])
    assert raised.value.code == "sheet.empty_model"


def test_a_direction_missing_in_a_model_is_left_blank(dog, tmp_path):
    from conftest import CONFIG_PATH
    from sprite_export.config import load_config

    config = load_config(CONFIG_PATH)
    eight = build_export(tmp_path / "e", config, "dog-b", ["idle"], directions=8, model_type="dog")
    image = sheet.joint_sheet([dog, eight])  # columns of the first model
    assert image.shape[1] == sheet.MARGIN + 4 * CELL
    odd = sheet.joint_sheet([eight, dog])  # "s", "w"... are missing in the 4-direction dog
    assert odd.shape[1] == sheet.MARGIN + 8 * CELL
    blank = odd[ROW + HEAD :, sheet.MARGIN : sheet.MARGIN + CELL]  # "s" in the second row
    assert (blank == np.array(sheet.BACKGROUND, dtype=np.uint8)).all()


def test_models_with_different_canvases_share_one_cell_centred_on_the_pivot(dog, tmp_path):
    from conftest import CONFIG_PATH
    from sprite_export.config import load_config

    config = load_config(CONFIG_PATH)
    big = build_export(tmp_path / "p", config, "player-a", ["idle"], canvas=1024)
    image = sheet.joint_sheet([dog, big])
    cell = 1024
    assert image.shape == (2 * cell, sheet.MARGIN + 4 * cell, 4)  # no headroom: the pivot is at 512
    # The small canvas sits in the middle of the cell, so that its pivot is at the ground line.
    offset = (cell - CELL) // 2
    inner = image[offset : offset + CELL, sheet.MARGIN + offset : sheet.MARGIN + offset + CELL]
    background = np.empty((CELL, CELL, 4), dtype=np.uint8)
    background[:] = sheet.BACKGROUND
    shadow = sheet.ground_shadow((CELL, CELL), dog.pivot("idle", "sw", 0), dog.body_width("idle", "sw", 0))
    assert np.array_equal(inner, sheet.composite(sheet.composite(background, shadow), dog.frame("idle", "sw", 0)))
    # Both rows have the bar on the same ground line of their cell (the centre of the canvas).
    x = sheet.BAR_X + 1
    for row in (0, 1):
        ground = row * cell + cell // 2
        assert tuple(image[ground, x]) == sheet.BAR_COLOR
        assert tuple(image[ground - sheet.PLAYER_HEIGHT_PX, x]) == sheet.BAR_COLOR


# ---- writing ------------------------------------------------------------


def test_the_sheets_are_written_as_png_files(dog, hen, tmp_path):
    paths = sheet.write_sheets([dog, hen], tmp_path / "sheets")
    names = sorted(p.name for p in paths)
    assert names == ["dog-a_sheet.png", "hen-a_sheet.png", "joint_sheet.png"]
    assert read_png(tmp_path / "sheets" / "joint_sheet.png").shape[0] == 2 * ROW
    assert read_png(tmp_path / "sheets" / "dog-a_sheet.png").shape[0] == 3 * ROW


def test_a_single_model_has_no_joint_sheet(dog, tmp_path):
    paths = sheet.write_sheets([dog], tmp_path / "sheets")
    assert [p.name for p in paths] == ["dog-a_sheet.png"]
