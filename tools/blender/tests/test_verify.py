import json
import os

import numpy as np
import pytest

from fake_renderer import FakeRenderer
from sprite_export import verify
from sprite_export.errors import ExitCode, ExportError
from sprite_export.pipeline import run
from sprite_export.png_io import read_png, write_png
from sprite_export.progress import Progress
from sprite_export.verify import verify_export


@pytest.fixture
def exported(tmp_path, config, manifest_data):
    (tmp_path / "model.blend").write_bytes(b"b")
    manifest_data["type"] = "wildlife"
    manifest_data["directions"] = 4
    manifest_data["blend"] = "model.blend"
    manifest_data["animations"] = [{"name": "idle", "action": "idle", "start": 1, "end": 12}]
    path = tmp_path / "m.json"
    path.write_text(json.dumps(manifest_data))
    run(path, config, FakeRenderer(), tmp_path / "out", progress=Progress(lambda s: None),
        keep_raw=tmp_path / "raw")
    return tmp_path / "out", tmp_path / "raw"


def test_a_good_export_has_no_differences(exported, config):
    out, raw = exported
    assert verify_export(out, raw, config) == []


def test_a_changed_atlas_pixel_is_reported_with_its_frame(exported, config):
    out, raw = exported
    atlas = next(out.glob("*_body_00.png"))
    image = read_png(atlas)
    image[image[..., 3] > 0] = (1, 2, 3, 255)
    write_png(atlas, image)
    problems = verify_export(out, raw, config)
    assert problems and all("(body)" in p for p in problems)
    assert any("test-quadruped_idle_" in p for p in problems)


def test_a_changed_alpha_is_reported(exported, config):
    out, raw = exported
    atlas = next(out.glob("*_shadow_00.png"))
    image = read_png(atlas)
    image[..., 3] = np.where(image[..., 3] > 0, 255, 0)
    write_png(atlas, image)
    assert any("alfa" in p for p in verify_export(out, raw, config))


def test_a_changed_colour_under_the_same_alpha_is_reported(exported, config):
    out, raw = exported
    atlas = next(out.glob("*_body_00.png"))
    image = read_png(atlas)
    image[..., 0] = (image[..., 0].astype(int) + 1) % 256
    write_png(atlas, image)
    assert any("color" in p for p in verify_export(out, raw, config))


def test_a_missing_raw_render_is_reported(exported, config):
    out, raw = exported
    (raw / "test-quadruped_idle_sw_000_body.png").unlink()
    problems = verify_export(out, raw, config)
    assert problems == [
        "test-quadruped_idle_sw_000 (body): falta el render sin recortar test-quadruped_idle_sw_000_body.png"
    ]


def test_a_raw_render_of_another_size_is_reported(exported, config):
    out, raw = exported
    write_png(raw / "test-quadruped_idle_sw_000_body.png", np.zeros((64, 64, 4), dtype=np.uint8))
    assert "el render mide 64x64" in verify_export(out, raw, config)[0]


def test_a_foreign_json_in_the_folder_does_not_disturb_the_verification(exported, config):
    out, raw = exported
    (out / "notes.json").write_text("{}")
    assert verify_export(out, raw, config) == []


def test_without_the_registry_the_model_json_cannot_be_found(exported, config):
    out, raw = exported
    (out / ".querencia_export").unlink()
    with pytest.raises(ExportError) as raised:
        verify_export(out, raw, config)
    assert raised.value.code == "verify.no_json"


def test_a_registry_with_two_model_jsons_is_refused(exported, config):
    out, raw = exported
    registry = json.loads((out / ".querencia_export").read_text())
    registry["files"].append("second.json")
    (out / ".querencia_export").write_text(json.dumps(registry))
    with pytest.raises(ExportError) as raised:
        verify_export(out, raw, config)
    assert raised.value.code == "verify.no_json"


def test_main_returns_zero_for_a_good_export(exported, capsys):
    out, raw = exported
    assert verify.main([str(out), str(raw)]) == ExitCode.OK
    assert "coinciden" in capsys.readouterr().out


def test_main_returns_an_error_code_and_lists_the_problems(exported, capsys):
    out, raw = exported
    (raw / "test-quadruped_idle_sw_000_body.png").unlink()
    assert verify.main([str(out), str(raw)]) == ExitCode.RENDER
    assert "falta el render" in capsys.readouterr().out


def test_main_reports_usage_and_a_missing_json(tmp_path, capsys):
    assert verify.main([]) == ExitCode.USAGE
    assert verify.main([str(tmp_path), str(tmp_path)]) == ExitCode.USAGE
    assert "Uso" in capsys.readouterr().out


def test_main_reads_the_process_arguments(exported, monkeypatch):
    out, raw = exported
    monkeypatch.setattr("sys.argv", ["verify", str(out), str(raw)])
    assert verify.main() == ExitCode.OK


def test_a_model_without_shadow_is_verified_on_the_body_only(tmp_path, config, manifest_data):
    (tmp_path / "model.blend").write_bytes(b"b")
    manifest_data.update(type="wildlife", directions=4, blend="model.blend", shadow=False)
    manifest_data["animations"] = [{"name": "idle", "action": "idle", "start": 1, "end": 12}]
    path = tmp_path / "m.json"
    path.write_text(json.dumps(manifest_data))
    run(path, config, FakeRenderer(), tmp_path / "out", progress=Progress(lambda s: None),
        keep_raw=tmp_path / "raw")
    assert verify_export(tmp_path / "out", tmp_path / "raw", config) == []


def test_a_noisy_body_verifies_against_the_cleaned_render(tmp_path, config, manifest_data):
    (tmp_path / "model.blend").write_bytes(b"b")
    manifest_data["type"] = "wildlife"
    manifest_data["directions"] = 4
    manifest_data["blend"] = "model.blend"
    manifest_data["animations"] = [{"name": "idle", "action": "idle", "start": 1, "end": 12}]
    path = tmp_path / "m.json"
    path.write_text(json.dumps(manifest_data))
    name = "test-quadruped_idle_sw_000"
    run(path, config, FakeRenderer(modes={name: "noisy_body"}), tmp_path / "out",
        progress=Progress(lambda s: None), keep_raw=tmp_path / "raw")
    raw = read_png(tmp_path / "raw" / f"{name}_body.png")
    assert (raw[..., 3][(raw[..., 3] > 0) & (raw[..., 3] < 13)]).size > 0  # the raw has noise
    assert verify_export(tmp_path / "out", tmp_path / "raw", config) == []
