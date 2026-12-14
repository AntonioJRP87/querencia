"""The coherence between the layers of the player (spec 010, RF-9): the same
frames, duration, pivot and canvas in each animation and direction."""
import json
import shutil

import pytest

from fake_renderer import FakeRenderer
from sprite_export.exported import ExportedModel
from sprite_export.layers import Incoherence, LayerExport, check_layers, coherence_result
from sprite_export.pipeline import run
from sprite_export.progress import Progress


@pytest.fixture(scope="module")
def base_export(tmp_path_factory):
    """One exported layer with idle (loop, 6 frames) and dig (once, 6 frames)
    in the 8 directions; each test copies it and changes its JSON."""
    from conftest import CONFIG_PATH
    from sprite_export.config import load_config

    folder = tmp_path_factory.mktemp("layer")
    (folder / "model.blend").write_bytes(b"b")
    manifest = {
        "model": "player-body-s1",
        "type": "player",
        "blend": "model.blend",
        "source": {"collection": "Body"},
        "directions": 8,
        "shadow": False,
        "animations": [
            {"name": "idle", "action": "idle", "start": 1, "end": 12, "loop": True},
            {"name": "dig", "action": "dig", "start": 1, "end": 11},
        ],
    }
    path = folder / "player-body-s1.json"
    path.write_text(json.dumps(manifest))
    out = folder / "out"
    run(path, load_config(CONFIG_PATH), FakeRenderer(), out, progress=Progress(lambda s: None))
    return out


@pytest.fixture
def make_layer(base_export, tmp_path):
    """A copy of the base export as the layer ``name``, with ``change``
    applied to its JSON."""

    def make(name, kind, change=None):
        out = tmp_path / name
        shutil.copytree(base_export, out)
        json_path = out / "player-body-s1.json"
        document = json.loads(json_path.read_text())
        document["model"] = name
        if change is not None:
            change(document)
        json_path.write_text(json.dumps(document))
        return LayerExport(name=name, kind=kind, model=ExportedModel(out))

    return make


def animation(document, name):
    return next(a for a in document["animations"] if a["name"] == name)


def only_dig(document):
    document["animations"] = [animation(document, "dig")]


def fields(found):
    return [(i.layer, i.animation, i.direction, i.field) for i in found]


# ---- coherent layers --------------------------------------------------------------------------


def test_layers_made_alike_are_coherent(make_layer):
    layers = [
        make_layer("player-body-s1", "body"),
        make_layer("player-features-s1", "features"),
        make_layer("player-hair-short-s1", "hair"),
        make_layer("player-tool-hoe", "tool", only_dig),
    ]
    assert check_layers(layers) == []
    result = coherence_result(layers)
    assert result.name == "layer_coherence"
    assert result.ok
    assert result.value == 0


def test_one_layer_alone_is_coherent(make_layer):
    assert check_layers([make_layer("player-body-s1", "body")]) == []


def test_no_layers_is_coherent():
    assert check_layers([]) == []


def test_empty_frames_have_no_pivot_to_compare(make_layer):
    def hide_back(document):
        for frame in animation(document, "idle")["directions"]["n"]:
            frame["body"] = {"empty": True}

    layers = [make_layer("player-body-s1", "body"), make_layer("player-features-s1", "features", hide_back)]
    assert check_layers(layers) == []


# ---- each incoherence apart -------------------------------------------------------------------


def test_another_number_of_frames_is_reported(make_layer):
    def shorter(document):
        idle = animation(document, "idle")
        idle["directions"]["e"] = idle["directions"]["e"][:-1]

    found = check_layers([make_layer("player-body-s1", "body"), make_layer("player-hair-short-s1", "hair", shorter)])

    assert fields(found) == [("player-hair-short-s1", "idle", "e", "frames")]
    assert found[0].expected == 6
    assert found[0].found == 5


def test_another_duration_is_reported(make_layer):
    def faster(document):
        document["fps"] = 24

    found = check_layers([make_layer("player-body-s1", "body"), make_layer("player-hair-short-s1", "hair", faster)])

    assert ("player-hair-short-s1", None, None, "fps") in fields(found)


def test_a_loop_that_is_not_a_loop_in_another_layer_is_reported(make_layer):
    def once(document):
        animation(document, "idle")["loop"] = False

    found = check_layers([make_layer("player-body-s1", "body"), make_layer("player-hair-short-s1", "hair", once)])

    assert fields(found) == [("player-hair-short-s1", "idle", None, "loop")]


def test_another_pivot_is_reported_with_its_frame(make_layer):
    def moved(document):
        animation(document, "dig")["directions"]["sw"][3]["body"]["pivot_canvas"]["x"] += 1

    found = check_layers([make_layer("player-body-s1", "body"), make_layer("player-outfit-workwear-s1", "outfit", moved)])

    assert fields(found) == [("player-outfit-workwear-s1", "dig", "sw", "pivot")]
    assert found[0].index == 3


def test_another_canvas_is_reported(make_layer):
    def bigger(document):
        document["canvas"] = {"width": 1024, "height": 1024}

    found = check_layers([make_layer("player-body-s1", "body"), make_layer("player-hair-short-s1", "hair", bigger)])

    assert fields(found) == [("player-hair-short-s1", None, None, "canvas")]


def test_a_missing_direction_is_reported(make_layer):
    def without_ne(document):
        del animation(document, "idle")["directions"]["ne"]
        document["directions"] = [d for d in document["directions"] if d != "ne"]

    found = check_layers([make_layer("player-body-s1", "body"), make_layer("player-hair-short-s1", "hair", without_ne)])

    assert ("player-hair-short-s1", "idle", "ne", "direction") in fields(found)


def test_a_full_layer_without_an_animation_is_reported(make_layer):
    found = check_layers([make_layer("player-body-s1", "body"), make_layer("player-hair-short-s1", "hair", only_dig)])

    assert fields(found) == [("player-hair-short-s1", "idle", None, "animation")]


def test_an_animation_that_the_body_does_not_have_is_reported(make_layer):
    def extra(document):
        copy = json.loads(json.dumps(animation(document, "idle")))
        copy["name"] = "wave"
        document["animations"].append(copy)

    found = check_layers([make_layer("player-body-s1", "body"), make_layer("player-tool-hoe", "tool", extra)])

    assert fields(found) == [("player-tool-hoe", "wave", None, "animation")]


def test_a_tool_is_only_compared_in_its_animations(make_layer):
    def shorter_dig(document):
        dig = animation(document, "dig")
        dig["directions"]["s"] = dig["directions"]["s"][:-2]
        document["animations"] = [dig]

    found = check_layers([make_layer("player-body-s1", "body"), make_layer("player-tool-hoe", "tool", shorter_dig)])

    assert fields(found) == [("player-tool-hoe", "dig", "s", "frames")]


def test_without_the_body_the_first_full_layer_is_the_reference(make_layer):
    found = check_layers(
        [make_layer("player-tool-hoe", "tool", only_dig), make_layer("player-hair-short-s1", "hair")]
    )
    assert found == []


def test_only_tools_are_compared_with_the_first_one(make_layer):
    found = check_layers(
        [make_layer("player-tool-hoe", "tool", only_dig), make_layer("player-tool-spade", "tool", only_dig)]
    )
    assert found == []


def test_every_incoherence_comes_together_and_fails_the_check(make_layer):
    def several(document):
        document["canvas"] = {"width": 1024, "height": 1024}
        animation(document, "idle")["loop"] = False

    layers = [
        make_layer("player-body-s1", "body"),
        make_layer("player-hair-short-s1", "hair", several),
        make_layer("player-features-s1", "features", only_dig),
    ]
    found = check_layers(layers)
    assert len(found) == 3

    result = coherence_result(layers)
    assert not result.ok
    assert result.value == 3
    assert result.limit == 0
    assert len(result.details) == 3
    assert all(isinstance(line, str) and "player-" in line for line in result.details)


def test_an_incoherence_describes_itself():
    item = Incoherence("player-hair-short-s1", "idle", "e", "frames", 6, 5, index=None)
    text = item.describe()
    assert "player-hair-short-s1" in text and "idle" in text and "e" in text
    assert "6" in text and "5" in text
