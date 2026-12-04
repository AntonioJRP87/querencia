import json
from dataclasses import FrozenInstanceError
from pathlib import Path

import pytest

from sprite_export import manifest as manifest_module
from sprite_export.errors import ExitCode, ExportError
from sprite_export.manifest import AnimationSpec, Manifest, build_manifest, read_manifest_data


def write(tmp_path, data, name="cow.json"):
    path = tmp_path / name
    path.write_text(json.dumps(data), encoding="utf-8")
    return path


# ---- reading the file ---------------------------------------------------------------


def test_reading_a_manifest_file_gives_its_dict(tmp_path, manifest_data):
    assert read_manifest_data(write(tmp_path, manifest_data)) == manifest_data


def test_a_missing_file_is_an_error(tmp_path):
    with pytest.raises(ExportError) as raised:
        read_manifest_data(tmp_path / "nope.json")
    assert raised.value.code == "manifest.unreadable"
    assert raised.value.exit_code == ExitCode.VALIDATION


def test_malformed_json_is_an_error(tmp_path):
    path = tmp_path / "cow.json"
    path.write_text("{ not json", encoding="utf-8")
    with pytest.raises(ExportError) as raised:
        read_manifest_data(path)
    assert raised.value.code == "manifest.malformed"


def test_a_manifest_that_is_not_an_object_is_an_error(tmp_path):
    path = tmp_path / "cow.json"
    path.write_text("[1, 2, 3]", encoding="utf-8")
    with pytest.raises(ExportError) as raised:
        read_manifest_data(path)
    assert raised.value.code == "manifest.malformed"


def test_a_manifest_in_a_directory_is_unreadable(tmp_path):
    with pytest.raises(ExportError) as raised:
        read_manifest_data(tmp_path)
    assert raised.value.code == "manifest.unreadable"


# ---- building the manifest --------------------------------------------------------------


def test_defaults_for_every_optional_field(config, manifest_data, tmp_path):
    manifest = build_manifest(manifest_data, tmp_path / "models", config)
    assert isinstance(manifest, Manifest)
    assert manifest.model == "test-quadruped"
    assert manifest.model_type == "farm_animal"
    assert manifest.directions == 8
    assert manifest.front == "-Y"
    assert manifest.canvas == config.canvas_default == 512
    assert manifest.shadow is True
    assert manifest.armature is None
    assert manifest.source_kind == "collection"
    assert manifest.source_name == "Quadruped"
    assert manifest.path is None


def test_animations_keep_their_order_and_loop_defaults_to_false(config, manifest_data, tmp_path):
    del manifest_data["animations"][0]["loop"]
    manifest = build_manifest(manifest_data, tmp_path, config)
    assert manifest.animations == (
        AnimationSpec(name="idle", action="idle", start=1, end=48, loop=False),
        AnimationSpec(name="walk", action="walk", start=1, end=24, loop=True),
    )


def test_every_optional_field_is_honoured(config, manifest_data, tmp_path):
    manifest_data.update(
        {
            "front": "+X",
            "canvas": 1024,
            "shadow": False,
            "armature": "Rig",
            "source": {"object": "Cow"},
        }
    )
    manifest = build_manifest(manifest_data, tmp_path, config)
    assert manifest.front == "+X"
    assert manifest.canvas == 1024
    assert manifest.shadow is False
    assert manifest.armature == "Rig"
    assert (manifest.source_kind, manifest.source_name) == ("object", "Cow")


def test_the_blend_path_is_relative_to_the_manifest_folder(config, manifest_data, tmp_path):
    manifest = build_manifest(manifest_data, tmp_path / "models", config)
    assert manifest.blend == tmp_path / "test_assets" / "quadruped.blend"
    assert ".." not in manifest.blend.parts


def test_an_absolute_blend_path_is_kept(config, manifest_data, tmp_path):
    manifest_data["blend"] = str(tmp_path / "elsewhere" / "cow.blend")
    manifest = build_manifest(manifest_data, tmp_path / "models", config)
    assert manifest.blend == tmp_path / "elsewhere" / "cow.blend"


def test_the_manifest_remembers_its_own_path(config, manifest_data, tmp_path):
    path = tmp_path / "cow.json"
    manifest = build_manifest(manifest_data, tmp_path, config, path=path)
    assert manifest.path == path


def test_the_manifest_is_immutable(config, manifest_data, tmp_path):
    manifest = build_manifest(manifest_data, tmp_path, config)
    with pytest.raises(FrozenInstanceError):
        manifest.model = "other"  # type: ignore[misc]
    assert isinstance(manifest.animations, tuple)


def test_the_module_exposes_the_default_front():
    assert manifest_module.DEFAULT_FRONT == "-Y"
    assert isinstance(Path("x"), Path)
