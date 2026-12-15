"""The workflow of the vertical slice: both models and the joint review package
(spec 007b, T18; RF-25, RF-26)."""
import re
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
WORKFLOWS = REPO / ".github" / "workflows"
TEXT = (WORKFLOWS / "sprites-export-vertical.yml").read_text(encoding="utf-8")
JOINT = TEXT.split("  joint-review:")[1]


def test_the_old_callers_are_gone_so_that_no_model_renders_twice():
    assert not (WORKFLOWS / "sprites-export-border-collie.yml").exists()
    assert not (WORKFLOWS / "sprites-export-hen.yml").exists()


def test_both_models_use_the_reusable_workflow_with_a_timeout():
    for model in ("border-collie", "hen"):
        block = TEXT.split(f"  {model}:\n")[1].split("\n\n")[0]
        assert "uses: ./.github/workflows/sprites-export-model.yml" in block
        assert f"model: {model}" in block
        assert 15 <= int(re.search(r"timeout:\s*(\d+)", block).group(1)) <= 60


def test_the_test_player_has_its_job_with_the_longest_timeout():
    block = TEXT.split("  test-player:\n")[1].split("\n\n")[0]
    assert "uses: ./.github/workflows/sprites-export-model.yml" in block
    assert "model: test-player" in block
    assert int(re.search(r"timeout:\s*(\d+)", block).group(1)) == 120


def test_the_player_files_trigger_the_vertical_workflow():
    for trigger in ("pull_request", "push"):
        block = TEXT.split(f"  {trigger}:")[1].split("\n  push:")[0].split("\n  workflow_dispatch:")[0]
        for path in ("models/test_player/**", "models/test-player.json"):
            assert f"'tools/blender/{path}'" in block, (trigger, path)


def test_the_joint_review_waits_for_the_three_models():
    assert re.search(r"needs:\s*\[border-collie, hen, test-player\]", JOINT)
    assert "if:" not in JOINT.split("steps:")[0]  # no condition: it runs only if both succeed


def test_the_joint_job_may_read_the_actions_of_its_run_and_nothing_else():
    assert re.search(r"permissions:\s*\n\s+contents:\s*read\s*\n\s+actions:\s*read", JOINT)
    assert "write" not in JOINT


def test_the_joint_job_downloads_the_outputs_of_this_run_without_a_new_action():
    for artifact in ("border-collie-output", "hen-output", "test-player-output"):
        assert f"-n {artifact}" in JOINT
    assert "gh run download \"$GITHUB_RUN_ID\"" in JOINT and "--json jobs" in JOINT
    assert "download-artifact" not in TEXT


def test_every_action_is_pinned_by_commit_and_none_is_new():
    model = (WORKFLOWS / "sprites-export-model.yml").read_text(encoding="utf-8")
    known = set(re.findall(r"uses:\s*(\S+@[0-9a-f]{40})", model))
    used = re.findall(r"uses:\s*(\S+)", TEXT)
    for action in used:
        if action.startswith("./"):
            continue
        assert re.fullmatch(r"\S+@[0-9a-f]{40}", action), action
        assert action in known, action


def test_the_joint_command_gets_the_expected_sizes_and_the_run_link():
    assert "--expect border-collie=0.30" in JOINT and "--expect hen=0.25" in JOINT
    assert "--expect test-player=1.00" in JOINT and '--out "$JOINT_DIR/test-player"' in JOINT
    assert "--tolerance 0.05" in JOINT and "--run-url" in JOINT and "--jobs" in JOINT
    assert 'cat "$JOINT_DIR/review/summary.md" >> "$GITHUB_STEP_SUMMARY"' in JOINT


def test_the_joint_package_is_uploaded_even_after_a_failure():
    after = JOINT.split("Upload the joint review package")[1]
    assert "if: always()" in after.split("uses:")[0]
    assert "name: vertical-joint-review" in after


def test_it_runs_only_for_what_the_models_depend_on_and_by_hand():
    for trigger in ("pull_request", "push"):
        block = TEXT.split(f"  {trigger}:")[1].split("\n  push:")[0].split("\n  workflow_dispatch:")[0]
        for path in ("models/border_collie/**", "models/hen/**", "models/common/**", "ci/**", "sprite_export/**", "escena_plantilla.blend", "requirements-ci.txt"):
            assert f"'tools/blender/{path}'" in block, (trigger, path)
    assert "workflow_dispatch:" in TEXT


def test_the_output_artifact_keeps_the_hidden_registry_the_joint_review_reads():
    model = (WORKFLOWS / "sprites-export-model.yml").read_text(encoding="utf-8")
    block = model.split("name: ${{ inputs.model }}-output")[1].split("retention-days")[0]
    assert "include-hidden-files: true" in block


def test_a_change_of_the_game_speeds_relaunches_the_models_exports():
    # The stride of the animations is checked against the speeds of the game
    # (spec 008, RF-13): a change in the rules must run the check again.
    for trigger in ("pull_request", "push"):
        block = TEXT.split(f"  {trigger}:")[1].split("\n  push:")[0].split("\n  workflow_dispatch:")[0]
        assert "'assets/data/controls_rules.json'" in block, trigger


def test_the_prod_build_fails_if_the_package_carries_the_test_art():
    # Spec 008, RF-21: the art of the vertical slice is only for the dev flavor.
    ci = (WORKFLOWS / "ci.yml").read_text(encoding="utf-8")
    android = ci.split("  build-android:")[1].split("\n  build-ios:")[0]
    step = android.split("Check that the prod app has the player art and no test art")[1]
    assert "if: matrix.flavor == 'prod'" in step.split("run:")[0]
    assert "flutter_assets/assets/sprites/" in step
    assert "flutter_assets/assets/data/" in step  # the list is not empty by mistake
    assert step.index("flutter_assets/assets/data/") < step.index("flutter_assets/assets/sprites/")
    # The layered art of the player (spec 010d) must be in the prod app.
    assert "flutter_assets/assets/player/player_art_index.json" in step
