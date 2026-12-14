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
    assert len(result.gifs) == 36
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
