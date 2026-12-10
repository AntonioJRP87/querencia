"""The CI workflow that runs Blender (the job itself only runs on GitHub).
These checks read the file as text: they guard the promises of the plan (a
pinned checksum, pinned actions, a timeout, limited triggers)."""
import re
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
WORKFLOW = REPO / ".github" / "workflows" / "sprites-export.yml"
BLENDER_SHA256 = "dacb8264197a3f7fda6001285a5a506fc97ee943881261c2c3bd63c882f22e05"


def text():
    return WORKFLOW.read_text(encoding="utf-8")


def test_blender_is_pinned_by_version_and_checksum():
    content = text()
    assert BLENDER_SHA256 in content
    assert "blender-5.3.0-linux-x64.tar.xz" in content
    assert "sha256sum -c" in content


def test_the_cache_key_carries_the_checksum():
    assert re.search(r"key:\s*blender-5\.3\.0-linux-x64-\$\{\{\s*env\.BLENDER_SHA256\s*\}\}", text())


def test_every_action_is_pinned_by_commit():
    uses = re.findall(r"uses:\s*(\S+)", text())
    assert uses
    for reference in uses:
        assert re.fullmatch(r"[\w./-]+@[0-9a-f]{40}", reference), reference


def test_the_job_has_a_timeout_of_30_minutes_and_read_only_permissions():
    content = text()
    assert re.search(r"timeout-minutes:\s*30\b", content)
    assert re.search(r"permissions:\s*\n\s+contents:\s*read", content)


def test_it_runs_only_for_the_tool_and_by_hand():
    content = text()
    assert "workflow_dispatch" in content
    assert content.count("tools/blender/**") >= 2  # pull_request and push
    assert "paths:" in content


def test_python_errors_in_blender_scripts_fail_the_job():
    assert "--python-exit-code 1" in text()


def test_the_log_and_the_model_are_uploaded_even_when_the_job_fails():
    content = text()
    assert re.search(r"if:\s*always\(\)", content)
    assert "upload-artifact" in content


def test_the_versions_of_blender_python_and_numpy_are_checked():
    content = text()
    for expected in ("Blender 5.3.0", "Python 3.13", "numpy 2.3.4"):
        assert expected in content


# ---- reusable workflow of the vertical slice models (spec 007a, T9) ----------------------

MODEL_WORKFLOW = REPO / ".github" / "workflows" / "sprites-export-model.yml"


def model_text():
    return MODEL_WORKFLOW.read_text(encoding="utf-8")


def test_the_model_workflow_is_reusable_with_a_model_and_a_timeout():
    content = model_text()
    assert "workflow_call:" in content
    assert re.search(r"model:\s*\n(\s+.*\n)*?\s+type:\s*string", content)
    assert re.search(r"timeout:\s*\n(\s+.*\n)*?\s+type:\s*number", content)
    assert "timeout-minutes: ${{ inputs.timeout }}" in content


def test_the_model_workflow_pins_every_action_by_commit_and_adds_none():
    references = re.findall(r"uses:\s*(\S+)", model_text())
    assert references
    for reference in references:
        assert re.fullmatch(r"[\w./-]+@[0-9a-f]{40}", reference), reference
    known = {r.split("@")[0] for r in re.findall(r"uses:\s*(\S+)", text())}
    assert {r.split("@")[0] for r in references} <= known


def test_the_model_workflow_has_read_only_permissions_and_the_same_blender():
    content = model_text()
    assert re.search(r"permissions:\s*\n\s+contents:\s*read", content)
    assert BLENDER_SHA256 in content
    assert "sha256sum -c" in content
    assert "--python-exit-code 1" in content


def test_the_model_workflow_runs_every_stage_in_order():
    content = model_text()
    order = ["build.py", "model_checks.py", "export_sprites.py", "--keep-raw", "vertical_checks.py"]
    positions = [content.index(name) for name in order]
    assert positions == sorted(positions)


def test_every_upload_of_the_model_workflow_runs_even_after_a_failure():
    steps = [s for s in model_text().split("\n      - ") if "uses: actions/upload-artifact" in s]
    assert len(steps) == 4
    for step in steps:
        assert "if: always()" in step, step.splitlines()[0]


def test_a_failed_quality_check_fails_the_job():
    content = model_text()
    assert "exit \"$status\"" in content
    assert "status=${PIPESTATUS" not in content


def test_the_generic_workflow_ignores_the_folders_of_the_new_models():
    content = text()
    blocks = [
        content.split("  pull_request:")[1].split("  push:")[0],
        content.split("  push:")[1].split("  workflow_dispatch:")[0],
    ]
    for trigger, block in zip(("pull_request", "push"), blocks):
        for path in (
            "border_collie/**", "border-collie.json", "hen/**", "hen.json",
            "test_player/**", "test-player.json",
        ):
            assert f"'!tools/blender/models/{path}'" in block, (trigger, path)
