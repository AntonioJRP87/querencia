"""The Blender scene adapter and its CI checks only run inside Blender. These
tests guard what can be checked without it: that the files parse, expose the
agreed names and are wired into the job."""
import ast
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
TOOL = REPO / "tools" / "blender"
SCENE = TOOL / "sprite_export" / "blender_scene.py"
CHECKS = TOOL / "ci" / "scene_checks.py"
WORKFLOW = REPO / ".github" / "workflows" / "sprites-export.yml"
QUADRUPED = TOOL / "test_assets" / "make_test_quadruped.py"


def tree(path):
    return ast.parse(path.read_text(encoding="utf-8"))


def names(path, kind):
    return {n.name for n in ast.walk(tree(path)) if isinstance(n, kind)}


def test_the_scene_adapter_exposes_the_agreed_api():
    assert "ModelScene" in names(SCENE, ast.ClassDef)
    methods = names(SCENE, ast.FunctionDef)
    assert {"prepare", "set_direction", "apply_frame", "close", "projected_pivot", "depth"} <= methods


def test_the_scene_adapter_keeps_the_pure_logic_in_the_pure_modules():
    text = SCENE.read_text(encoding="utf-8")
    assert "from . import" in text or "from .directions import" in text
    assert "yaw_degrees" in text  # the table of turns lives in directions.py
    assert "source_frames" in text  # so does the sampling of frames


def test_the_scene_adapter_never_saves_the_artists_file():
    text = SCENE.read_text(encoding="utf-8")
    assert "save_as_mainfile" not in text
    assert "wm.save" not in text


def test_the_scene_checks_script_covers_every_check_of_the_plan():
    text = CHECKS.read_text(encoding="utf-8")
    for expected in (
        "prepare-test-model",
        "pivot",
        "directions-table",
        "faces-the-camera",
        "own-camera-and-light",
        "origin-moved",
        "missing-action",
        "action-moves",
        "file-unchanged",
        "holdout-flags",
        "holdout-hides-the-layer",
        "layer-origin-is-the-body-base",
        "depth-along-the-camera",
        "holdout-missing",
    ):
        assert expected in text, expected


def test_the_scene_checks_script_fails_the_job_on_any_failure():
    text = CHECKS.read_text(encoding="utf-8")
    assert "raise" in text and "failures" in text


def test_the_job_runs_the_scene_checks_with_the_template_scene():
    text = WORKFLOW.read_text(encoding="utf-8")
    assert "ci/scene_checks.py" in text
    assert "escena_plantilla.blend" in text


def test_the_test_model_script_can_build_the_model_in_a_given_scene():
    assert "build_model" in names(QUADRUPED, ast.FunctionDef)


RENDER = TOOL / "sprite_export" / "blender_render.py"
ENTRY = TOOL / "export_sprites.py"


def test_the_renderer_implements_the_renderer_interface():
    assert "BlenderRenderer" in names(RENDER, ast.ClassDef)
    assert {"prepare", "render"} <= names(RENDER, ast.FunctionDef)


def test_the_renderer_takes_its_fixed_figures_from_the_configuration():
    text = RENDER.read_text(encoding="utf-8")
    for field in (
        "render_samples_body",
        "render_samples_shadow",
        "render_seed",
        "render_denoise",
        "render_sample_clamp",
    ):
        assert field in text
    assert "OPENIMAGEDENOISE" in text
    assert "sample_clamp_indirect" in text
    assert "visible_camera" in text and "hide_render" in text


def test_the_entry_point_hands_the_arguments_after_the_separator_to_the_cli():
    text = ENTRY.read_text(encoding="utf-8")
    assert "arguments_after_separator" in text
    assert "cli.main" in text
    assert "BlenderRenderer" in text
    assert "sys.exit" in text


def test_the_job_exports_the_test_model_and_uploads_the_result():
    text = WORKFLOW.read_text(encoding="utf-8")
    assert "export_sprites.py" in text
    assert "--keep-raw" in text
    assert "sprites-export-output" in text


def test_the_denoiser_is_not_hardcoded_off():
    text = RENDER.read_text(encoding="utf-8")
    assert "use_denoising = False" not in text


def test_the_scene_adapter_marks_the_holdout_in_the_view_layer_and_measures_the_depth():
    text = SCENE.read_text(encoding="utf-8")
    assert ".holdout = True" in text
    assert "scene.holdout_missing" in text and "scene.holdout_needs_collection" in text
    assert "_source_names" in text  # the depth is measured on the layer alone, not on its holdout


def test_the_renderer_hands_the_depth_to_the_pipeline_only_when_the_manifest_asks_for_it():
    text = (TOOL / "sprite_export" / "blender_render.py").read_text(encoding="utf-8")
    assert "self.model.depth() if manifest.depth else None" in text
    assert "RenderedPaths(body, shadow, depth)" in text
