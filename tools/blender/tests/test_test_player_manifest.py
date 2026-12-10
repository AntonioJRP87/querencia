"""Manifest of the test player (spec 008b, T7; RF-30, RF-32)."""
from pathlib import Path

import pytest

from conftest import CONFIG_PATH
from sprite_export import timing
from sprite_export.config import load_config
from sprite_export.validation import load_and_validate

TOOL = Path(__file__).resolve().parents[1]
MANIFEST = TOOL / "models" / "test-player.json"
GITIGNORE = (TOOL.parents[1] / ".gitignore").read_text(encoding="utf-8")


@pytest.fixture(scope="module")
def config():
    return load_config(CONFIG_PATH)


@pytest.fixture(scope="module")
def manifest(config):
    loaded, report = load_and_validate(MANIFEST, config)
    assert loaded is not None, [e.message for e in report.errors]
    return loaded


def test_the_manifest_is_valid_for_a_player_in_8_directions_on_a_1024_canvas(manifest, config):
    assert manifest.model == "test-player" and manifest.model_type == "player"
    assert len(config.directions_for_type("player")) == 8
    assert manifest.canvas == 1024 and manifest.shadow is False and manifest.front == "-Y"
    assert "generated" in Path(manifest.blend).parts
    assert manifest.source_name == "TestPlayer" and manifest.armature == "TestPlayerRig"


def test_idle_walk_and_run_are_loops(manifest, config):
    ranges = {a.name: (a.action, a.start, a.end, a.loop) for a in manifest.animations}
    assert set(ranges) == {"idle", "walk", "run"}
    assert all(loop for *_, loop in ranges.values())
    assert ranges["idle"][1:3] == (1, 24)
    assert ranges["walk"][1:3] == (1, 24) and ranges["run"][1:3] == (1, 16)
    for animation in manifest.animations:
        assert timing.frame_count(animation.start, animation.end, 24.0, config.fps) >= 6


def test_a_frame_of_the_player_fits_the_atlas_limit(manifest, config):
    """A 1024 px frame is 1 MiB of alpha: the three animations in 8 directions must
    pack into a few atlases of 2048 x 2048 (the limit is 99)."""
    frames = sum(
        timing.frame_count(a.start, a.end, 24.0, config.fps) for a in manifest.animations
    ) * 8
    assert frames * 1024 * 1024 / (2048 * 2048) < 99 * 1.0


def test_the_generated_blend_is_not_versioned():
    assert "models/generated/" in GITIGNORE
