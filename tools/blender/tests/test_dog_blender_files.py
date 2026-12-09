"""The Blender scripts of the dog only run inside Blender (spec 007b, T11).
These tests guard what can be checked without it: that the files parse, use the
agreed names and the numbers of layout.py, and are wired into the workflow."""
import ast
import re
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
TOOL = REPO / "tools" / "blender"
MODELS = TOOL / "models"
BUILD = MODELS / "border_collie" / "build.py"
ANATOMY = MODELS / "border_collie" / "anatomy.py"
MARKERS = MODELS / "common" / "markers.py"
CHECKS = TOOL / "ci" / "model_checks.py"
MODEL_WORKFLOW = REPO / ".github" / "workflows" / "sprites-export-model.yml"


def parse(path):
    return ast.parse(path.read_text(encoding="utf-8"))


def functions(path):
    return {n.name for n in ast.walk(parse(path)) if isinstance(n, ast.FunctionDef)}


def constants(path):
    found = {}
    for node in parse(path).body:
        if isinstance(node, ast.Assign) and isinstance(node.value, ast.Constant):
            for target in node.targets:
                found[target.id] = node.value.value
    return found


def test_every_script_parses_and_exposes_its_entry_points():
    assert {"build_model", "main"} <= functions(BUILD)
    assert {"build_parts"} <= functions(ANATOMY)
    assert "make_markers" in functions(MARKERS)
    assert {"measure", "world_points", "rebuilt_signatures", "main"} <= functions(CHECKS)


def test_the_build_names_match_the_manifest():
    import json

    manifest = json.loads((MODELS / "border-collie.json").read_text())
    names = constants(BUILD)
    assert names["COLLECTION_NAME"] == manifest["source"]["collection"]
    assert names["OUTPUT_NAME"] == Path(manifest["blend"]).name
    assert manifest["blend"].startswith("generated/")
    assert names["SOURCE_FPS"] == 24


def test_the_checker_reads_the_markers_of_the_layout_of_each_model():
    text = CHECKS.read_text(encoding="utf-8")
    assert "layout.MARKERS" in text  # the names live in the pure layout of each model


def test_the_checker_uses_the_pure_measures_and_the_tolerances_of_the_configuration():
    text = CHECKS.read_text(encoding="utf-8")
    for name in ("shape_checks", "geometry_hash"):
        assert name in text
    assert "raise RuntimeError" in text  # a failed check fails the job


def test_the_workflow_runs_the_build_and_the_checks_before_exporting():
    text = MODEL_WORKFLOW.read_text(encoding="utf-8")
    assert text.index("build.py") < text.index("model_checks.py") < text.index("export_sprites.py")
    assert '-- --model "$MODEL"' in text


def test_the_scripts_never_save_over_the_artists_files():
    for path in (ANATOMY, MARKERS, CHECKS):
        assert "save_as_mainfile" not in path.read_text(encoding="utf-8")


RIG = MODELS / "border_collie" / "rig.py"
ANIMATIONS = MODELS / "border_collie" / "animations.py"


def test_the_rig_and_animation_scripts_expose_their_entry_points():
    assert {"make_armature", "skin_parts", "attach_markers"} <= functions(RIG)
    assert {"build_actions"} <= functions(ANIMATIONS)
    assert constants(RIG)["RIG_NAME"] == "BorderCollieRig"


def test_the_rig_name_matches_the_manifest_and_the_actions_match_the_animations():
    import json

    manifest = json.loads((MODELS / "border-collie.json").read_text())
    assert constants(RIG)["RIG_NAME"] == manifest["armature"]
    text = ANIMATIONS.read_text(encoding="utf-8")
    for animation in manifest["animations"]:
        assert f'"{animation["action"]}"' in text


def test_the_animations_use_the_pure_gait_and_never_key_the_root():
    text = ANIMATIONS.read_text(encoding="utf-8")
    assert "gait.pose" in text and "gait.leg_targets" in text
    assert '"root"' not in text  # the root bone never moves: the dog stays in place


def test_the_checker_measures_duration_loop_and_stride():
    text = CHECKS.read_text(encoding="utf-8")
    for name in ("duration_check", "loop_closed_check", "stance_speed", "stride_check", "controls_rules"):
        assert name in text


FUR = MODELS / "common" / "fur.py"
MATERIALS = MODELS / "common" / "materials.py"


def test_the_fur_and_material_scripts_expose_their_entry_points():
    assert "add_hair" in functions(FUR)
    assert "add_fur" in functions(MODELS / "border_collie" / "fur.py")
    assert "make_fur_material" in functions(MATERIALS)


def test_the_fur_uses_the_fixed_seed_of_the_layout_and_the_build_adds_it_after_the_skin():
    text = FUR.read_text(encoding="utf-8")
    assert ".seed = spec.seed" in text and 'type = "HAIR"' in text
    build = BUILD.read_text(encoding="utf-8")
    assert build.index("skin_parts") < build.index("add_fur")  # the armature modifier goes first


def test_the_material_mixes_two_tones_and_multiplies_a_fractal_noise_at_35_percent():
    text = MATERIALS.read_text(encoding="utf-8")
    assert "ShaderNodeTexNoise" in text and "MULTIPLY" in text and "0.35" in text
    assert "ShaderNodeHairInfo" in text  # the tips of the hair are lighter than its roots


def test_the_checker_checks_seeds_and_the_sameness_of_materials():
    text = CHECKS.read_text(encoding="utf-8")
    for name in ("fur_seeds", "same_materials", "same_fur", "signature_hash"):
        assert name in text


HEN = MODELS / "hen"
SOLIDS = MODELS / "common" / "solids.py"


def test_the_hen_scripts_expose_their_entry_points_and_share_the_solids_with_the_dog():
    assert {"build_model", "main"} <= functions(HEN / "build.py")
    assert "build_parts" in functions(HEN / "anatomy.py")
    assert {"solid_mesh", "build_parts"} <= functions(SOLIDS)
    for path in (HEN / "anatomy.py", ANATOMY):
        assert "solids.build_parts" in path.read_text(encoding="utf-8")


def test_the_hen_build_matches_its_manifest():
    import json

    manifest = json.loads((MODELS / "hen.json").read_text())
    assert constants(HEN / "build.py")["OUTPUT_NAME"] == Path(manifest["blend"]).name
    assert manifest["blend"].startswith("generated/")


def test_the_checker_skips_the_skeleton_checks_only_when_the_manifest_declares_no_armature():
    text = CHECKS.read_text(encoding="utf-8")
    assert "CHECK rig: SKIP" in text and "shape_checks" in text
    assert "Falta el armazón" in text  # a declared armature that is missing is a failure


COMMON = MODELS / "common"


def test_the_hen_rig_and_animation_scripts_expose_their_entry_points():
    assert {"make_armature", "skin_parts", "attach_markers"} <= functions(HEN / "rig.py")
    assert {"build_actions"} <= functions(HEN / "animations.py")
    assert {"make_armature", "skin_parts", "attach_markers"} <= functions(COMMON / "rig.py")
    assert {"leg_pose", "key", "assign_action"} <= functions(COMMON / "posing.py")
    for path in (HEN / "rig.py", MODELS / "border_collie" / "rig.py"):
        assert "shared.make_armature" in path.read_text(encoding="utf-8")


def test_the_hen_rig_name_and_actions_match_the_manifest():
    import json

    manifest = json.loads((MODELS / "hen.json").read_text())
    assert constants(HEN / "rig.py")["RIG_NAME"] == manifest["armature"]
    text = (HEN / "animations.py").read_text(encoding="utf-8")
    for animation in manifest["animations"]:
        assert f'"{animation["action"]}"' in text


def test_the_hen_animations_use_the_pure_motion_and_never_key_the_root():
    text = (HEN / "animations.py").read_text(encoding="utf-8")
    assert "motion.pose" in text and "motion.leg_targets" in text
    assert '"root"' not in text


def test_the_hen_build_adds_the_skeleton_and_the_actions_and_the_checker_records_the_implied_speed():
    text = (HEN / "build.py").read_text(encoding="utf-8")
    for name in ("make_armature", "skin_parts", "attach_markers", "build_actions"):
        assert name in text
    assert "implied_walk_speed" in CHECKS.read_text(encoding="utf-8")


def test_the_hen_feathers_share_the_hair_of_the_dog_and_are_added_after_the_skin():
    feathers = (HEN / "feathers.py").read_text(encoding="utf-8")
    assert "add_feathers" in functions(HEN / "feathers.py") and "shared.add_hair" in feathers
    assert "add_hair" in functions(MODELS / "common" / "fur.py")
    build = (HEN / "build.py").read_text(encoding="utf-8")
    assert build.index("skin_parts") < build.index("add_feathers")


def test_the_checker_checks_the_hue_of_the_plumage():
    text = CHECKS.read_text(encoding="utf-8")
    assert "plumage_check" in text and "plumage_hue_check" in text
