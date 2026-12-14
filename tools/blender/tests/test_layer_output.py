"""The output of a layer of the player (spec 010, plan 3.1): atlases per clip,
the depth of each frame and empty frames."""
import json

import pytest

from fake_renderer import FakeRenderer
from sprite_export import naming
from sprite_export.atlas_json import (
    AnimationInfo,
    AtlasInfo,
    FrameRecord,
    ModelInfo,
    PassEntry,
    build_model_json,
)
from sprite_export.errors import ExportError
from sprite_export.exported import ExportedModel
from sprite_export.pipeline import run
from sprite_export.progress import Progress
from sprite_export.verify import verify_export

DIRECTIONS = ("s", "sw", "w", "nw", "n", "ne", "e", "se")


def write_manifest(tmp_path, data):
    (tmp_path / "model.blend").write_bytes(b"blend")
    path = tmp_path / f"{data['model']}.json"
    path.write_text(json.dumps(data), encoding="utf-8")
    return path


@pytest.fixture
def layer_data(manifest_data):
    """The hair short on s1: 6 frames of idle and 6 of walk at 24 fps."""
    manifest_data.update(
        {
            "model": "player-hair-short-s1",
            "type": "player",
            "blend": "model.blend",
            "shadow": False,
            "source": {"collection": "Hair_short"},
            "layer": {"kind": "hair", "variant": "short", "silhouette": "s1"},
            "holdout": ["Body"],
            "depth": True,
            "atlas_group": "clip",
            "animations": [
                {"name": "idle", "action": "idle", "start": 1, "end": 12, "loop": True},
                {"name": "walk", "action": "walk", "start": 1, "end": 12, "loop": True},
            ],
        }
    )
    return manifest_data


def export(tmp_path, data, config, renderer=None, **kwargs):
    kwargs.setdefault("progress", Progress(lambda line: None))
    return run(
        write_manifest(tmp_path, data), config, renderer or FakeRenderer(depth=lambda plan: 1.0),
        tmp_path / "out", **kwargs,
    )


def document(tmp_path, model):
    return json.loads((tmp_path / "out" / f"{model}.json").read_text(encoding="utf-8"))


# ---- names ------------------------------------------------------------------------------------


def test_the_atlas_of_a_clip_is_named_after_its_animation_and_direction():
    assert naming.clip_atlas_name("player-body-s1", "walk", "ne", "body", 0) == (
        "player-body-s1_walk_ne_body_00"
    )
    assert naming.clip_atlas_image_filename("player-body-s1", "walk", "ne", "body", 3) == (
        "player-body-s1_walk_ne_body_03.png"
    )


def test_the_atlas_of_a_clip_checks_its_pass_and_number():
    with pytest.raises(ExportError) as raised:
        naming.clip_atlas_name("m", "walk", "s", "glow", 0)
    assert raised.value.code == "naming.unknown_pass"
    with pytest.raises(ExportError) as raised:
        naming.clip_atlas_name("m", "walk", "s", "body", 100)
    assert raised.value.code == "naming.index_out_of_range"


# ---- atlases per clip -------------------------------------------------------------------------


def test_each_clip_is_packed_apart(tmp_path, layer_data, config):
    summary = export(tmp_path, layer_data, config)

    names = [atlas.name for atlas in summary.atlases["body"]]
    assert names == [
        f"player-hair-short-s1_{animation}_{direction}_body_00"
        for animation in ("idle", "walk")
        for direction in DIRECTIONS
    ]
    doc = document(tmp_path, "player-hair-short-s1")
    for animation in doc["animations"]:
        for direction, frames in animation["directions"].items():
            wanted = f"player-hair-short-s1_{animation['name']}_{direction}_body_00"
            assert {frame["body"]["atlas"] for frame in frames} == {wanted}
    for name in names:
        assert (tmp_path / "out" / f"{name}.png").is_file()


def test_the_limit_of_atlases_counts_per_clip(tmp_path, layer_data, config_data):
    from sprite_export.config import parse_config

    config_data["atlas"]["max_per_pass"] = 1
    config = parse_config(config_data)

    summary = export(tmp_path, layer_data, config)

    assert len(summary.atlases["body"]) == 16  # one per clip, each within the limit


def test_a_clip_that_needs_too_many_atlases_names_the_clip(tmp_path, layer_data, config_data):
    from sprite_export.config import parse_config

    canvas = 512
    config_data["atlas"].update(max_size=canvas)
    config_data["canvas"].update(default=canvas, allowed=[canvas])
    config_data["atlas"]["max_per_pass"] = 1
    config = parse_config(config_data)

    with pytest.raises(ExportError) as raised:
        export(tmp_path, layer_data, config, FakeRenderer(body_size=300, depth=lambda plan: 1.0))
    assert raised.value.code == "naming.too_many_atlases"
    assert raised.value.context["animation"] == "idle"
    assert raised.value.context["direction"] == "s"


def test_an_export_per_clip_reads_back_and_verifies(tmp_path, layer_data, config):
    export(tmp_path, layer_data, config, keep_raw=tmp_path / "raw")
    model = ExportedModel(tmp_path / "out")

    assert model.frame("walk", "ne", 2).shape == (512, 512, 4)
    assert verify_export(tmp_path / "out", tmp_path / "raw", config) == []


def test_a_model_without_the_new_fields_gives_the_same_bytes(tmp_path, manifest_data, config):
    from test_pipeline import snapshot

    manifest_data.update({"blend": "model.blend"})
    first = tmp_path / "a"
    first.mkdir()
    export(first, manifest_data, config)
    second = tmp_path / "b"
    second.mkdir()
    manifest_data.update({"depth": False, "atlas_group": "model"})
    export(second, manifest_data, config)

    assert snapshot(first / "out") == snapshot(second / "out")
    doc = document(first, "test-quadruped")
    frame = doc["animations"][0]["directions"]["s"][0]
    assert list(frame) == ["name", "index", "body", "shadow"]
    assert doc["passes"]["body"]["atlases"][0]["name"] == "test-quadruped_body_00"


# ---- depth ------------------------------------------------------------------------------------


def test_each_frame_records_its_depth_in_tiles_with_3_decimals(tmp_path, layer_data, config):
    export(tmp_path, layer_data, config, FakeRenderer(depth=lambda plan: 1.23456 + plan.index))

    doc = document(tmp_path, "player-hair-short-s1")
    frames = doc["animations"][1]["directions"]["e"]
    assert [frame["depth"] for frame in frames] == [1.235, 2.235, 3.235, 4.235, 5.235, 6.235]
    assert list(frames[0]) == ["name", "index", "depth", "body"]
    model = ExportedModel(tmp_path / "out")
    assert model.depth("walk", "e", 1) == 2.235


def test_a_model_without_depth_has_none_in_its_frames(tmp_path, manifest_data, config):
    manifest_data["blend"] = "model.blend"
    export(tmp_path, manifest_data, config, FakeRenderer(depth=lambda plan: 9.0))

    model = ExportedModel(tmp_path / "out")
    assert model.depth("idle", "s", 0) is None


def test_a_renderer_that_forgets_the_depth_aborts(tmp_path, layer_data, config):
    with pytest.raises(ExportError) as raised:
        export(tmp_path, layer_data, config, FakeRenderer(depth=None))
    assert raised.value.code == "render.missing_depth"
    assert raised.value.context["frame"] == "player-hair-short-s1_idle_s_000"


@pytest.mark.parametrize("value", [float("nan"), float("inf"), "1"])
def test_a_depth_that_is_not_a_number_aborts(tmp_path, layer_data, config, value):
    with pytest.raises(ExportError) as raised:
        export(tmp_path, layer_data, config, FakeRenderer(depth=lambda plan: value))
    assert raised.value.code == "render.invalid_depth"


# ---- empty frames -----------------------------------------------------------------------------


def empty_back(plan):
    return "empty_body" if plan.direction in ("n", "ne", "nw") else None


@pytest.mark.parametrize(
    "layer",
    [
        {"kind": "hair", "variant": "short", "silhouette": "s1"},
        {"kind": "features", "silhouette": "s1"},
        {"kind": "tool", "variant": "hoe"},
    ],
)
def test_a_layer_that_can_be_hidden_writes_its_empty_frames(tmp_path, layer_data, config, layer):
    layer_data["layer"] = layer
    modes = {
        naming.frame_name("player-hair-short-s1", a, d, i): "empty_body"
        for a in ("idle", "walk")
        for d in ("n", "ne", "nw")
        for i in range(6)
    }
    summary = export(
        tmp_path, layer_data, config, FakeRenderer(modes=modes, depth=lambda plan: 1.0),
        keep_raw=tmp_path / "raw",
    )

    doc = document(tmp_path, "player-hair-short-s1")
    back = doc["animations"][0]["directions"]["n"][0]
    assert back["body"] == {"empty": True}
    assert back["depth"] == 1.0
    front = doc["animations"][0]["directions"]["s"][0]
    assert front["body"]["atlas"] == "player-hair-short-s1_idle_s_body_00"
    # A clip with every frame empty has no atlas.
    names = [atlas.name for atlas in summary.atlases["body"]]
    assert not any("_n_" in name or "_ne_" in name or "_nw_" in name for name in names)
    model = ExportedModel(tmp_path / "out")
    assert not model.frame("idle", "n", 0).any()
    assert verify_export(tmp_path / "out", tmp_path / "raw", config) == []


@pytest.mark.parametrize(
    "layer",
    [
        None,
        {"kind": "body", "silhouette": "s1"},
        {"kind": "outfit", "variant": "workwear", "silhouette": "s1"},
    ],
)
def test_an_empty_body_is_still_an_error_elsewhere(tmp_path, layer_data, config, layer):
    if layer is None:
        del layer_data["layer"]
    else:
        layer_data["layer"] = layer
    if layer is not None and layer["kind"] == "body":
        del layer_data["holdout"]
    name = "player-hair-short-s1_idle_s_000"
    with pytest.raises(ExportError) as raised:
        export(
            tmp_path, layer_data, config,
            FakeRenderer(modes={name: "empty_body"}, depth=lambda plan: 1.0),
        )
    assert raised.value.code == "trim.empty_body"


# ---- the JSON on its own ----------------------------------------------------------------------


def model_info(**changes):
    values = dict(
        model="m",
        model_type="player",
        canvas=512,
        directions=("s",),
        has_shadow=False,
        pivot_canvas=(256.0, 256.0),
    )
    values.update(changes)
    return ModelInfo(**values)


def test_the_json_refuses_an_empty_body_unless_the_model_allows_it(config):
    record = FrameRecord("idle", "s", 0, PassEntry(True, None, None, None), None)
    with pytest.raises(ExportError) as raised:
        build_model_json(model_info(), {"body": []}, [AnimationInfo("idle", True)], [record], config)
    assert raised.value.code == "json.invalid_entry"

    doc = build_model_json(
        model_info(empty_body=True), {"body": []}, [AnimationInfo("idle", True)], [record], config
    )
    assert doc["animations"][0]["directions"]["s"][0]["body"] == {"empty": True}


def test_the_json_writes_the_depth_only_when_the_record_has_it(config):
    entry = PassEntry(False, 0, (0, 0, 4, 4), (10, 10))
    atlases = {"body": [AtlasInfo("m_idle_s_body_00", 8, 8)]}
    records = [
        FrameRecord("idle", "s", 0, entry, None, depth=0.5),
        FrameRecord("idle", "s", 1, entry, None),
    ]
    doc = build_model_json(model_info(), atlases, [AnimationInfo("idle", True)], records, config)
    frames = doc["animations"][0]["directions"]["s"]
    assert frames[0]["depth"] == 0.5
    assert "depth" not in frames[1]


def test_the_quality_script_reads_the_kind_of_the_layer_and_skips_its_empty_frames(
    tmp_path, layer_data, config, capsys
):
    """The first chunk of the player in the CI failed with a KeyError of the pivot of
    an empty frame: the script did not tell the checks that it was a layer."""
    import importlib.util

    from conftest import TOOL_DIR

    layer_data["layer"] = {"kind": "hair", "variant": "short", "silhouette": "s1"}
    modes = {
        naming.frame_name("player-hair-short-s1", a, d, i): "empty_body"
        for a in ("idle", "walk")
        for d in ("n", "ne", "nw")
        for i in range(6)
    }
    export(tmp_path, layer_data, config, FakeRenderer(modes=modes, depth=lambda plan: 1.0))
    spec = importlib.util.spec_from_file_location("vertical_checks", TOOL_DIR / "ci" / "vertical_checks.py")
    script = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(script)
    script.main([
        "--manifest", str(tmp_path / "player-hair-short-s1.json"), "--out", str(tmp_path / "out"),
        "--artifacts", str(tmp_path / "art"), "--summary", str(tmp_path / "summary.md"),
    ])
    printed = capsys.readouterr().out
    assert "CHECK empty_frames: OK 36 / 36" in printed
    assert "CHECK pivot_center" in printed
    assert "Traceback" not in printed


# ---- a subset of the directions (the reference renders) ------------------------------------------


def test_a_manifest_can_render_only_some_directions_and_keeps_the_order_of_the_type(tmp_path, layer_data, config):
    layer_data["only_directions"] = ["ne", "s"]
    layer_data.pop("holdout")
    layer_data["layer"] = {"kind": "body", "silhouette": "s1"}
    export(tmp_path, layer_data, config)
    doc = document(tmp_path, "player-hair-short-s1")
    assert doc["directions"] == ["s", "ne"]
    for animation in doc["animations"]:
        assert list(animation["directions"]) == ["s", "ne"]
    model = ExportedModel(tmp_path / "out")
    assert model.animation_directions("idle") == ("s", "ne")


@pytest.mark.parametrize("value", [[], ["x"], ["s", "s"], "s", [1]])
def test_the_subset_of_directions_must_be_a_list_of_known_distinct_directions(tmp_path, layer_data, config, value):
    from sprite_export.pipeline import ValidationFailed

    layer_data["only_directions"] = value
    with pytest.raises(ValidationFailed) as raised:
        export(tmp_path, layer_data, config)
    assert [e.context.get("field") for e in raised.value.report.errors] == ["only_directions"]


def test_the_expectations_of_a_subset_name_only_its_frames(tmp_path, layer_data, config):
    from sprite_export import vertical

    layer_data["only_directions"] = ["s"]
    path = write_manifest(tmp_path, layer_data)
    expected = vertical.expectations(path, config, 24.0)
    assert expected.names and all("_s_" in name for name in expected.names)
