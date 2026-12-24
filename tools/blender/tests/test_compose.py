"""The neutral composition of the layers of a frame and its comparison with
the reference render (spec 010, RF-13 and RF-15)."""
import json
import shutil

import numpy as np
import pytest

from sprite_export import compose, reference
from sprite_export.compose import Piece
from sprite_export.errors import ExportError

SIZE = 8


def canvas():
    return np.zeros((SIZE, SIZE, 4), dtype=np.uint8)


def square(colour, x0=0, y0=0, size=SIZE, alpha=255):
    image = canvas()
    image[y0 : y0 + size, x0 : x0 + size] = (*colour, alpha)
    return image


RED, GREEN, BLUE, WHITE = (255, 0, 0), (0, 255, 0), (0, 0, 255), (255, 255, 255)


# ---- order ------------------------------------------------------------------------------------


def kinds(pieces):
    return [piece.kind for piece in compose.order(pieces)]


def test_the_body_goes_first_and_then_from_the_furthest_to_the_nearest():
    pieces = [
        Piece("tool", square(RED), 0.5),
        Piece("hair", square(GREEN), 2.0),
        Piece("body", square(BLUE), 0.1),
        Piece("outfit", square(WHITE), 1.0),
    ]
    assert kinds(pieces) == ["body", "hair", "outfit", "tool"]


def test_a_tie_goes_features_outfit_hair_tool():
    pieces = [
        Piece("tool", square(RED), 1.0),
        Piece("hair", square(GREEN), 1.0),
        Piece("outfit", square(WHITE), 1.0),
        Piece("features", square(BLUE), 1.0),
    ]
    assert kinds(pieces) == ["features", "outfit", "hair", "tool"]


def test_without_depth_the_fixed_order_decides():
    pieces = [Piece("hair", square(GREEN), None), Piece("features", square(BLUE), None)]
    assert kinds(pieces) == ["features", "hair"]


def test_an_empty_piece_is_left_out():
    pieces = [Piece("body", square(BLUE), 1.0), Piece("features", canvas(), 1.0)]
    assert kinds(pieces) == ["body"]


def test_an_unknown_kind_is_an_error():
    with pytest.raises(ExportError) as raised:
        compose.order([Piece("hat", square(RED), 1.0)])
    assert raised.value.code == "compose.invalid"


# ---- over -------------------------------------------------------------------------------------


def test_a_nearer_opaque_layer_hides_the_one_behind():
    pieces = [Piece("body", square(BLUE), 3.0), Piece("hair", square(GREEN, 2, 2, 4), 1.0)]
    out = compose.compose(pieces)
    assert out[3, 3].tolist() == [0, 255, 0, 255]
    assert out[0, 0].tolist() == [0, 0, 255, 255]


def test_the_order_by_depth_changes_the_result():
    behind = [Piece("body", square(BLUE), 1.0), Piece("hair", square(GREEN, 0, 0, 4), 2.0), Piece("tool", square(RED, 0, 0, 4), 1.0)]
    front = [Piece("body", square(BLUE), 1.0), Piece("hair", square(GREEN, 0, 0, 4), 0.5), Piece("tool", square(RED, 0, 0, 4), 1.0)]
    assert compose.compose(behind)[1, 1].tolist() == [255, 0, 0, 255]
    assert compose.compose(front)[1, 1].tolist() == [0, 255, 0, 255]


def test_half_transparent_layers_mix_with_over():
    pieces = [Piece("body", square(BLUE), 1.0), Piece("hair", square(RED, alpha=128), 0.5)]
    out = compose.compose(pieces)
    r, g, b, a = out[0, 0].tolist()
    assert a == 255
    assert r == pytest.approx(128, abs=1)
    assert b == pytest.approx(127, abs=1)


def test_over_two_half_transparent_layers_gives_their_joint_alpha():
    pieces = [Piece("body", square(BLUE, alpha=128), 1.0), Piece("hair", square(RED, alpha=128), 0.5)]
    out = compose.compose(pieces)
    assert int(out[0, 0, 3]) == pytest.approx(191, abs=1)
    assert int(out[0, 0, 0]) == pytest.approx(170, abs=1)


def test_nothing_composes_to_a_transparent_canvas():
    assert not compose.compose([Piece("features", canvas(), None)], shape=(SIZE, SIZE)).any()


def test_without_pieces_the_shape_is_needed():
    with pytest.raises(ExportError) as raised:
        compose.compose([])
    assert raised.value.code == "compose.invalid"


def test_pieces_of_different_sizes_are_an_error():
    with pytest.raises(ExportError) as raised:
        compose.compose([Piece("body", square(BLUE), 1.0), Piece("hair", np.zeros((4, 4, 4), np.uint8), 1.0)])
    assert raised.value.code == "compose.invalid"


def test_the_body_and_the_hair_can_be_tinted_for_the_sheets():
    grey = square((128, 128, 128))
    ramps = {"body": [(0, 0, 0), (200, 100, 0)], "hair": [(0, 0, 0), (0, 0, 250)]}
    body = compose.compose([Piece("body", grey, 1.0)], ramps=ramps)
    outfit = compose.compose([Piece("outfit", grey, 1.0)], ramps=ramps)
    assert body[0, 0].tolist() == [100, 50, 0, 255]
    assert outfit[0, 0].tolist() == [128, 128, 128, 255]  # the outfit is never tinted


# ---- the layers of an export --------------------------------------------------------------------


@pytest.fixture(scope="module")
def body_export(tmp_path_factory):
    from conftest import CONFIG_PATH
    from fake_renderer import FakeRenderer
    from sprite_export.config import load_config
    from sprite_export.pipeline import run
    from sprite_export.progress import Progress

    folder = tmp_path_factory.mktemp("compose")
    (folder / "model.blend").write_bytes(b"b")
    manifest = {
        "model": "player-body-s1",
        "type": "player",
        "blend": "model.blend",
        "source": {"collection": "Body"},
        "directions": 8,
        "shadow": False,
        "depth": True,
        "animations": [
            {"name": "idle", "action": "idle", "start": 1, "end": 4, "loop": True},
            {"name": "dig", "action": "dig", "start": 1, "end": 4},
        ],
    }
    path = folder / "m.json"
    path.write_text(json.dumps(manifest))
    out = folder / "out"
    run(path, load_config(CONFIG_PATH), FakeRenderer(depth=lambda plan: 1.0), out, progress=Progress(lambda s: None))
    return out


def test_a_frame_of_the_layers_of_an_export_is_composed(body_export, tmp_path):
    from sprite_export.exported import ExportedModel
    from sprite_export.layers import LayerExport

    tool_dir = tmp_path / "tool"
    shutil.copytree(body_export, tool_dir)
    json_path = tool_dir / "player-body-s1.json"
    document = json.loads(json_path.read_text())
    document["animations"] = [a for a in document["animations"] if a["name"] == "dig"]
    json_path.write_text(json.dumps(document))
    body = LayerExport("player-body-s1", "body", ExportedModel(body_export))
    tool = LayerExport("player-tool-hoe", "tool", ExportedModel(tool_dir))

    idle = compose.compose_layers([body, tool], "idle", "s", 0)
    dig = compose.compose_layers([body, tool], "dig", "s", 0)

    assert np.array_equal(idle, body.model.frame("idle", "s", 0))  # the tool is not in idle
    assert dig.shape == idle.shape
    assert compose.pieces_of([body, tool], "dig", "s", 0)[1].depth == 1.0


# ---- reference --------------------------------------------------------------------------------


@pytest.fixture
def thresholds(config):
    return config.quality


def test_the_same_image_matches_its_reference(thresholds):
    image = square(BLUE, 1, 1, 6)
    result = reference.compare(image, image, thresholds)
    assert result.name == "reference"
    assert result.ok
    assert result.value == 0


def test_only_where_alpha_is_above_0_is_measured(thresholds):
    composed = square(BLUE, 0, 0, 4)
    ref = composed.copy()
    composed[6, 6] = (9, 9, 9, 0)  # colour under alpha 0 does not count
    assert reference.compare(composed, ref, thresholds).ok


def test_a_small_difference_everywhere_fails_by_the_mean(thresholds):
    ref = square((100, 100, 100))
    composed = square((103, 100, 100))  # 3/255 on every pixel, none above 24
    result = reference.compare(composed, ref, thresholds)
    assert not result.ok
    assert result.value == pytest.approx(3.0)
    assert any("media" in line for line in result.details)


def test_a_few_very_different_pixels_fail_by_their_share(thresholds):
    ref = np.zeros((40, 40, 4), np.uint8)
    ref[...] = (100, 100, 100, 255)
    composed = ref.copy()
    composed[0, :24] = (200, 100, 100, 255)  # 24 of 1600 pixels = 1.5 % above 24/255 (limit 1.25 %)
    result = reference.compare(composed, ref, thresholds)
    assert not result.ok
    assert result.value < 2  # the mean alone passes: 100 × 24 / 1600 = 1.5
    assert any("%" in line for line in result.details)


def test_exactly_the_limits_pass(thresholds):
    ref = np.zeros((10, 10, 4), np.uint8)
    ref[...] = (100, 100, 100, 255)
    composed = ref.copy()
    composed[0, 0] = (125, 100, 100, 255)  # 1 % of the pixels at 25/255
    composed[1:, :] = (101, 100, 100, 255)
    result = reference.compare(composed, ref, thresholds)
    assert result.ok, result.details


def test_a_layer_that_is_missing_counts_where_the_reference_has_alpha(thresholds):
    ref = square(BLUE)
    composed = canvas()
    assert not reference.compare(composed, ref, thresholds).ok


def test_two_transparent_images_match(thresholds):
    assert reference.compare(canvas(), canvas(), thresholds).ok


def test_images_of_different_sizes_are_an_error(thresholds):
    with pytest.raises(ExportError) as raised:
        reference.compare(canvas(), np.zeros((4, 4, 4), np.uint8), thresholds)
    assert raised.value.code == "compose.invalid"
