"""Reading an export back from its JSON and atlases (used by the review sheets
and the CI checks of the vertical slice)."""
import json

import numpy as np
import pytest

from fake_renderer import FakeRenderer
from sprite_export.errors import ExportError
from sprite_export.exported import ExportedModel
from sprite_export.pipeline import run
from sprite_export.png_io import read_png
from sprite_export.progress import Progress


def make_export(tmp_path, config, manifest_data, *, shadow=True, model="critter"):
    (tmp_path / "model.blend").write_bytes(b"b")
    manifest_data.update(
        {
            "model": model,
            "type": "wildlife",
            "directions": 4,
            "blend": "model.blend",
            "shadow": shadow,
            "animations": [
                {"name": "idle", "action": "idle", "start": 1, "end": 12, "loop": True},
                {"name": "walk", "action": "walk", "start": 1, "end": 6, "loop": True},
            ],
        }
    )
    path = tmp_path / "m.json"
    path.write_text(json.dumps(manifest_data))
    out, raw = tmp_path / "out", tmp_path / "raw"
    run(path, config, FakeRenderer(), out, progress=Progress(lambda s: None), keep_raw=raw)
    return out, raw


@pytest.fixture(scope="module")
def export_dir(tmp_path_factory):
    from conftest import CONFIG_PATH
    from sprite_export.config import load_config

    config = load_config(CONFIG_PATH)
    base = {
        "model": "critter",
        "type": "wildlife",
        "blend": "model.blend",
        "source": {"collection": "C"},
        "directions": 4,
        "animations": [],
    }
    return make_export(tmp_path_factory.mktemp("exp"), config, base)


def test_the_model_describes_itself(export_dir):
    out, _ = export_dir
    model = ExportedModel(out)
    assert model.name == "critter"
    assert model.canvas == (512, 512)
    assert model.directions == ("sw", "nw", "ne", "se")
    assert model.animations == ("idle", "walk")
    assert model.frame_count("idle") == 6  # 12 source frames at 24 fps = 0.5 s
    assert model.frame_count("walk") == 3


def test_a_frame_is_rebuilt_in_its_canvas_position(export_dir):
    out, raw = export_dir
    model = ExportedModel(out)
    frame = model.frame("idle", "sw", 0)
    assert frame.shape == (512, 512, 4)
    original = read_png(raw / "critter_idle_sw_000_body.png")
    painted = original[..., 3] > 0
    assert np.array_equal(frame[..., 3], original[..., 3])
    assert np.array_equal(frame[painted], original[painted])


def test_the_shadow_pass_is_available_when_it_was_exported(export_dir):
    out, _ = export_dir
    model = ExportedModel(out)
    assert model.has_shadow
    shadow = model.frame("idle", "sw", 0, "shadow")
    assert shadow.shape == (512, 512, 4)
    assert (shadow[..., 3] > 0).any()


def test_pivot_and_trimmed_width_come_from_the_json(export_dir):
    out, _ = export_dir
    model = ExportedModel(out)
    pivot = model.pivot("idle", "sw", 0)
    assert pivot == (256.0, 256.0)
    assert model.body_width("idle", "sw", 0) > 0


def test_an_export_without_shadow_has_no_shadow_pass(tmp_path, config, manifest_data):
    out, _ = make_export(tmp_path, config, manifest_data, shadow=False)
    model = ExportedModel(out)
    assert not model.has_shadow
    with pytest.raises(ExportError) as raised:
        model.frame("idle", "sw", 0, "shadow")
    assert raised.value.code == "exported.no_shadow"


@pytest.mark.parametrize(
    "animation,direction,index",
    [("run", "sw", 0), ("idle", "s", 0), ("idle", "sw", 99), ("idle", "sw", -1)],
)
def test_an_unknown_frame_is_an_error(export_dir, animation, direction, index):
    out, _ = export_dir
    with pytest.raises(ExportError) as raised:
        ExportedModel(out).frame(animation, direction, index)
    assert raised.value.code == "exported.missing_frame"


def test_a_folder_without_an_export_is_an_error(tmp_path):
    with pytest.raises(ExportError) as raised:
        ExportedModel(tmp_path)
    assert raised.value.code in ("output.no_registry", "exported.no_json")


def test_a_missing_atlas_is_an_error(tmp_path, config, manifest_data):
    out, _ = make_export(tmp_path, config, manifest_data)
    next(out.glob("*_body_00.png")).unlink()
    with pytest.raises(ExportError) as raised:
        ExportedModel(out).frame("idle", "sw", 0)
    assert raised.value.code == "exported.missing_atlas"


def test_a_json_without_the_expected_keys_is_an_error(tmp_path, config, manifest_data):
    out, _ = make_export(tmp_path, config, manifest_data)
    json_path = out / "critter.json"
    data = json.loads(json_path.read_text())
    del data["animations"]
    json_path.write_text(json.dumps(data))
    with pytest.raises(ExportError) as raised:
        ExportedModel(out)
    assert raised.value.code == "exported.invalid_json"


def test_atlases_are_read_once(export_dir, monkeypatch):
    out, _ = export_dir
    model = ExportedModel(out)
    reads = []
    from sprite_export import exported

    real = exported.read_png
    monkeypatch.setattr(exported, "read_png", lambda p: reads.append(p) or real(p))
    model.frame("idle", "sw", 0)
    model.frame("idle", "sw", 1)
    assert len(reads) == 1


def test_a_json_that_is_not_json_is_an_error(tmp_path, config, manifest_data):
    out, _ = make_export(tmp_path, config, manifest_data)
    (out / "critter.json").write_text("{ nope", encoding="utf-8")
    with pytest.raises(ExportError) as raised:
        ExportedModel(out)
    assert raised.value.code == "exported.invalid_json"


def test_an_empty_shadow_is_an_empty_frame(tmp_path, config, manifest_data):
    out, _ = make_export(tmp_path, config, manifest_data)
    json_path = out / "critter.json"
    data = json.loads(json_path.read_text())
    data["animations"][0]["directions"]["sw"][0]["shadow"] = {"empty": True}
    json_path.write_text(json.dumps(data))
    frame = ExportedModel(out).frame("idle", "sw", 0, "shadow")
    assert frame.shape == (512, 512, 4)
    assert not frame.any()


def test_the_atlases_are_listed_with_their_pass_and_size(export_dir):
    out, _ = export_dir
    model = ExportedModel(out)
    atlases = model.atlases
    assert {a["pass"] for a in atlases} == {"body", "shadow"}
    body = next(a for a in atlases if a["pass"] == "body")
    assert body["name"] == "critter_body_00"
    assert body["file"] == "critter_body_00.png"
    assert body["width"] > 0 and body["height"] > 0
    assert (out / body["file"]).stat().st_size == body["bytes"]


def test_the_names_of_all_the_frames_are_listed(export_dir):
    out, _ = export_dir
    names = ExportedModel(out).frame_names()
    assert "critter_idle_sw_000" in names
    assert "critter_walk_se_002" in names
    assert len(names) == 4 * (6 + 3)


def test_a_folder_with_several_models_is_read_by_the_name_of_the_json(tmp_path, config, manifest_data):
    import shutil

    out, _ = make_export(tmp_path / "one", config, manifest_data) if (tmp_path / "one").mkdir() is None else (None, None)
    flat = tmp_path / "flat"
    flat.mkdir()
    for item in out.iterdir():
        if not item.name.startswith("."):
            shutil.copy(item, flat / item.name)
    model = ExportedModel(flat, json_name="critter.json")
    assert model.name == "critter"
    assert model.frame("idle", model.directions[0], 0).shape[2] == 4
    with pytest.raises(ExportError) as error:
        ExportedModel(flat)
    assert error.value.code in ("exported.no_json", "output.registry_invalid")


def test_the_pivot_of_an_empty_frame_is_the_centre_of_the_canvas(tmp_path):
    from sprite_export.exported import ExportedModel

    (tmp_path / "m.json").write_text(
        '{"model": "m", "canvas": {"width": 1024, "height": 1024}, "directions": ["s"], "passes": {"body": {"atlases": []}},'
        ' "animations": [{"name": "idle", "loop": true, "frames": 1,'
        ' "directions": {"s": [{"name": "m_idle_s_000", "index": 0, "body": {"empty": true}}]}}]}',
        encoding="utf-8",
    )
    model = ExportedModel(tmp_path, json_name="m.json")
    assert model.is_empty("idle", "s", 0)
    assert model.pivot("idle", "s", 0) == (512.0, 512.0)
    assert model.body_width("idle", "s", 0) == 0


def test_an_atlas_in_webp_is_read_from_the_file_named_in_the_json(tmp_path, config, manifest_data):
    from sprite_export import webp_io

    out, _ = make_export(tmp_path, config, manifest_data)
    before = ExportedModel(out)
    expected = before.frame("idle", before.directions[0], 0)
    document = json.loads((out / "critter.json").read_text(encoding="utf-8"))
    for content in document["passes"].values():
        for atlas in content["atlases"]:
            png = out / atlas["file"]
            webp = out / f"{atlas['name']}.webp"
            webp.write_bytes(webp_io.encode_lossless(read_png(png)))
            png.unlink()
            atlas["file"] = webp.name
    (out / "critter.json").write_text(json.dumps(document), encoding="utf-8")
    model = ExportedModel(out, json_name="critter.json")
    assert np.array_equal(model.frame("idle", model.directions[0], 0), expected)
    assert all(a["file"].endswith(".webp") and a["bytes"] > 0 for a in model.atlases)
