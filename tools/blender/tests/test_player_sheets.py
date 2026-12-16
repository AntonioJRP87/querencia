"""Review sheets and GIF of the player (spec 010, RF-12)."""
import functools
import json
from pathlib import Path

import numpy as np
import pytest
from PIL import Image

from sprite_export import player_index, player_sheets as ps
from sprite_export.errors import ExportError
from sprite_export.png_io import read_png
from sprite_export.sheet import BACKGROUND

ROOT = Path(__file__).resolve().parents[3]
CATALOG = ROOT / "assets" / "data" / "player_catalog.json"
CANVAS = 1024


@functools.lru_cache(maxsize=None)
def _painted(canvas, box, color):
    image = np.zeros((*canvas, 4), dtype=np.uint8)
    x0, y0, x1, y1 = box
    image[y0:y1, x0:x1] = (*color, 255)
    image.flags.writeable = False
    return image


class FakeLayer:
    """A layer with the interface of ``ExportedModel``: a flat colour in a
    box, the same in every frame, and a depth."""

    def __init__(self, name, animations, color, box=(480, 500, 544, 520), depth=1.0, directions=player_index.FACINGS,
                 frames=2, canvas=(CANVAS, CANVAS), tone=None):
        self.name = name
        self.animations = tuple(animations)
        self.color = color
        self.box = box
        self._depth = depth
        self._directions = tuple(directions)
        self._frames = frames
        self.canvas = canvas

    def animation_directions(self, animation):
        return self._directions if animation in self.animations else ()

    def frame_count(self, animation, direction=None):
        return self._frames

    def pivot(self, animation, direction, index):
        return (512.0, 512.0)

    def depth(self, animation, direction, index):
        return self._depth

    def frame(self, animation, direction, index, pass_name="body"):
        return _painted(self.canvas, self.box, self.color)


@pytest.fixture(scope="module")
def data():
    return json.loads(CATALOG.read_text(encoding="utf-8"))


@pytest.fixture(scope="module")
def catalog():
    return player_index.load_catalog(CATALOG)


@pytest.fixture(scope="module")
def options(data):
    return ps.read_options(data)


def layers_for(catalog, only=None, **extra):
    """Fake layers for every layer of the catalog (or the ``only`` models)."""
    colors = {"body": (128, 128, 128), "features": (20, 20, 20), "outfit": (200, 60, 60),
              "hair": (90, 90, 90), "tool": (240, 240, 0)}
    found = {}
    for layer in player_index.required_layers(catalog):
        if only is not None and layer.model not in only:
            continue
        found[layer.model] = FakeLayer(layer.model, [a.name for a in layer.animations], colors[layer.kind], **extra)
    return found


def test_the_options_come_from_the_catalog(options):
    assert len(options.skin_tones) == 6 and len(options.hair_colors) == 6
    assert options.default_look == ps.Look("s1", "tone-3", "short", "brown", "workwear")
    assert options.skin_tones["tone-1"][0] == (0x3A, 0x26, 0x20)


@pytest.mark.parametrize(
    "change",
    [lambda d: d.pop("skinTones"), lambda d: d.pop("defaultLook"), lambda d: d["hairColors"][0].update(ramp=["red"]),
     lambda d: d["hairColors"].__setitem__(0, 3)],
)
def test_a_catalog_without_ramps_is_an_error(data, change):
    import copy

    broken = copy.deepcopy(data)
    change(broken)
    with pytest.raises(ExportError) as error:
        ps.read_options(broken)
    assert error.value.code == "player_sheets.catalog_invalid"


def test_the_sheets_have_the_size_of_their_cells(catalog, options):
    result = ps.review(layers_for(catalog), catalog, options)
    w, h = ps.WINDOW_WIDTH, ps.CELL_HEIGHT
    assert result.images["hairstyles_sheet.png"].shape == (8 * h, 12 * w, 4)
    assert result.images["outfits_sheet.png"].shape == (2 * h, 12 * w, 4)
    assert result.images["skin_tones_sheet.png"].shape == (2 * h, 6 * w, 4)
    assert result.missing == []


def test_there_is_a_sheet_per_layer_with_every_animation_and_direction(catalog, options):
    result = ps.review(layers_for(catalog), catalog, options)
    w, h = ps.WINDOW_WIDTH, ps.CELL_HEIGHT
    assert result.images["player-body-s1_sheet.png"].shape == (18 * h, 8 * w, 4)
    assert result.images["player-tool-hoe_sheet.png"].shape == (1 * h, 8 * w, 4)
    layer_sheets = [name for name in result.images if name.startswith("player-")]
    assert len(layer_sheets) == 52


def test_the_default_look_has_a_gif_in_s_and_ne_per_animation(catalog, options):
    result = ps.review(layers_for(catalog, frames=2), catalog, options)
    assert len(result.gifs) == 72  # 18 animations x s and ne x 2 silhouettes
    assert "player_s2_dig_ne.gif" in result.gifs and "player_default_dig_ne.gif" in result.gifs
    with Image.open(__import__("io").BytesIO(result.gifs["player_default_dig_ne.gif"])) as gif:
        assert gif.size == (ps.WINDOW_WIDTH, ps.CELL_HEIGHT)


def test_the_gif_of_a_tool_animation_holds_the_tool(catalog, options):
    layers = layers_for(catalog, frames=2)
    with_tool = ps.review(layers, catalog, options).gifs["player_default_dig_s.gif"]
    del layers["player-tool-hoe"]
    without = ps.review(layers, catalog, options)
    assert without.gifs["player_default_dig_s.gif"] != with_tool
    assert "falta la capa player-tool-hoe" in without.missing


def test_the_sheets_tint_the_body_with_each_skin_tone(catalog, options):
    result = ps.review(layers_for(catalog, only={"player-body-s1"}), catalog, options)
    sheet = result.images["skin_tones_sheet.png"]
    y = ps.WINDOW_ABOVE - 5  # inside the body box, a little over the pivot
    x = [column * ps.WINDOW_WIDTH + ps.WINDOW_WIDTH // 2 for column in range(6)]
    colors = [tuple(int(v) for v in sheet[y, xi, :3]) for xi in x]
    assert len(set(colors)) == 6
    assert all(tuple(sheet[y, xi, 3:]) == (255,) for xi in x)


def test_a_cell_whose_body_lacks_the_frame_is_the_background(catalog, options):
    layers = layers_for(catalog, only={"player-body-s2", "player-outfit-workwear-s2"})
    layers["player-body-s1"] = FakeLayer("player-body-s1", ["idle"], (128, 128, 128), directions=("w",))
    sheet = ps.review(layers, catalog, options).images["outfits_sheet.png"]
    h, w = ps.CELL_HEIGHT, ps.WINDOW_WIDTH
    assert tuple(sheet[10, 10]) == BACKGROUND  # s1 has no body facing s
    assert not np.array_equal(sheet[h + ps.WINDOW_ABOVE - 5, w // 2], np.array(BACKGROUND))  # s2 workwear


def test_a_pilot_does_what_it_can_and_says_what_is_missing(catalog, options):
    only = {"player-body-s1", "player-features-s1", "player-outfit-workwear-s1", "player-hair-short-s1"}
    result = ps.review(layers_for(catalog, only=only), catalog, options)
    assert "falta la capa player-body-s2" in result.missing
    assert "falta la capa player-outfit-garden-s1" in result.missing
    assert "falta la capa player-tool-hoe" in result.missing
    assert result.missing == sorted(set(result.missing))
    assert "hairstyles_sheet.png" in result.images
    assert len([n for n in result.images if n.startswith("player-")]) == 4


def test_without_a_body_there_are_no_composed_sheets(catalog, options):
    result = ps.review({}, catalog, options)
    assert result.images == {} and result.gifs == {}
    assert result.missing == ["falta la capa player-body-s1", "falta la capa player-body-s2"]


def test_a_layer_without_the_idle_animation_is_said(catalog, options):
    layers = layers_for(catalog)
    layers["player-hair-bun-s1"] = FakeLayer("player-hair-bun-s1", ["walk"], (90, 90, 90))
    layers["player-hair-bun-s2"] = FakeLayer("player-hair-bun-s2", ["idle"], (90, 90, 90),
                                             directions=("s",))
    result = ps.review(layers, catalog, options)
    assert "player-hair-bun-s1: falta idle en la dirección s" in result.missing


def test_the_gif_says_a_direction_the_body_lacks(catalog, options):
    layers = layers_for(catalog)
    layers["player-body-s1"] = FakeLayer(
        "player-body-s1", [a.name for a in catalog.animations], (128, 128, 128), directions=("s", "w")
    )
    result = ps.review(layers, catalog, options)
    assert "player-body-s1: falta dig en la dirección ne" in result.missing
    assert "player_default_dig_ne.gif" not in result.gifs
    assert "player_default_dig_s.gif" in result.gifs


def test_a_layer_sheet_leaves_a_missing_direction_blank(catalog, options):
    layers = layers_for(catalog)
    layers["player-features-s1"] = FakeLayer(
        "player-features-s1", [a.name for a in catalog.animations], (20, 20, 20), directions=("s",)
    )
    sheet = ps.review(layers, catalog, options).images["player-features-s1_sheet.png"]
    assert tuple(sheet[10, ps.WINDOW_WIDTH + 10]) == BACKGROUND


def test_a_layer_with_no_animations_has_no_sheet(catalog, options):
    layers = layers_for(catalog)
    layers["player-features-s1"] = FakeLayer("player-features-s1", [], (20, 20, 20))
    assert "player-features-s1_sheet.png" not in ps.review(layers, catalog, options).images


def test_the_window_pads_what_leaves_the_canvas():
    image = np.full((100, 100, 4), 255, dtype=np.uint8)
    cell = ps._crop(image, (10.0, 20.0))
    assert cell.shape == (ps.CELL_HEIGHT, ps.WINDOW_WIDTH, 4)
    assert cell[0, 0, 3] == 0
    assert cell[ps.WINDOW_ABOVE - 5, ps.WINDOW_WIDTH // 2, 3] == 255
    away = ps._crop(image, (5000.0, 5000.0))
    assert not away.any()


def test_two_runs_give_the_same_bytes(catalog, options, tmp_path):
    layers = layers_for(catalog, only={"player-body-s1", "player-hair-short-s1"}, frames=2)
    a = ps.write_review(ps.review(layers, catalog, options), tmp_path / "a")
    b = ps.write_review(ps.review(layers, catalog, options), tmp_path / "b")
    assert [p.name for p in a] == [p.name for p in b]
    for first, second in zip(a, b):
        assert first.read_bytes() == second.read_bytes()
    assert any(p.suffix == ".gif" for p in a) and any(p.suffix == ".png" for p in a)
    assert read_png(a[0]).shape[2] == 4


def test_an_empty_cell_leaves_the_background_as_it_is():
    target = np.empty((ps.CELL_HEIGHT, ps.WINDOW_WIDTH, 4), dtype=np.uint8)
    target[:] = BACKGROUND
    ps._blend(target, np.zeros_like(target))
    assert (target == np.array(BACKGROUND, dtype=np.uint8)).all()


def test_a_half_transparent_cell_mixes_with_the_background():
    cell = np.zeros((ps.CELL_HEIGHT, ps.WINDOW_WIDTH, 4), dtype=np.uint8)
    cell[10:12, 20:22] = (0, 0, 0, 128)
    drawn = ps._on_background(cell)
    assert drawn[10, 20, 0] == (BACKGROUND[0] * 127 + 127) // 255
    assert tuple(drawn[9, 20]) == BACKGROUND and drawn[10, 20, 3] == 255


# ---- the review of the body (spec 010e, T6) ------------------------------------------------------

BODY_ONLY = {"player-body-s1", "player-body-s2", "player-features-s1", "player-features-s2"}


def test_each_silhouette_has_a_sheet_of_its_18_animations_with_6_poses_in_s_and_ne(catalog, options):
    result = ps.review(layers_for(catalog, only=BODY_ONLY, frames=14), catalog, options)
    w, h = ps.WINDOW_WIDTH, ps.CELL_HEIGHT
    for silhouette in ("s1", "s2"):
        assert result.images[f"animations_{silhouette}_sheet.png"].shape == (18 * h, 12 * w, 4)


def test_the_poses_go_from_the_first_frame_to_the_last():
    assert ps._poses(0) == []
    assert ps._poses(1) == [0] and ps._poses(4) == [0, 1, 2, 3]
    assert ps._poses(12) == [0, 2, 4, 7, 9, 11]
    assert ps._poses(14)[0] == 0 and ps._poses(14)[-1] == 13 and len(set(ps._poses(14))) == 6


def test_an_animation_with_fewer_frames_than_poses_leaves_the_rest_blank(catalog, options):
    result = ps.review(layers_for(catalog, only=BODY_ONLY, frames=2), catalog, options)
    sheet = result.images["animations_s1_sheet.png"]
    w, h = ps.WINDOW_WIDTH, ps.CELL_HEIGHT
    assert sheet.shape == (18 * h, 12 * w, 4)
    background = np.array(BACKGROUND, dtype=np.uint8)
    third = sheet[: h, 2 * w : 3 * w]
    assert (third == background).all()  # the third pose does not exist
    assert not (sheet[:h, :w] == background).all()  # the first one does


def test_the_silhouettes_are_set_side_by_side_in_s_and_ne(catalog, options):
    result = ps.review(layers_for(catalog, only=BODY_ONLY, frames=2), catalog, options)
    w, h = ps.WINDOW_WIDTH, ps.CELL_HEIGHT
    assert result.images["silhouettes_sheet.png"].shape == (18 * h, 4 * w, 4)


def test_one_silhouette_has_no_comparison_sheet(catalog, options):
    result = ps.review(layers_for(catalog, only={"player-body-s1"}), catalog, options)
    assert "silhouettes_sheet.png" not in result.images and "animations_s1_sheet.png" in result.images
    assert "animations_s2_sheet.png" not in result.images


def test_every_silhouette_has_its_gifs(catalog, options):
    result = ps.review(layers_for(catalog, only=BODY_ONLY, frames=2), catalog, options)
    assert len(result.gifs) == 72
    assert {n for n in result.gifs if n.startswith("player_s2_")} == {
        f"player_s2_{spec.name}_{d}.gif" for spec in catalog.animations for d in ("s", "ne")
    }


def test_a_body_wider_than_a_cell_is_centred_in_its_cell_when_it_sleeps():
    image = np.zeros((1024, 1024, 4), dtype=np.uint8)
    image[500:520, 100:420] = (50, 50, 50, 255)  # a body lying to the left of the pivot
    assert ps._centred(image, (512.0, 512.0)) == (260.0, 512.0)
    low = np.zeros((1024, 1024, 4), dtype=np.uint8)
    low[560:600, 100:420] = (50, 50, 50, 255)  # a body that hangs below the pivot
    assert ps._centred(low, (512.0, 512.0)) == (260.0, 580.0)
    assert ps._centred(np.zeros((8, 8, 4), dtype=np.uint8), (4.0, 4.0)) == (4.0, 4.0)
    assert "sleep" in ps.CENTRED_ANIMATIONS and "walk" not in ps.CENTRED_ANIMATIONS


def test_the_sleep_cell_is_centred_and_the_others_are_not(catalog, options):
    wide = {name: FakeLayer(name, ["idle", "sleep"], (128, 128, 128), box=(300, 500, 600, 520))
            for name in ("player-body-s1",)}
    layers = wide
    session = ps._Session(layers, ps.Review())
    look = ps.Look("s1", "tone-3", "short", "brown", "workwear")
    def columns(animation):
        cell = session.look_cell(look, options, animation, "s", 0)
        return np.flatnonzero(cell[..., 3].any(axis=0))
    centred = columns("sleep")
    assert centred[0] > 0 and centred[-1] < ps.WINDOW_WIDTH - 1  # nothing is cut
    assert columns("idle")[0] == 0  # the pivot window cuts it
