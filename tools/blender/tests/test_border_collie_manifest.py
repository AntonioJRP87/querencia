"""Manifest and workflow caller of the border collie (spec 007b, T10; RF-15 to RF-17)."""
import re
from pathlib import Path

import pytest

from conftest import CONFIG_PATH
from sprite_export import timing
from sprite_export.config import load_config
from sprite_export.validation import load_and_validate

TOOL = Path(__file__).resolve().parents[1]
REPO = TOOL.parents[1]
MANIFEST = TOOL / "models" / "border-collie.json"
CALLER = REPO / ".github" / "workflows" / "sprites-export-border-collie.yml"
GITIGNORE = (REPO / ".gitignore").read_text(encoding="utf-8")


@pytest.fixture(scope="module")
def config():
    return load_config(CONFIG_PATH)


@pytest.fixture(scope="module")
def manifest(config):
    loaded, report = load_and_validate(MANIFEST, config)
    assert loaded is not None, [e.message for e in report.errors]
    return loaded


def test_the_manifest_is_valid_for_a_dog_in_8_directions(manifest, config):
    assert manifest.model == "border-collie"
    assert manifest.model_type == "dog"
    assert config.directions_for_type("dog") and len(config.directions_for_type("dog")) == 8
    assert manifest.canvas == 512
    assert manifest.shadow is False
    assert manifest.front == "-Y"


def test_the_animations_and_their_source_ranges(manifest):
    ranges = {a.name: (a.action, a.start, a.end, a.loop) for a in manifest.animations}
    assert ranges == {
        "idle": ("idle", 1, 48, True),
        "walk": ("walk", 1, 19, True),
        "run": ("run", 1, 16, True),
    }


def test_the_durations_at_12_fps_match_the_spec(manifest, config):
    counts = {
        a.name: timing.frame_count(a.start, a.end, 24.0, config.fps) for a in manifest.animations
    }
    assert counts == {"idle": 24, "walk": 10, "run": 8}


def test_the_blend_is_generated_outside_the_versioned_files(manifest):
    assert "generated" in Path(manifest.blend).parts
    assert "models/generated/" in GITIGNORE


def caller():
    return CALLER.read_text(encoding="utf-8")


def test_the_caller_uses_the_reusable_workflow_with_the_model_and_a_timeout():
    content = caller()
    assert "uses: ./.github/workflows/sprites-export-model.yml" in content
    assert re.search(r"model:\s*border-collie\b", content)
    timeout = int(re.search(r"timeout:\s*(\d+)", content).group(1))
    assert 15 <= timeout <= 60  # 1.5 times the measure of 007b T13 (13 min 13 s)


@pytest.mark.parametrize("trigger", ["pull_request", "push"])
def test_the_caller_runs_only_for_what_the_dog_depends_on(trigger):
    content = caller()
    after = content.split(f"  {trigger}:")[1]
    block = after.split("\n  push:")[0].split("\n  workflow_dispatch:")[0].split("\npermissions:")[0]
    for path in (
        "tools/blender/models/border_collie/**",
        "tools/blender/models/border-collie.json",
        "tools/blender/models/common/**",
        "tools/blender/sprite_export/**",
        "tools/blender/export_config.json",
        "tools/blender/export_sprites.py",
        "tools/blender/ci/**",
        ".github/workflows/sprites-export-border-collie.yml",
        ".github/workflows/sprites-export-model.yml",
    ):
        assert f"'{path}'" in block, (trigger, path)


def test_the_caller_has_read_only_permissions():
    assert re.search(r"permissions:\s*\n\s+contents:\s*read", caller())
