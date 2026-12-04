"""The pure helpers of the export checks of the CI job (ci/export_checks.py).
The checks themselves run Blender and only run in the job."""
import importlib.util
import json
from pathlib import Path

import pytest

TOOL = Path(__file__).resolve().parent.parent
CHECKS = TOOL / "ci" / "export_checks.py"
VARIANTS = TOOL / "ci" / "make_export_variants.py"
WORKFLOW = TOOL.parent.parent / ".github" / "workflows" / "sprites-export.yml"


@pytest.fixture(scope="module")
def checks():
    spec = importlib.util.spec_from_file_location("export_checks", CHECKS)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def document(directions=("sw", "nw"), frames=1, shadow=True, canvas=512, offset=(10, 20), size=(30, 40)):
    def entry(has_shadow):
        item = {
            "atlas": "m_body_00",
            "rect": {"x": 2, "y": 2, "w": size[0], "h": size[1]},
            "offset": {"x": offset[0], "y": offset[1]},
            "pivot_canvas": {"x": canvas / 2, "y": canvas / 2},
        }
        return item

    animation_directions = {}
    for direction in directions:
        animation_directions[direction] = []
        for index in range(frames):
            frame = {"name": f"m_idle_{direction}_{index:03d}", "index": index, "body": entry(False)}
            if shadow:
                frame["shadow"] = {"empty": False, **entry(True)}
            animation_directions[direction].append(frame)
    passes = {"body": {"atlases": [{"name": "m_body_00", "file": "m_body_00.png", "width": 64, "height": 64}]}}
    if shadow:
        passes["shadow"] = {"atlases": []}
    return {
        "canvas": {"width": canvas, "height": canvas},
        "directions": list(directions),
        "passes": passes,
        "animations": [{"name": "idle", "loop": True, "frames": frames, "directions": animation_directions}],
    }


def test_the_frame_names_are_all_directions_by_all_frames(checks):
    names = checks.frame_names_in(document(("sw", "nw"), frames=2))
    assert names == {
        "m_idle_sw_000", "m_idle_sw_001", "m_idle_nw_000", "m_idle_nw_001",
    }


def test_the_expected_names_follow_the_manifest(checks, config):
    from sprite_export.validation import load_and_validate

    manifest, _ = load_and_validate(TOOL / "models" / "test-quadruped.json", config)
    expected = checks.expected_frame_names(manifest, config, source_fps=24.0)
    assert "test-quadruped_idle_s_000" in expected
    assert "test-quadruped_walk_se_001" in expected
    assert len(expected) == 8 * (1 + 2)  # idle 1..2 gives 1 frame; walk 1..4 gives 2


def test_the_directions_of_a_document_must_be_exactly_the_given_ones(checks):
    checks.check_only_directions(document(("sw", "nw", "ne", "se")), ["sw", "nw", "ne", "se"])
    with pytest.raises(AssertionError):
        checks.check_only_directions(document(("sw", "s")), ["sw", "nw"])


def test_a_document_without_shadow_has_no_shadow_pass(checks):
    checks.check_no_shadow(document(shadow=False))
    with pytest.raises(AssertionError):
        checks.check_no_shadow(document(shadow=True))


def test_same_pixels_per_tile_compares_sizes_and_shifted_offsets(checks):
    small = document(canvas=512, offset=(10, 20), size=(30, 40))
    large = document(canvas=1024, offset=(266, 276), size=(30, 40))
    checks.check_same_pixels_per_tile(small, large)
    with pytest.raises(AssertionError):
        checks.check_same_pixels_per_tile(small, document(canvas=1024, offset=(266, 276), size=(60, 80)))
    with pytest.raises(AssertionError):
        checks.check_same_pixels_per_tile(small, document(canvas=1024, offset=(10, 20), size=(30, 40)))


def test_the_pivot_of_a_1024_canvas_is_its_centre(checks):
    checks.check_pivot_is_centre(document(canvas=1024))
    bad = document(canvas=1024)
    bad["animations"][0]["directions"]["sw"][0]["body"]["pivot_canvas"] = {"x": 256.0, "y": 256.0}
    with pytest.raises(AssertionError):
        checks.check_pivot_is_centre(bad)


def test_a_snapshot_sees_hidden_files_and_subfolders(checks, tmp_path):
    (tmp_path / "a.png").write_bytes(b"A")
    (tmp_path / ".querencia_export").write_text("{}")
    (tmp_path / "sub").mkdir()
    (tmp_path / "sub" / "b.png").write_bytes(b"B")
    assert checks.snapshot(tmp_path) == {"a.png": b"A", ".querencia_export": b"{}", "sub/b.png": b"B"}
    assert checks.snapshot(tmp_path / "missing") == {}


def test_the_exit_code_and_text_are_asserted_together(checks):
    result = checks.Result(2, "Error: ... frame=m_idle_sw_000 ...")
    checks.expect(result, 2, "m_idle_sw_000")
    with pytest.raises(AssertionError):
        checks.expect(result, 1, "m_idle_sw_000")
    with pytest.raises(AssertionError):
        checks.expect(result, 2, "otro fotograma")


def test_the_variants_script_builds_a_hidden_and_a_huge_model():
    text = VARIANTS.read_text(encoding="utf-8")
    assert "hide_render" in text and "scale" in text and "build_model" in text


def test_the_job_runs_the_export_checks_after_the_export():
    text = WORKFLOW.read_text(encoding="utf-8")
    assert text.index("Export the test model") < text.index("ci/export_checks.py")
    assert "--blender" in text


def test_the_test_manifest_has_the_short_animations_the_checks_expect(config):
    data = json.loads((TOOL / "models" / "test-quadruped.json").read_text())
    assert [(a["name"], a["start"], a["end"]) for a in data["animations"]] == [
        ("idle", 1, 2),
        ("walk", 1, 4),
    ]
