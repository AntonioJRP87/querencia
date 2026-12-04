import json

import pytest

from fake_renderer import FakeRenderer
from sprite_export import cli
from sprite_export.errors import ExitCode, ExportError
from sprite_export.output import LOCK_NAME


@pytest.fixture
def manifest_file(tmp_path, manifest_data):
    (tmp_path / "model.blend").write_bytes(b"blend")
    manifest_data.update(type="wildlife", directions=4, blend="model.blend")
    manifest_data["animations"] = [
        {"name": "idle", "action": "idle", "start": 1, "end": 12},
        {"name": "walk", "action": "walk", "start": 1, "end": 12, "loop": True},
    ]
    return write(tmp_path, manifest_data)


def write(tmp_path, data):
    path = tmp_path / "wolf.json"
    path.write_text(json.dumps(data), encoding="utf-8")
    return path


def call(args, renderer=None, **kwargs):
    lines = []
    factory_calls = []

    def factory():
        factory_calls.append(1)
        return renderer or FakeRenderer()

    code = cli.main([str(a) for a in args], factory, emit=lines.append, **kwargs)
    return code, "\n".join(lines), factory_calls


# ---- arguments -----------------------------------------------------------------------------


def test_the_manifest_is_required(tmp_path):
    code, text, factory_calls = call([])
    assert code == ExitCode.USAGE
    assert "--manifest" in text
    assert factory_calls == []


def test_an_unknown_argument_is_a_usage_error(manifest_file):
    code, text, factory_calls = call(["--manifest", manifest_file, "--rapido"])
    assert code == ExitCode.USAGE
    assert "--rapido" in text
    assert factory_calls == []


def test_a_missing_value_is_a_usage_error(manifest_file):
    code, text, _ = call(["--manifest"])
    assert code == ExitCode.USAGE
    assert "Uso incorrecto" in text


def test_help_prints_the_usage_and_succeeds():
    code, text, factory_calls = call(["--help"])
    assert code == ExitCode.OK
    assert "--manifest" in text and "--out" in text and "--keep-raw" in text
    assert factory_calls == []


# ---- output folder ----------------------------------------------------------------------------


def test_the_default_output_is_the_models_own_folder(manifest_file, tmp_path, monkeypatch):
    monkeypatch.chdir(tmp_path)
    code, _, _ = call(["--manifest", manifest_file])
    assert code == ExitCode.OK
    assert (tmp_path / "build" / "sprites" / "test-quadruped" / "test-quadruped.json").is_file()


def test_the_default_root_can_be_changed(manifest_file, tmp_path):
    code, _, _ = call(["--manifest", manifest_file], default_root=tmp_path / "root")
    assert code == ExitCode.OK
    assert (tmp_path / "root" / "test-quadruped" / "test-quadruped.json").is_file()


def test_an_explicit_out_is_used_as_is(manifest_file, tmp_path):
    out = tmp_path / "mine"
    code, _, _ = call(["--manifest", manifest_file, "--out", out])
    assert code == ExitCode.OK
    assert (out / "test-quadruped.json").is_file()


def test_keep_raw_saves_the_untrimmed_renders(manifest_file, tmp_path):
    raw = tmp_path / "raw"
    code, _, _ = call(["--manifest", manifest_file, "--out", tmp_path / "o", "--keep-raw", raw])
    assert code == ExitCode.OK
    assert len(list(raw.glob("*_body.png"))) == 4 * 12


# ---- summary -------------------------------------------------------------------------------------


def test_the_summary_has_the_counts_the_atlases_and_the_weight(manifest_file, tmp_path):
    out = tmp_path / "o"
    code, text, _ = call(["--manifest", manifest_file, "--out", out])
    assert code == ExitCode.OK
    assert "Animaciones: 2" in text
    assert "Direcciones: 4 (sw, nw, ne, se)" in text
    assert "Fotogramas: 48" in text
    assert "body: " in text and "shadow: " in text
    atlas = next(out.glob("*_body_00.png"))
    assert atlas.stem in text
    size = atlas.stat().st_size
    assert "MB" in text
    pngs = sum(p.stat().st_size for p in out.glob("*.png"))
    assert f"{pngs / 1_048_576:.2f} MB" in text
    assert size > 0


def test_progress_lines_come_through_the_same_output(manifest_file, tmp_path):
    _, text, _ = call(["--manifest", manifest_file, "--out", tmp_path / "o"])
    assert "idle · sw: 6/6" in text
    assert "Tiempo total estimado" in text


def test_warnings_are_counted_in_the_summary(manifest_file, tmp_path):
    _, text, _ = call(
        ["--manifest", manifest_file, "--out", tmp_path / "o"],
        FakeRenderer(warnings=("Se ignora la luz Sun.",)),
    )
    assert "Avisos: 1" in text
    assert "Se ignora la luz Sun." in text


# ---- exit codes -------------------------------------------------------------------------------------


def test_validation_errors_exit_1_and_name_model_and_field(tmp_path, manifest_data):
    manifest_data["type"] = "dragon"
    manifest_data["canvas"] = 300
    path = write(tmp_path, manifest_data)
    code, text, factory_calls = call(["--manifest", path, "--out", tmp_path / "o"])
    assert code == ExitCode.VALIDATION
    assert "model=test-quadruped" in text and "field=type" in text and "field=canvas" in text
    assert "no se ha escrito nada" in text
    assert not (tmp_path / "o").exists()


def test_an_unreadable_manifest_exits_1(tmp_path):
    code, text, _ = call(["--manifest", tmp_path / "nope.json", "--out", tmp_path / "o"])
    assert code == ExitCode.VALIDATION
    assert "nope.json" in text


def test_a_manifest_without_a_usable_model_still_uses_a_default_folder(tmp_path, monkeypatch):
    monkeypatch.chdir(tmp_path)
    path = tmp_path / "x.json"
    path.write_text(json.dumps({"model": 3}))
    code, _, _ = call(["--manifest", path])
    assert code == ExitCode.VALIDATION
    assert not (tmp_path / "build").exists()


def test_a_render_error_exits_2_with_the_frame_and_the_reassurance(manifest_file, tmp_path):
    name = "test-quadruped_idle_nw_002"
    code, text, _ = call(
        ["--manifest", manifest_file, "--out", tmp_path / "o"],
        FakeRenderer(modes={name: "empty_body"}),
    )
    assert code == ExitCode.RENDER
    assert f"frame={name}" in text
    assert "La salida anterior no se ha tocado" in text


def test_a_locked_folder_exits_3_with_instructions(manifest_file, tmp_path):
    out = tmp_path / "o"
    out.mkdir()
    (out / LOCK_NAME).write_text("pid=7")
    code, text, _ = call(["--manifest", manifest_file, "--out", out])
    assert code == ExitCode.LOCKED
    assert LOCK_NAME in text and "pid=7" in text
    assert "La salida anterior" not in text


def test_an_interruption_exits_2_and_says_the_output_is_intact(manifest_file, tmp_path):
    code, text, _ = call(
        ["--manifest", manifest_file, "--out", tmp_path / "o"], FakeRenderer(interrupt_at=3)
    )
    assert code == ExitCode.RENDER
    assert "Interrumpido" in text and "La salida anterior no se ha tocado" in text


def test_a_broken_configuration_exits_1(manifest_file, tmp_path):
    bad = tmp_path / "bad.json"
    bad.write_text("{}")
    code, text, factory_calls = call(
        ["--manifest", manifest_file, "--out", tmp_path / "o"], config_path=bad
    )
    assert code == ExitCode.USAGE  # a configuration error is the tool's, not the manifest's
    assert factory_calls == []


def test_the_defaults_print_to_the_console(manifest_file, tmp_path, capsys):
    code = cli.main(["--manifest", str(manifest_file), "--out", str(tmp_path / "o")],
                    lambda: FakeRenderer())
    assert code == ExitCode.OK
    assert "Animaciones: 2" in capsys.readouterr().out


def test_an_unreadable_manifest_without_out_uses_a_neutral_folder(tmp_path, monkeypatch):
    monkeypatch.chdir(tmp_path)
    code, _, _ = call(["--manifest", tmp_path / "nope.json"])
    assert code == ExitCode.VALIDATION
    assert not (tmp_path / "build").exists()


def test_scene_errors_and_warnings_are_both_shown(manifest_file, tmp_path):
    renderer = FakeRenderer(
        errors=[ExportError("scene.origin", "El origen no está en la base.", model="wolf")],
        warnings=("Se ignora la luz Sun.",),
    )
    code, text, _ = call(["--manifest", manifest_file, "--out", tmp_path / "o"], renderer)
    assert code == ExitCode.VALIDATION
    assert "Error: El origen no está en la base." in text
    assert "Aviso: Se ignora la luz Sun." in text


# ---- arguments after the Blender separator ---------------------------------------------------------


def test_only_the_arguments_after_the_separator_are_ours():
    argv = ["blender", "-b", "escena.blend", "--python", "export_sprites.py", "--", "--manifest", "m.json"]
    assert cli.arguments_after_separator(argv) == ["--manifest", "m.json"]


def test_without_a_separator_there_are_no_arguments():
    assert cli.arguments_after_separator(["blender", "-b"]) == []


def test_only_the_first_separator_counts():
    assert cli.arguments_after_separator(["b", "--", "--out", "--", "x"]) == ["--out", "--", "x"]
