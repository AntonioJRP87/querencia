"""The plan of the matrix of the player and the manifest of a chunk
(spec 010, RF-11, RNF-3)."""
import importlib.util
import json
from pathlib import Path

import pytest

from conftest import CONFIG_PATH
from sprite_export import player_index
from sprite_export.config import load_config
from sprite_export.errors import ExitCode, ExportError
from sprite_export.validation import validate_manifest_data

TOOL = Path(__file__).resolve().parents[1]
ROOT = TOOL.parents[1]
CATALOG = ROOT / "assets" / "data" / "player_catalog.json"


def load(name):
    spec = importlib.util.spec_from_file_location(name, TOOL / "ci" / f"{name}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


plan = load("player_plan")
manifest = load("player_manifest")

PLAYER = "tools/blender/models/player/"


@pytest.fixture(scope="module")
def catalog():
    return player_index.load_catalog(CATALOG)


@pytest.fixture
def settings():
    return plan.PlanConfig(seconds_per_render=12, job_minutes=60, setup_minutes=10, max_jobs_per_matrix=256)


# ---- which layers a change touches ---------------------------------------


# A piece alone cannot be measured: the coherence (RF-9) and the reference (RF-15) need the body
# and the features of its silhouette, so they are exported with it (reviewer of 010f).
BASE_S1 = {"body-s1", "features-s1"}
BASE_S2 = {"body-s2", "features-s2"}


def test_an_outfit_piece_touches_its_two_silhouettes_and_their_body(catalog):
    found = plan.layers_for_changes([f"{PLAYER}outfits/workwear.py"], catalog)
    assert set(found.layers) == {"outfit-workwear-s1", "outfit-workwear-s2"} | BASE_S1 | BASE_S2
    assert found.warnings == []


def test_a_hair_piece_touches_its_two_silhouettes_and_their_body(catalog):
    found = plan.layers_for_changes([f"{PLAYER}hair/bun.py"], catalog)
    assert set(found.layers) == {"hair-bun-s1", "hair-bun-s2"} | BASE_S1 | BASE_S2


def test_a_tool_piece_touches_that_tool_and_the_body_it_is_measured_on(catalog):
    found = plan.layers_for_changes([f"{PLAYER}tools/hoe.py"], catalog)
    assert set(found.layers) == {"tool-hoe"} | BASE_S1


@pytest.mark.parametrize(
    "path",
    [
        f"{PLAYER}rig.py",
        f"{PLAYER}animations.py",
        f"{PLAYER}gait.py",
        f"{PLAYER}materials.py",
        f"{PLAYER}layout.py",
        f"{PLAYER}build.py",
        f"{PLAYER}outfits/__init__.py",
        "tools/blender/models/common/rig.py",
        "tools/blender/sprite_export/pipeline.py",
        "tools/blender/blender_render.py",
        "tools/blender/export_config.json",
        "assets/data/player_catalog.json",
        "assets/data/controls_rules.json",
        ".github/workflows/sprites-export-player.yml",
        ".github/workflows/sprites-export-player-layer.yml",
        "tools/blender/escena_plantilla.blend",
        "tools/blender/requirements-ci.txt",
        "tools/blender/ci/player_manifest.py",
    ],
)
def test_a_common_change_touches_every_layer(catalog, path):
    found = plan.layers_for_changes([path], catalog)
    assert len(found.layers) == 52
    assert found.layers[0] == "body-s1"


@pytest.mark.parametrize(
    "path",
    [
        "docs/gdd.md",
        "lib/main.dart",
        "tools/blender/sprite_export/player_sheets.py",
        "tools/blender/sprite_export/player_index.py",
        "tools/blender/sprite_export/review.py",
        "tools/blender/ci/player_review.py",
        "tools/blender/tests/test_ramp.py",
        "tools/blender/models/border_collie/build.py",
    ],
)
def test_a_change_that_does_not_render_the_player_touches_nothing(catalog, path):
    found = plan.layers_for_changes([path], catalog)
    assert found.layers == []


def test_a_piece_the_catalog_does_not_have_counts_as_common_with_a_warning(catalog):
    found = plan.layers_for_changes([f"{PLAYER}outfits/_helpers.py", f"{PLAYER}tools/axe.py"], catalog)
    assert len(found.layers) == 52
    assert found.warnings == [
        f"{PLAYER}outfits/_helpers.py: no es un conjunto del catálogo; se exportan todas las capas",
        f"{PLAYER}tools/axe.py: no es una herramienta del catálogo; se exportan todas las capas",
    ]


def test_several_changes_are_added_without_repeating(catalog):
    found = plan.layers_for_changes(
        [f"{PLAYER}tools/hoe.py", f"{PLAYER}outfits/garden.py", f"{PLAYER}outfits/garden.py", "docs/x.md"], catalog
    )
    assert set(found.layers) == {"outfit-garden-s1", "outfit-garden-s2", "tool-hoe"} | BASE_S1 | BASE_S2
    assert len(found.layers) == len(set(found.layers))


def test_windows_paths_and_dot_slash_are_the_same(catalog):
    found = plan.layers_for_changes(["./tools\\blender\\models\\player\\tools\\hoe.py"], catalog)
    assert set(found.layers) == {"tool-hoe"} | BASE_S1


# ---- chunks ---------------------------------------------------------------


def test_the_minutes_of_an_animation_are_frames_times_directions_times_seconds(catalog, settings):
    run = next(a for a in catalog.animations if a.name == "run")
    assert plan.animation_minutes(run, 8, settings) == pytest.approx(8 * 8 * 12 / 60)


def test_a_layer_is_split_in_chunks_that_fit_the_job(catalog, settings):
    layer = player_index.find_layer(catalog, "outfit-workwear-s1")
    chunks = plan.split_layer(layer, settings)
    budget = settings.job_minutes - settings.setup_minutes
    assert len(chunks) > 1
    assert all(sum(plan.animation_minutes(a, 8, settings) for a in chunk) <= budget for chunk in chunks)
    flat = [a.name for chunk in chunks for a in chunk]
    assert flat == [a.name for a in layer.animations]


def test_a_small_layer_is_one_chunk(catalog, settings):
    layer = player_index.find_layer(catalog, "tool-hoe")
    assert [[a.name for a in chunk] for chunk in plan.split_layer(layer, settings)] == [["dig"]]


def test_an_animation_that_does_not_fit_goes_alone_with_a_warning(catalog):
    tight = plan.PlanConfig(seconds_per_render=12, job_minutes=15, setup_minutes=10, max_jobs_per_matrix=256)
    layer = player_index.find_layer(catalog, "body-s1")
    warnings = []
    chunks = plan.split_layer(layer, tight, warnings)
    assert all(len(chunk) == 1 for chunk in chunks)
    assert len(chunks) == 18
    assert any("no cabe" in w for w in warnings)


# ---- the matrix -----------------------------------------------------------


def test_the_matrix_is_split_by_kind(catalog, settings):
    result = plan.build_plan(player_index.required_layers(catalog), catalog, settings)
    assert set(result["matrices"]) == {"body", "features", "outfit", "hair", "tool"}
    for kind, matrix in result["matrices"].items():
        assert len(matrix["include"]) <= settings.max_jobs_per_matrix
    first = result["matrices"]["tool"]["include"][0]
    assert first == {
        "layer": "tool-hoe", "model": "player-tool-hoe", "kind": "tool", "chunk": 1, "chunks": 1,
        "animations": "dig", "name": "tool-hoe-1", "minutes": 12 * 8 * 12 / 60,
    }
    assert result["empty"] is False
    assert result["layers"][0] == "body-s1" and len(result["layers"]) == 52


def test_the_animations_of_a_job_are_written_as_a_comma_list(catalog, settings):
    result = plan.build_plan(player_index.required_layers(catalog), catalog, settings)
    first = result["matrices"]["outfit"]["include"][0]
    assert first["animations"].split(",")[0] == "idle"
    assert first["chunk"] == 1 and first["chunks"] >= 2


def test_the_total_estimate_adds_the_jobs_and_the_setup(catalog, settings):
    result = plan.build_plan(player_index.required_layers(catalog)[:1], catalog, settings)
    jobs = [j for m in result["matrices"].values() for j in m["include"]]
    assert result["estimated_minutes"] == pytest.approx(
        sum(j["minutes"] for j in jobs) + settings.setup_minutes * len(jobs)
    )
    assert result["jobs"] == len(jobs)


def test_nothing_to_do_is_an_empty_plan(catalog, settings):
    result = plan.build_plan([], catalog, settings)
    assert result["empty"] is True and result["jobs"] == 0
    assert result["matrices"] == {}


def test_a_kind_with_too_many_jobs_is_an_error(catalog):
    small = plan.PlanConfig(seconds_per_render=12, job_minutes=60, setup_minutes=10, max_jobs_per_matrix=3)
    with pytest.raises(ExportError) as error:
        plan.build_plan(player_index.required_layers(catalog), catalog, small)
    assert error.value.code == "player_plan.too_many_jobs"


def test_the_filter_keeps_the_layers_and_animations_asked_for(catalog, settings):
    layers = plan.filter_layers(player_index.required_layers(catalog), ["body-s1", "outfit-*-s1"], ["idle", "walk"])
    assert [l.model for l in layers][:2] == ["player-body-s1", "player-outfit-workwear-s1"]
    assert len([l for l in layers if l.kind == "outfit"]) == 12
    assert all([a.name for a in l.animations] == ["idle", "walk"] for l in layers)
    result = plan.build_plan(layers, catalog, settings)
    assert result["jobs"] == 13


def test_a_filter_with_an_unknown_animation_is_an_error(catalog):
    with pytest.raises(ExportError) as error:
        plan.filter_layers(player_index.required_layers(catalog), None, ["fly"])
    assert error.value.code == "player_plan.unknown_animation"


def test_a_tool_filtered_by_an_animation_it_does_not_have_has_none(catalog):
    layers = plan.filter_layers(player_index.required_layers(catalog), ["tool-hoe"], ["idle"])
    assert layers == []


def test_the_plan_config_is_read_from_the_export_config():
    read = plan.load_plan_config(CONFIG_PATH)
    assert (read.seconds_per_render, read.job_minutes, read.setup_minutes, read.max_jobs_per_matrix) == (3, 60, 5, 256)


@pytest.mark.parametrize(
    "block",
    [None, 3, {"seconds_per_render": 0, "job_minutes": 60, "setup_minutes": 10, "max_jobs_per_matrix": 256},
     {"seconds_per_render": 12, "job_minutes": 60, "setup_minutes": 60, "max_jobs_per_matrix": 256},
     {"seconds_per_render": 12, "job_minutes": 60, "setup_minutes": 10, "max_jobs_per_matrix": 1.5},
     {"seconds_per_render": 12, "job_minutes": 60, "setup_minutes": 10},
     {"seconds_per_render": True, "job_minutes": 60, "setup_minutes": 10, "max_jobs_per_matrix": 256}],
)
def test_a_wrong_plan_config_is_an_error(tmp_path, block):
    data = json.loads(CONFIG_PATH.read_text(encoding="utf-8"))
    if block is None:
        del data["player_plan"]
    else:
        data["player_plan"] = block
    path = tmp_path / "config.json"
    path.write_text(json.dumps(data), encoding="utf-8")
    with pytest.raises(ExportError) as error:
        plan.load_plan_config(path)
    assert error.value.code == "player_plan.config_invalid"


def test_the_real_config_still_loads_with_the_new_block():
    assert load_config(CONFIG_PATH).fps == 12


# ---- the command of the plan ---------------------------------------------


def run_plan(tmp_path, *args):
    out = tmp_path / "plan.json"
    lines = []
    code = plan.main(["--catalog", str(CATALOG), "--config", str(CONFIG_PATH), "--out", str(out), *args], emit=lines.append)
    return code, (json.loads(out.read_text(encoding="utf-8")) if out.is_file() else None), lines


def test_the_command_plans_from_a_list_of_changed_files(tmp_path):
    changed = tmp_path / "changed.txt"
    changed.write_text(f"{PLAYER}tools/hoe.py\ndocs/x.md\n\n", encoding="utf-8")
    code, result, lines = run_plan(tmp_path, "--changed-files", str(changed))
    assert code == 0
    assert set(result["layers"]) == {"tool-hoe", "body-s1", "features-s1"}
    assert result["jobs"] >= 3
    assert any("tool-hoe" in line for line in lines)


def test_the_command_plans_everything_with_all(tmp_path):
    code, result, _ = run_plan(tmp_path, "--all")
    assert code == 0 and len(result["layers"]) == 52


def test_the_command_applies_the_pilot_filter(tmp_path):
    code, result, _ = run_plan(tmp_path, "--all", "--layers", "body-s1,hair-short-s1", "--animations", "idle")
    assert code == 0
    assert result["layers"] == ["body-s1", "hair-short-s1"] and result["jobs"] == 2


def test_the_command_with_no_changes_writes_an_empty_plan(tmp_path):
    changed = tmp_path / "changed.txt"
    changed.write_text("docs/x.md\n", encoding="utf-8")
    code, result, lines = run_plan(tmp_path, "--changed-files", str(changed))
    assert code == 0 and result["empty"] is True
    assert any("nada que exportar" in line for line in lines)


def test_the_command_needs_changes_or_all(tmp_path):
    code, result, _ = run_plan(tmp_path)
    assert code == int(ExitCode.USAGE) and result is None


def test_the_command_reports_a_missing_changed_file(tmp_path):
    code, _, lines = run_plan(tmp_path, "--changed-files", str(tmp_path / "none.txt"))
    assert code == int(ExitCode.USAGE)


def test_the_command_reports_the_errors_of_the_tool(tmp_path):
    code, _, lines = run_plan(tmp_path, "--all", "--animations", "fly")
    assert code == int(ExitCode.VALIDATION)
    assert any("player_plan.unknown_animation" in line for line in lines)


def test_the_command_prints_warnings_and_goes_to_stdout_without_out(tmp_path, capsys):
    changed = tmp_path / "changed.txt"
    changed.write_text(f"{PLAYER}tools/axe.py\n", encoding="utf-8")
    code = plan.main(["--catalog", str(CATALOG), "--config", str(CONFIG_PATH), "--changed-files", str(changed)])
    printed = capsys.readouterr().out
    assert code == 0
    assert '"empty": false' in printed and "no es una herramienta del catálogo" in printed


def test_the_command_with_a_wrong_option_is_a_usage_error():
    assert plan.main(["--nothing"], emit=lambda line: None) == int(ExitCode.USAGE)


# ---- the manifest of a chunk ----------------------------------------------


def test_the_manifest_of_a_body_chunk(catalog):
    data = manifest.build_manifest_data(catalog, "body-s1", ["idle", "run"])
    assert data["model"] == "player-body-s1"
    assert data["type"] == "player" and data["directions"] == 8 and data["canvas"] == 1024
    assert data["shadow"] is False and data["depth"] is True and data["atlas_group"] == "clip"
    assert data["render_box"] is True
    assert data["layer"] == {"kind": "body", "silhouette": "s1"}
    assert "holdout" not in data
    assert data["source"] == {"collection": "Body"} and data["armature"] == "PlayerRig"
    assert data["blend"] == "generated/player-s1.blend"
    assert data["animations"] == [
        {"name": "idle", "action": "idle", "start": 1, "end": 24, "loop": True},
        {"name": "run", "action": "run", "start": 1, "end": 16, "loop": True},
    ]


def test_the_other_layers_hold_out_the_body_of_their_silhouette(catalog):
    outfit = manifest.build_manifest_data(catalog, "outfit-garden-s2", ["idle"])
    assert outfit["holdout"] == ["Body"] and outfit["blend"] == "generated/player-s2.blend"
    assert outfit["source"] == {"collection": "Outfit_garden"}
    assert outfit["layer"] == {"kind": "outfit", "variant": "garden", "silhouette": "s2"}
    hair = manifest.build_manifest_data(catalog, "hair-bun-s1", ["idle"])
    assert hair["layer"] == {"kind": "hair", "variant": "bun", "silhouette": "s1"}
    features = manifest.build_manifest_data(catalog, "features-s2", ["idle"])
    assert features["holdout"] == ["Body"] and features["source"] == {"collection": "Features"} and features["layer"] == {"kind": "features", "silhouette": "s2"}


def test_a_tool_is_the_same_for_both_silhouettes_and_is_in_the_first_blend(catalog):
    tool = manifest.build_manifest_data(catalog, "tool-hoe", ["dig"])
    assert tool["layer"] == {"kind": "tool", "variant": "hoe"}
    assert tool["holdout"] == ["Body"] and tool["blend"] == "generated/player-s1.blend"
    assert tool["source"] == {"collection": "Tool_hoe"}


def test_a_once_animation_has_one_frame_more_than_its_seconds_at_the_source_rate(catalog):
    data = manifest.build_manifest_data(catalog, "tool-hoe", ["dig"])
    assert data["animations"] == [{"name": "dig", "action": "dig", "start": 1, "end": 24, "loop": False}]


def test_the_manifest_of_every_chunk_is_valid(catalog):
    config = load_config(CONFIG_PATH)
    for layer in player_index.required_layers(catalog):
        names = [a.name for a in layer.animations]
        data = manifest.build_manifest_data(catalog, layer.model, names)
        report = validate_manifest_data(data, config)
        assert report.errors == [], (layer.model, [e.format() for e in report.errors])


@pytest.mark.parametrize(
    "layer, animations, code",
    [("hat-red", ["idle"], "player_manifest.unknown_layer"),
     ("body-s1", ["fly"], "player_manifest.unknown_animation"),
     ("tool-hoe", ["idle"], "player_manifest.unknown_animation"),
     ("body-s1", [], "player_manifest.no_animations"),
     ("body-s1", ["idle", "idle"], "player_manifest.repeated_animation")],
)
def test_a_wrong_chunk_is_an_error(catalog, layer, animations, code):
    with pytest.raises(ExportError) as error:
        manifest.build_manifest_data(catalog, layer, animations)
    assert error.value.code == code


def test_the_command_writes_the_manifest(tmp_path):
    out = tmp_path / "m" / "manifest.json"
    lines = []
    code = manifest.main(
        ["--catalog", str(CATALOG), "--layer", "outfit-garden-s1", "--animations", "idle,walk", "--out", str(out)],
        emit=lines.append,
    )
    assert code == 0
    assert json.loads(out.read_text(encoding="utf-8"))["model"] == "player-outfit-garden-s1"


def test_the_command_of_the_manifest_reports_errors(tmp_path):
    lines = []
    code = manifest.main(
        ["--catalog", str(CATALOG), "--layer", "hat", "--animations", "idle", "--out", str(tmp_path / "m.json")],
        emit=lines.append,
    )
    assert code == int(ExitCode.VALIDATION)
    assert any("player_manifest.unknown_layer" in line for line in lines)
    assert manifest.main([], emit=lambda line: None) == int(ExitCode.USAGE)


def test_an_unreadable_plan_config_is_an_error(tmp_path):
    with pytest.raises(ExportError) as error:
        plan.load_plan_config(tmp_path / "none.json")
    assert error.value.code == "player_plan.config_invalid"
    broken = tmp_path / "broken.json"
    broken.write_text("[", encoding="utf-8")
    with pytest.raises(ExportError):
        plan.load_plan_config(broken)


def test_a_layer_is_found_by_its_short_id_or_its_model(catalog):
    assert player_index.find_layer(catalog, "tool-hoe") == player_index.find_layer(catalog, "player-tool-hoe")
    assert player_index.find_layer(catalog, "hat") is None
    assert player_index.layer_id("player-body-s1") == "body-s1"


@pytest.mark.parametrize(
    "model, name",
    [("player-body-s2", "Body"), ("player-features-s1", "Features"), ("player-outfit-workwear-s1", "Outfit_workwear"),
     ("player-hair-short-s2", "Hair_short"), ("player-outfit-garden-s2", "Outfit_garden"),
     ("player-tool-watering-can", "Tool_watering_can"), ("player-tool-hoe", "Tool_hoe")],
)
def test_the_collection_of_a_layer(model, name):
    assert player_index.collection_name(model) == name


def test_the_whole_catalog_fits_in_jobs_with_the_measured_times(catalog):
    """With the border render a render takes ~1-2 s in the CI; 3 s per render with
    5 min of setup (measured in the pilot, spec 010d T3) keeps a job under the hour."""
    config = plan.load_plan_config(CONFIG_PATH)
    result = plan.build_plan(player_index.required_layers(catalog), catalog, config)
    assert result["warnings"] == []
    assert 0 < result["jobs"] <= config.max_jobs_per_matrix * 5
    for matrix in result["matrices"].values():
        assert len(matrix["include"]) <= config.max_jobs_per_matrix
        for job in matrix["include"]:
            assert job["minutes"] + config.setup_minutes <= config.job_minutes
    assert result["estimated_minutes"] / 60 < 120  # hours of runner for the whole catalog


def test_a_change_in_the_box_or_the_webp_code_does_not_render_every_layer(catalog):
    for name in ("render_box", "webp_io"):
        found = plan.layers_for_changes([f"tools/blender/sprite_export/{name}.py"], catalog)
        assert found.layers == [], name


def test_the_manifest_of_a_body_exports_the_18_animations_with_their_ranges(catalog):
    names = [a["id"] for a in json.loads(CATALOG.read_text())["animations"]]
    data = manifest.build_manifest_data(catalog, "body-s2", names)
    assert [a["name"] for a in data["animations"]] == names and len(names) == 18
    by_name = {a["name"]: a for a in data["animations"]}
    assert by_name["sleep"] == {"name": "sleep", "action": "sleep", "start": 1, "end": 48, "loop": True}
    assert by_name["celebrate"] == {"name": "celebrate", "action": "celebrate", "start": 1, "end": 28, "loop": False}
    assert by_name["talk"]["end"] == 20 and by_name["water"]["end"] == 28


def test_the_manifest_ranges_give_the_frames_of_the_catalog_and_the_actions_of_the_layout(catalog):
    from sprite_export import timing

    names = [a["id"] for a in json.loads(CATALOG.read_text())["animations"]]
    data = manifest.build_manifest_data(catalog, "body-s1", names)
    seconds = {a["id"]: a["seconds"] for a in json.loads(CATALOG.read_text())["animations"]}
    for item in data["animations"]:
        assert timing.frame_count(item["start"], item["end"], 24, 12) == round(seconds[item["name"]] * 12), item["name"]
