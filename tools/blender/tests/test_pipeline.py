import json
import os
from pathlib import Path

import pytest

from fake_renderer import FakeRenderer
from sprite_export import naming
from sprite_export.config import parse_config
from sprite_export.errors import ExitCode, ExportError
from sprite_export.output import LOCK_NAME, REGISTRY_NAME, STAGING_NAME
from sprite_export.pipeline import FramePlan, RenderedPaths, ValidationFailed, run
from sprite_export.progress import Progress
from sprite_export.verify import verify_export


@pytest.fixture
def manifest_file(tmp_path, manifest_data):
    """A valid manifest next to a dummy .blend; 6 frames per animation."""
    (tmp_path / "model.blend").write_bytes(b"blend")
    manifest_data["blend"] = "model.blend"
    manifest_data["animations"] = [
        {"name": "idle", "action": "idle", "start": 1, "end": 12},
        {"name": "walk", "action": "walk", "start": 1, "end": 12, "loop": True},
    ]
    return write_manifest(tmp_path, manifest_data)


def write_manifest(tmp_path, data):
    path = tmp_path / "test-quadruped.json"
    path.write_text(json.dumps(data), encoding="utf-8")
    return path


def export(manifest_file, config, tmp_path, renderer=None, **kwargs):
    kwargs.setdefault("progress", Progress(lambda line: None))
    return run(manifest_file, config, renderer or FakeRenderer(), tmp_path / "out", **kwargs)


def snapshot(folder):
    return {
        str(p.relative_to(folder)): p.read_bytes() for p in sorted(folder.rglob("*")) if p.is_file()
    }


def small_config(config_data, canvas, **atlas):
    """A configuration whose atlases are as small as the canvas."""
    config_data["atlas"].update(max_size=canvas, **atlas)
    config_data["canvas"].update(default=canvas, allowed=[canvas])
    return parse_config(config_data)


# ---- the full flow -----------------------------------------------------------------------


def test_the_flow_produces_the_expected_files_for_8_directions(manifest_file, config, tmp_path):
    summary = export(manifest_file, config, tmp_path)
    out = tmp_path / "out"
    files = sorted(snapshot(out))
    assert "test-quadruped.json" in files
    assert REGISTRY_NAME in files
    assert any(f.startswith("test-quadruped_body_") and f.endswith(".png") for f in files)
    assert any(f.startswith("test-quadruped_shadow_") for f in files)
    assert summary.directions == ("s", "sw", "w", "nw", "n", "ne", "e", "se")
    assert summary.animations == 2
    assert summary.frames == 8 * 12
    document = json.loads((out / "test-quadruped.json").read_text())
    assert document["model"] == "test-quadruped"
    assert document["canvas"] == {"width": 512, "height": 512}
    assert [a["name"] for a in document["animations"]] == ["idle", "walk"]
    assert document["animations"][0]["frames"] == 6
    walk_sw = document["animations"][1]["directions"]["sw"]
    assert [f["name"] for f in walk_sw][:2] == ["test-quadruped_walk_sw_000", "test-quadruped_walk_sw_001"]
    first = walk_sw[0]
    assert first["body"]["pivot_canvas"] == {"x": 256, "y": 256}


def test_a_4_direction_model_exports_4_directions(manifest_file, config, tmp_path, manifest_data):
    manifest_data["type"] = "wildlife"
    manifest_data["directions"] = 4
    manifest_data["blend"] = "model.blend"
    manifest_data["animations"] = [{"name": "idle", "action": "idle", "start": 1, "end": 12}]
    path = write_manifest(tmp_path, manifest_data)
    summary = export(path, config, tmp_path)
    assert summary.directions == ("sw", "nw", "ne", "se")
    assert summary.frames == 4 * 6


def test_the_summary_describes_atlases_and_weight(manifest_file, config, tmp_path):
    summary = export(manifest_file, config, tmp_path)
    out = tmp_path / "out"
    assert set(summary.atlases) == {"body", "shadow"}
    for atlas in summary.atlases["body"]:
        assert (out / f"{atlas.name}.png").is_file()
        assert atlas.width <= 2048 and atlas.height <= 2048
    written = [n for n in snapshot(out) if not n.startswith(".")]
    assert sorted(summary.files) == sorted(written)
    assert summary.total_bytes == sum((out / n).stat().st_size for n in written)
    assert summary.out_dir == out


def test_the_export_matches_the_untrimmed_renders_pixel_by_pixel(manifest_file, config, tmp_path):
    raw = tmp_path / "raw"
    export(manifest_file, config, tmp_path, keep_raw=raw)
    assert len(list(raw.glob("*_body.png"))) == 96
    assert len(list(raw.glob("*_shadow.png"))) == 96
    assert verify_export(tmp_path / "out", raw, config) == []


def test_two_runs_give_identical_output(manifest_file, config, tmp_path):
    export(manifest_file, config, tmp_path)
    first = snapshot(tmp_path / "out")
    export(manifest_file, config, tmp_path)
    assert snapshot(tmp_path / "out") == first


def test_a_model_without_shadow_has_no_shadow_pass(manifest_file, config, tmp_path, manifest_data):
    manifest_data["shadow"] = False
    manifest_data["blend"] = "model.blend"
    path = write_manifest(tmp_path, manifest_data)
    export(path, config, tmp_path)
    files = snapshot(tmp_path / "out")
    assert not any("shadow" in name for name in files)
    assert "shadow" not in json.loads(files["test-quadruped.json"])["passes"]


def test_the_work_folder_is_kept_when_the_caller_gives_it(manifest_file, config, tmp_path):
    work = tmp_path / "work"
    export(manifest_file, config, tmp_path, work_dir=work)
    assert work.is_dir()


def test_the_temporary_folder_is_removed_by_default(manifest_file, config, tmp_path, monkeypatch):
    import tempfile

    created = []
    real = tempfile.mkdtemp

    def spy(*args, **kwargs):
        path = real(*args, **kwargs)
        created.append(path)
        return path

    monkeypatch.setattr(tempfile, "mkdtemp", spy)
    export(manifest_file, config, tmp_path)
    assert created and not os.path.exists(created[0])


# ---- shadows ---------------------------------------------------------------------------------


def test_an_empty_shadow_is_allowed_and_marked(manifest_file, config, tmp_path):
    name = "test-quadruped_idle_s_000"
    export(manifest_file, config, tmp_path, FakeRenderer(modes={name: "empty_shadow"}))
    document = json.loads((tmp_path / "out" / "test-quadruped.json").read_text())
    frame = document["animations"][0]["directions"]["s"][0]
    assert frame["shadow"] == {"empty": True}
    assert frame["body"]["atlas"].startswith("test-quadruped_body_")


def test_a_shadow_touching_the_border_is_a_warning(manifest_file, config, tmp_path):
    name = "test-quadruped_idle_s_000"
    lines = []
    summary = export(
        manifest_file, config, tmp_path, FakeRenderer(modes={name: "border_shadow"}),
        progress=Progress(lines.append),
    )
    assert any(name in w for w in summary.warnings)
    assert any(line.startswith("Aviso:") and name in line for line in lines)
    assert (tmp_path / "out" / "test-quadruped.json").exists()


def test_a_renderer_that_forgets_the_shadow_aborts(manifest_file, config, tmp_path):
    class Forgetful(FakeRenderer):
        def render(self, plan, manifest, raw_dir):
            paths = super().render(plan, manifest, raw_dir)
            return RenderedPaths(paths.body, None)

    with pytest.raises(ExportError) as raised:
        export(manifest_file, config, tmp_path, Forgetful())
    assert raised.value.code == "render.missing_shadow"


def test_scene_warnings_reach_the_summary(manifest_file, config, tmp_path):
    summary = export(manifest_file, config, tmp_path, FakeRenderer(warnings=("La luz se ignora.",)))
    assert "La luz se ignora." in summary.warnings


# ---- aborting without touching the previous output ------------------------------------------------


def previous_output(manifest_file, config, tmp_path):
    export(manifest_file, config, tmp_path)
    return snapshot(tmp_path / "out")


def assert_untouched(tmp_path, before):
    out = tmp_path / "out"
    assert snapshot(out) == before
    assert not (out / LOCK_NAME).exists()
    assert not (out / STAGING_NAME).exists()


@pytest.mark.parametrize(
    "mode, code",
    [("empty_body", "trim.empty_body"), ("border_body", "trim.body_touches_border")],
)
def test_a_bad_body_aborts_with_the_frame_name(manifest_file, config, tmp_path, mode, code):
    before = previous_output(manifest_file, config, tmp_path)
    name = "test-quadruped_walk_nw_003"
    with pytest.raises(ExportError) as raised:
        export(manifest_file, config, tmp_path, FakeRenderer(modes={name: mode}))
    assert raised.value.code == code
    assert raised.value.context["frame"] == name
    assert raised.value.exit_code == ExitCode.RENDER
    assert_untouched(tmp_path, before)


def test_faint_alpha_noise_in_the_body_is_cleaned_before_trimming(manifest_file, config, tmp_path):
    name = "test-quadruped_walk_nw_003"
    summary = export(manifest_file, config, tmp_path, FakeRenderer(modes={name: "noisy_body"}))
    assert summary is not None  # the noise reaches the border but the export goes on


def test_the_noise_aborts_the_export_when_the_floor_is_zero(manifest_file, config_data, tmp_path):
    from sprite_export.config import parse_config

    config_data["render"]["body_alpha_floor"] = 0
    name = "test-quadruped_walk_nw_003"
    with pytest.raises(ExportError) as raised:
        export(
            manifest_file, parse_config(config_data), tmp_path,
            FakeRenderer(modes={name: "noisy_body"}),
        )
    assert raised.value.code == "trim.body_touches_border"


def test_a_frame_that_does_not_fit_an_atlas_aborts(manifest_file, config_data, tmp_path):
    config = small_config(config_data, 512)
    name = "test-quadruped_idle_e_002"
    with pytest.raises(ExportError) as raised:
        export(manifest_file, config, tmp_path, FakeRenderer(modes={name: "wide_body"}))
    assert raised.value.code == "packer.frame_too_big"
    assert raised.value.context["frame"] == name
    assert not (tmp_path / "out" / "test-quadruped.json").exists()


def test_more_than_the_allowed_atlases_aborts_before_writing(manifest_file, config_data, tmp_path):
    first = parse_config(config_data)
    before = previous_output(manifest_file, first, tmp_path)
    config = small_config(config_data, 128, max_per_pass=2)
    with pytest.raises(ExportError) as raised:
        export(manifest_file, config, tmp_path)
    assert raised.value.code == "naming.too_many_atlases"
    assert raised.value.exit_code == ExitCode.RENDER
    assert_untouched(tmp_path, before)


def test_an_interruption_in_a_frame_leaves_the_previous_output(manifest_file, config, tmp_path):
    before = previous_output(manifest_file, config, tmp_path)
    with pytest.raises(KeyboardInterrupt):
        export(manifest_file, config, tmp_path, FakeRenderer(interrupt_at=10))
    assert_untouched(tmp_path, before)


def test_the_progress_lines_and_the_estimate(manifest_file, config, tmp_path):
    lines = []
    ticks = iter(range(0, 10_000, 2))
    progress = Progress(lines.append, lambda: next(ticks))
    export(manifest_file, config, tmp_path, progress=progress)
    directions = [line for line in lines if " · " in line and "/" in line]
    assert len(directions) == 2 * 8
    assert directions[0].startswith("idle · s: 6/6")
    assert sum(line.startswith("Tiempo total estimado") for line in lines) == 1
    assert lines.index(next(l for l in lines if l.startswith("Tiempo"))) < lines.index(directions[0])


# ---- validation ---------------------------------------------------------------------------------


def test_invalid_manifests_report_every_error_and_write_nothing(config, tmp_path, manifest_data):
    manifest_data["type"] = "dragon"
    manifest_data["canvas"] = 300
    path = write_manifest(tmp_path, manifest_data)
    renderer = FakeRenderer()
    with pytest.raises(ValidationFailed) as raised:
        export(path, config, tmp_path, renderer)
    codes = {e.code for e in raised.value.report.errors}
    assert {"manifest.unknown_type", "manifest.invalid_field"} <= codes
    assert raised.value.exit_code == ExitCode.VALIDATION
    assert not (tmp_path / "out").exists()
    assert renderer.prepared == 0


def test_an_unreadable_manifest_is_a_validation_error(config, tmp_path):
    with pytest.raises(ValidationFailed) as raised:
        export(tmp_path / "nope.json", config, tmp_path)
    assert raised.value.report.errors[0].code == "manifest.unreadable"


def test_scene_errors_from_the_renderer_are_reported_together(manifest_file, config, tmp_path):
    errors = [ExportError("scene.origin", "El origen no está en la base."),
              ExportError("scene.drift", "La animación se desplaza.")]
    renderer = FakeRenderer(errors=errors)
    with pytest.raises(ValidationFailed) as raised:
        export(manifest_file, config, tmp_path, renderer)
    assert [e.code for e in raised.value.report.errors] == ["scene.origin", "scene.drift"]
    assert renderer.rendered == []
    assert snapshot(tmp_path / "out") == {}


def test_too_many_frames_for_the_source_rate_aborts_before_rendering(
    config, tmp_path, manifest_data
):
    (tmp_path / "model.blend").write_bytes(b"b")
    manifest_data["blend"] = "model.blend"
    manifest_data["animations"] = [{"name": "idle", "action": "idle", "start": 1, "end": 100000}]
    path = write_manifest(tmp_path, manifest_data)
    renderer = FakeRenderer()
    with pytest.raises(ValidationFailed) as raised:
        export(path, config, tmp_path, renderer)
    assert raised.value.report.errors[0].code == "naming.too_many_frames"
    assert renderer.rendered == []


def test_a_locked_output_folder_is_reported(manifest_file, config, tmp_path):
    (tmp_path / "out").mkdir()
    (tmp_path / "out" / LOCK_NAME).write_text("pid=1")
    with pytest.raises(ExportError) as raised:
        export(manifest_file, config, tmp_path)
    assert raised.value.exit_code == ExitCode.LOCKED


def test_default_progress_prints_to_the_console(manifest_file, config, tmp_path, capsys):
    run(manifest_file, config, FakeRenderer(), tmp_path / "out")
    assert "Exportando test-quadruped" in capsys.readouterr().out


def test_a_missing_blend_file_is_reported(config, tmp_path, manifest_data):
    path = write_manifest(tmp_path, manifest_data)  # the .blend was never created
    renderer = FakeRenderer()
    with pytest.raises(ValidationFailed) as raised:
        export(path, config, tmp_path, renderer)
    assert [e.code for e in raised.value.report.errors] == ["manifest.blend_missing"]
    assert renderer.prepared == 0
    assert not (tmp_path / "out").exists()


def test_when_every_shadow_is_empty_there_are_no_shadow_atlases(manifest_file, config, tmp_path):
    class NoShadows(FakeRenderer):
        def render(self, plan, manifest, raw_dir):
            self.modes[plan.name] = "empty_shadow"
            return super().render(plan, manifest, raw_dir)

    summary = export(manifest_file, config, tmp_path, NoShadows())
    assert summary.atlases["shadow"] == ()
    document = json.loads((tmp_path / "out" / "test-quadruped.json").read_text())
    assert document["passes"]["shadow"] == {"atlases": []}
    assert not any("_shadow_" in name for name in snapshot(tmp_path / "out"))


# ---- review fixes ------------------------------------------------------------------------------------


def test_a_render_of_the_wrong_size_aborts_with_the_frame(manifest_file, config, tmp_path):
    import numpy as np
    from sprite_export.png_io import write_png

    class Small(FakeRenderer):
        def render(self, plan, manifest, raw_dir):
            paths = super().render(plan, manifest, raw_dir)
            write_png(paths.body, np.zeros((64, 64, 4), dtype=np.uint8))
            return paths

    with pytest.raises(ExportError) as raised:
        export(manifest_file, config, tmp_path, Small())
    assert raised.value.code == "render.wrong_size"
    assert raised.value.context["frame"] == "test-quadruped_idle_s_000"
    assert raised.value.exit_code == ExitCode.RENDER
    assert not (tmp_path / "out").exists()


def test_a_shadow_of_the_wrong_size_aborts(manifest_file, config, tmp_path):
    import numpy as np
    from sprite_export.png_io import write_png

    class SmallShadow(FakeRenderer):
        def render(self, plan, manifest, raw_dir):
            paths = super().render(plan, manifest, raw_dir)
            write_png(paths.shadow, np.zeros((64, 64, 4), dtype=np.uint8))
            return paths

    with pytest.raises(ExportError) as raised:
        export(manifest_file, config, tmp_path, SmallShadow())
    assert raised.value.code == "render.wrong_size"


def test_the_raw_render_of_the_frame_that_fails_is_kept(manifest_file, config, tmp_path):
    name = "test-quadruped_idle_s_001"
    raw = tmp_path / "raw"
    with pytest.raises(ExportError):
        export(manifest_file, config, tmp_path, FakeRenderer(modes={name: "empty_body"}), keep_raw=raw)
    assert (raw / f"{name}_body.png").is_file()
    assert (raw / f"{name}_shadow.png").is_file()


def test_a_failing_prepare_leaves_no_folder_behind(manifest_file, config, tmp_path):
    renderer = FakeRenderer(errors=[ExportError("scene.origin", "El origen no está en la base.")])
    with pytest.raises(ValidationFailed):
        export(manifest_file, config, tmp_path, renderer)
    assert not (tmp_path / "out").exists()
