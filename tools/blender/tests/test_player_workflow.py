"""The workflow of the player (spec 010b2): read as text, since the job only
runs on GitHub. T1 has the job of the scene; T5 the plan, the export by layer, the
reference, the merge and the review."""
import json
import re
from pathlib import Path

import pytest

REPO = Path(__file__).resolve().parents[3]
WORKFLOWS = REPO / ".github" / "workflows"
TEXT = (WORKFLOWS / "sprites-export-player.yml").read_text(encoding="utf-8")
LAYER = (WORKFLOWS / "sprites-export-player-layer.yml").read_text(encoding="utf-8")
BLENDER_SHA256 = "dacb8264197a3f7fda6001285a5a506fc97ee943881261c2c3bd63c882f22e05"


def trigger(name):
    return TEXT.split(f"  {name}:")[1].split("\n  push:")[0].split("\n  workflow_dispatch:")[0]


def test_blender_is_pinned_by_version_and_checksum():
    assert BLENDER_SHA256 in TEXT and "blender-5.3.0-linux-x64.tar.xz" in TEXT and "sha256sum -c" in TEXT
    assert re.search(r"key:\s*blender-5\.3\.0-linux-x64-\$\{\{\s*env\.BLENDER_SHA256\s*\}\}", TEXT)


def test_every_action_is_pinned_by_commit_and_none_is_new():
    model = (WORKFLOWS / "sprites-export-model.yml").read_text(encoding="utf-8")
    known = set(re.findall(r"uses:\s*(\S+@[0-9a-f]{40})", model))
    timing = (WORKFLOWS / "sprites-export-player-timing.yml").read_text(encoding="utf-8")
    for text in (TEXT, LAYER, timing):
        used = [u for u in re.findall(r"uses:\s*(\S+)", text) if not u.startswith("./")]
        assert used
        for action in used:
            assert re.fullmatch(r".+@[0-9a-f]{40}", action), action
            assert action in known, action


def test_the_scene_job_builds_and_checks_the_player_with_a_timeout():
    assert "--python models/player/build.py" in TEXT
    assert "--python ci/player_checks.py" in TEXT
    assert "--python ci/box_checks.py" in TEXT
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
        assert "sprites-export-player-layer.yml" in block


def test_it_is_not_a_requirement_of_the_protected_branches():
    assert "permissions:\n  contents: read" in TEXT
    assert "pull_request_target" not in TEXT


def test_the_other_workflows_do_not_render_the_player_models():
    text = (WORKFLOWS / "sprites-export.yml").read_text(encoding="utf-8")
    assert text.count("'!tools/blender/models/player/**'") == 2  # pull_request and push
    vertical = (WORKFLOWS / "sprites-export-vertical.yml").read_text(encoding="utf-8")
    assert "models/player/" not in vertical


def job(name, text=TEXT):
    """The text of a job of a workflow."""
    return _jobs(text)[name]


def _jobs(text):
    body = text.split("\njobs:\n", 1)[1]
    parts = re.split(r"(?m)^  ([a-z][a-z-]*):\n", body)
    return {parts[i]: parts[i + 1] for i in range(1, len(parts), 2)}


def test_the_workflow_has_every_job_of_the_plan():
    assert list(_jobs(TEXT)) == [
        "scene", "plan", "export-body", "export-features", "export-outfit", "export-hair", "export-tool",
        "export-reference", "merge", "review",
    ]
    assert list(_jobs(LAYER)) == ["export-layer"]


def test_the_plan_job_builds_the_matrices_and_shows_the_warnings():
    plan = job("plan")
    assert "ci/player_plan.py" in plan and "--changed-files" in plan and "--all" in plan
    assert "fetch-depth: 0" in plan
    for kind in ("body", "features", "outfit", "hair", "tool"):
        assert f"{kind}: ${{{{ steps.plan.outputs.{kind} }}}}" in plan
    assert "plan.log" in plan and "GITHUB_STEP_SUMMARY" in plan  # the warnings of the plan are in the summary
    assert "empty=" in plan
    assert "name: player-plan" in plan


def test_the_pilot_filter_is_the_one_of_the_layers_module():
    import importlib
    import sys

    from conftest import TOOL_DIR

    sys.path.insert(0, str(TOOL_DIR / "models"))
    layers = importlib.import_module("player.layers")
    assert re.search(r"DEFAULT_LAYERS:\s*(\S+)", TEXT).group(1).split(",") == list(layers.DEFAULT_LAYERS)
    animations = re.search(r"DEFAULT_ANIMATIONS:\s*(\S+)", TEXT).group(1)
    assert animations == (",".join(layers.DEFAULT_ANIMATIONS) or "all")
    assert "INPUT_LAYERS:-$DEFAULT_LAYERS" in job("plan") and "INPUT_ANIMATIONS:-$DEFAULT_ANIMATIONS" in job("plan")
    assert 'test "$animations" = all ||' in job("plan")


@pytest.mark.parametrize("kind", ["body", "features", "outfit", "hair", "tool"])
def test_each_kind_exports_its_matrix_with_the_reusable_workflow(kind):
    block = job(f"export-{kind}")
    assert "needs: [scene, plan]" in block
    assert f"if: needs.plan.outputs.{kind} != ''" in block  # a kind without jobs is skipped
    assert f"fromJSON(needs.plan.outputs.{kind})" in block and "fail-fast: false" in block
    assert "uses: ./.github/workflows/sprites-export-player-layer.yml" in block
    assert "timeout: 60" in block
    for field in ("name", "layer", "animations"):
        assert f"{field}: ${{{{ matrix.{field} }}}}" in block


def test_a_chunk_exports_with_the_manifest_of_the_plan_and_keeps_the_renders():
    block = job("export-layer", LAYER)
    assert "ci/player_manifest.py" in block and "--layer" in block and "--animations" in block
    assert "--keep-raw" in block and "export_sprites.py" in block
    assert "ci/vertical_checks.py" in block
    assert "-n player-blend" in block  # the scene of the `scene` job, read without a new action
    assert "chunk' }}-${{ inputs.name }}" in block and "'ref'" in block
    assert re.search(r"timeout-minutes:\s*\${{ inputs.timeout }}", block)
    assert int(re.search(r"default:\s*(\d+)", LAYER.split("timeout:")[1]).group(1)) == 60
    assert block.count("if: always()") >= 3  # logs, output and renders even after a failure


def test_the_scene_job_hands_the_scene_to_the_export_jobs():
    scene = job("scene")
    assert "name: player-blend" in scene and "tools/blender/models/generated/" in scene


def test_the_merge_joins_the_chunks_of_this_run_and_keeps_going_over_skipped_kinds():
    merge = job("merge")
    assert "ci/player_merge.py" in merge and "--plan" in merge and "--chunks" in merge
    assert "needs: [scene, plan, export-body, export-features, export-outfit, export-hair, export-tool, export-reference]" in merge
    assert "!cancelled()" in merge and "!contains(needs.*.result, 'failure')" in merge
    assert "gh run download" in merge and "chunk-*" in merge
    assert "name: player-art" in merge


def test_the_review_checks_the_layers_and_is_uploaded_after_a_failure():
    review = job("review")
    assert "needs: [plan, merge]" in review
    assert "ci/player_review.py" in review and "--changed" in review and "--base" in review
    assert "summary.md" in review and "GITHUB_STEP_SUMMARY" in review
    assert "status=$?" in review and 'exit "$status"' in review
    assert "if: always()" in review and "name: player-review" in review


def test_the_reference_renders_are_planned_exported_merged_and_given_to_the_review():
    plan, export, merge, review = job("plan"), job("export-reference"), job("merge"), job("review")
    assert "ci/player_reference.py plan" in plan and "reference: ${{ steps.plan.outputs.reference }}" in plan
    assert "reference_plan.json" in plan
    assert "needs.plan.outputs.reference != ''" in export and "sample: ${{ matrix.sample }}" in export
    assert "scene_args: ${{ matrix.scene_args }}" in export
    assert "'ref-*'" in merge and "reference_plan.json" in merge and "name: player-reference" in merge
    assert "-n player-reference" in review and "--references" in review
    assert "sample" in LAYER and "ci/player_reference_scene.py" in LAYER
    assert "ci/player_reference.py manifest" in LAYER
    assert "if: inputs.sample == ''" in LAYER  # the quality checks of a layer do not apply to a reference


def test_only_the_jobs_that_read_the_artifacts_of_the_run_may_read_actions():
    assert "permissions:\n  contents: read\n  actions: read" in TEXT
    assert "permissions:\n  contents: read\n  actions: read" in LAYER
    assert "contents: write" not in TEXT + LAYER


def test_the_layer_workflow_is_a_workflow_call_with_the_chunk_as_inputs():
    head = LAYER.split("\njobs:\n")[0]
    assert "workflow_call:" in head and "workflow_dispatch" not in head
    for name in ("name", "layer", "sample", "scene_args", "animations", "timeout"):
        assert f"      {name}:" in head


def test_the_timing_workflow_is_a_measurement_apart_from_the_player_workflow():
    text = (WORKFLOWS / "sprites-export-player-timing.yml").read_text(encoding="utf-8")
    assert "ci/timing_player.py" in text and "workflow_dispatch:" in text
    # Its own files only: a change of the script must not render the whole pilot.
    assert "ci/player_" not in text.split("\njobs:\n")[0]
    assert "tools/blender/ci/timing_player.py" not in TEXT  # not a trigger of the player workflow
    assert "$LOG_DIR/timing-" in text and "GITHUB_STEP_SUMMARY" in text


def test_the_summary_of_the_plan_job_shows_the_plan_with_its_warnings():
    block = TEXT[TEXT.index("python ci/player_plan.py"):]
    block = block[: block.index("echo \"empty=")]
    assert 'tee "$RUNNER_TEMP/plan.log"' in block
    assert 'cat "$RUNNER_TEMP/plan.log"' in block and "GITHUB_STEP_SUMMARY" in block


def test_the_scene_job_checks_every_silhouette_of_the_catalog():
    from conftest import TOOL_DIR
    import importlib, sys

    sys.path.insert(0, str(TOOL_DIR / "models"))
    layout = importlib.import_module("player.layout")
    block = TEXT[TEXT.index("name: Checks of the scene"):]
    block = block[: block.index("name: Box of the frames")]
    for silhouette in layout.SILHOUETTES:
        assert silhouette in block.split("for silhouette in")[1].split(";")[0], silhouette
    assert '--silhouette "$silhouette"' in block


def test_the_build_writes_one_blend_per_silhouette_and_the_checks_take_the_silhouette():
    from conftest import TOOL_DIR

    build = (TOOL_DIR / "models" / "player" / "build.py").read_text(encoding="utf-8")
    assert "for silhouette in layout.SILHOUETTES" in build and "layout.blend_name(silhouette)" in build
    checks = (TOOL_DIR / "ci" / "player_checks.py").read_text(encoding="utf-8")
    assert "--silhouette" in checks and "layout.body_of(SILHOUETTE)" in checks


# ---- what a push exports (reviewer of 010f) -------------------------------------------------


def test_a_pull_request_compares_with_the_last_commit_whose_run_passed():
    block = job("plan")
    assert "gh run list" in block and "--status success" in block and "--workflow sprites-export-player.yml" in block
    assert 'git merge-base --is-ancestor "$last" "$GITHUB_SHA"' in block
    assert 'BASE_SHA="$last"' in block
    assert "GH_TOKEN: ${{ github.token }}" in block and "HEAD_REF: ${{ github.head_ref }}" in block


def test_the_references_follow_the_plan_of_the_layers():
    assert '--layer-plan "$RUNNER_TEMP/plan.json"' in job("plan")


def test_the_cases_of_the_render_box_trigger_the_workflow():
    for name in ("pull_request", "push"):
        assert "'tools/blender/ci/box_*'" in trigger(name)


def test_merge_and_review_have_the_timeouts_of_the_rnf3_exception():
    """The two jobs that do not render may last more than 60 minutes (spec 010, RNF-3, exception
    of 25 dec 2026): their limits are written down, not left to chance."""
    assert int(re.search(r"timeout-minutes:\s*(\d+)", job("merge")).group(1)) == 360
    assert int(re.search(r"timeout-minutes:\s*(\d+)", job("review")).group(1)) == 150


REFERENCE_ONLY = (WORKFLOWS / "sprites-export-player-reference.yml").read_text(encoding="utf-8")


def test_the_reference_workflow_renders_one_reference_in_chunks_without_touching_the_layers():
    """Spec 010g, T7: it repeats a reference that failed, without planning any layer."""
    assert re.search(r"REFERENCE:\s*reference-0", REFERENCE_ONLY)
    assert "uses: ./.github/workflows/sprites-export-player-layer.yml" in REFERENCE_ONLY
    assert "ci/player_reference.py plan" in REFERENCE_ONLY and "player_plan.py" not in REFERENCE_ONLY
    assert "select(.sample == $r)" in REFERENCE_ONLY and "timeout: 60" in REFERENCE_ONLY
    assert "BLENDER_SHA256: " + BLENDER_SHA256 in REFERENCE_ONLY and "sha256sum -c" in REFERENCE_ONLY
    # It only starts by itself when its own file changes.
    push = REFERENCE_ONLY.split("  push:")[1].split("  workflow_dispatch:")[0]
    assert re.findall(r"- '([^']+)'", push) == [".github/workflows/sprites-export-player-reference.yml"]
    known = set(re.findall(r"uses:\s*(\S+@[0-9a-f]{40})", TEXT))
    assert set(re.findall(r"uses:\s*(\S+@[0-9a-f]{40})", REFERENCE_ONLY)) <= known
