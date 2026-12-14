"""The workflow of the player (spec 010b2): read as text, since the job only
runs on GitHub. T1 has the job of the scene; the next tasks add the rest."""
import re
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
WORKFLOWS = REPO / ".github" / "workflows"
TEXT = (WORKFLOWS / "sprites-export-player.yml").read_text(encoding="utf-8")
BLENDER_SHA256 = "dacb8264197a3f7fda6001285a5a506fc97ee943881261c2c3bd63c882f22e05"


def trigger(name):
    return TEXT.split(f"  {name}:")[1].split("\n  push:")[0].split("\n  workflow_dispatch:")[0]


def test_blender_is_pinned_by_version_and_checksum():
    assert BLENDER_SHA256 in TEXT and "blender-5.3.0-linux-x64.tar.xz" in TEXT and "sha256sum -c" in TEXT
    assert re.search(r"key:\s*blender-5\.3\.0-linux-x64-\$\{\{\s*env\.BLENDER_SHA256\s*\}\}", TEXT)


def test_every_action_is_pinned_by_commit_and_none_is_new():
    model = (WORKFLOWS / "sprites-export-model.yml").read_text(encoding="utf-8")
    known = set(re.findall(r"uses:\s*(\S+@[0-9a-f]{40})", model))
    used = re.findall(r"uses:\s*(\S+)", TEXT)
    assert used
    for action in used:
        assert re.fullmatch(r".+@[0-9a-f]{40}", action), action
        assert action in known, action


def test_the_scene_job_builds_and_checks_the_player_with_a_timeout():
    assert "--python models/player/build.py" in TEXT
    assert "--python ci/player_checks.py" in TEXT
    assert "--python-exit-code 1" in TEXT
    assert 5 <= int(re.search(r"timeout-minutes:\s*(\d+)", TEXT).group(1)) <= 60


def test_it_runs_for_what_the_player_depends_on_and_by_hand():
    assert "workflow_dispatch:" in TEXT
    for kind in ("pull_request", "push"):
        block = trigger(kind)
        for path in ("models/player/**", "models/common/**", "sprite_export/**", "export_config.json",
                     "ci/player_*", "assets/data/player_catalog.json", "assets/data/controls_rules.json"):
            assert path in block, (kind, path)
        assert "sprites-export-player.yml" in block


def test_it_is_not_a_requirement_of_the_protected_branches():
    assert "permissions:\n  contents: read" in TEXT
    assert "pull_request_target" not in TEXT


def test_the_other_workflows_do_not_render_the_player_models():
    text = (WORKFLOWS / "sprites-export.yml").read_text(encoding="utf-8")
    assert text.count("'!tools/blender/models/player/**'") == 2  # pull_request and push
    vertical = (WORKFLOWS / "sprites-export-vertical.yml").read_text(encoding="utf-8")
    assert "models/player/" not in vertical
