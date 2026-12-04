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
