"""The reference renders of the player: which samples are built, their chunks and
their manifest (spec 010b2, T6; RF-15)."""
import importlib.util
import json
from pathlib import Path

import pytest

from conftest import CONFIG_PATH
from sprite_export import player_index, player_sheets
from sprite_export.validation import validate_manifest_data
from sprite_export.config import load_config

TOOL = Path(__file__).resolve().parents[1]
CATALOG = TOOL.parents[1] / "assets" / "data" / "player_catalog.json"


def load(name):
    spec = importlib.util.spec_from_file_location(name, TOOL / "ci" / f"{name}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


reference = load("player_reference")
plan_mod = load("player_plan")
review = load("player_review")

PILOT_LAYERS = ["body-s1", "features-s1", "outfit-workwear-s1", "hair-short-s1", "tool-hoe"]
PILOT_ANIMATIONS = ["idle", "walk", "run", "walk-tired", "dig"]


@pytest.fixture(scope="module")
def catalog():
    return player_index.load_catalog(CATALOG)


@pytest.fixture(scope="module")
def default(catalog):
    return player_sheets.read_options(json.loads(CATALOG.read_text())).default_look


@pytest.fixture
def settings():
    return plan_mod.PlanConfig(seconds_per_render=12, job_minutes=60, setup_minutes=10, max_jobs_per_matrix=256)


def test_the_pilot_builds_only_the_default_look(catalog, default, settings):
    result = reference.build_plan(catalog, default, settings, PILOT_LAYERS, PILOT_ANIMATIONS)
    assert result["samples"] == ["reference-0"]
    assert not result["empty"]
    assert any(w.startswith("reference-1: no se renderiza, faltan las capas") for w in result["warnings"])


def test_each_chunk_fits_a_job_counting_only_two_directions(catalog, default, settings):
    result = reference.build_plan(catalog, default, settings, PILOT_LAYERS, PILOT_ANIMATIONS)
    jobs = result["matrices"]["reference"]["include"]
    assert ",".join(j["animations"] for j in jobs) == ",".join(PILOT_ANIMATIONS)
    for job in jobs:
        assert job["minutes"] <= settings.budget
        assert job["model"] == "player-reference-0" and job["kind"] == "reference"
        assert job["name"] == f"reference-0-{job['chunk']}" and job["chunks"] == len(jobs)
    frames = sum(a.frames for a in next(l for l in player_index.required_layers(catalog) if l.kind == "body").animations
                 if a.name in PILOT_ANIMATIONS)
    # Two directions instead of eight: a quarter of what the layers cost.
    assert sum(j["minutes"] for j in jobs) == pytest.approx(frames * 2 * 12 / 60)


def test_the_tool_shows_only_in_the_animations_that_use_it(catalog, default, settings):
    job = reference.build_plan(catalog, default, settings, PILOT_LAYERS, PILOT_ANIMATIONS)["matrices"]["reference"]["include"][0]
    arguments = job["scene_args"].split()
    assert arguments[arguments.index("--collections") + 1] == "Body,Features,Outfit_workwear,Hair_short"
    assert arguments[arguments.index("--tool-collection") + 1] == "Tool_hoe"
    assert arguments[arguments.index("--tool-animations") + 1] == "dig"
    assert arguments[arguments.index("--blend") + 1] == "models/generated/player-s1.blend"
    assert arguments[arguments.index("--out") + 1] == "models/generated/player-reference-0.blend"


def test_without_the_tool_layer_its_animations_are_left_out_with_a_note(catalog, default, settings):
    result = reference.build_plan(catalog, default, settings, ["body-s1", "features-s1", "outfit-workwear-s1", "hair-short-s1"], PILOT_ANIMATIONS)
    names = ",".join(j["animations"] for j in result["matrices"]["reference"]["include"])
    assert "dig" not in names and "idle" in names
    assert any("dig no se renderiza, falta la herramienta hoe" in w for w in result["warnings"])
    assert "--tool-collection" not in result["matrices"]["reference"]["include"][0]["scene_args"]


def test_nothing_is_built_when_no_look_has_its_layers(catalog, default, settings):
    result = reference.build_plan(catalog, default, settings, ["body-s2"], None)
    assert result["empty"] and result["matrices"] == {} and result["samples"] == []


def test_all_the_layers_build_the_three_looks(catalog, default, settings):
    result = reference.build_plan(catalog, default, settings, None, None)
    assert result["samples"] == ["reference-0", "reference-1", "reference-2"]


def test_the_manifest_of_a_chunk_is_valid_and_renders_two_directions(catalog, default):
    sample = review.sample_looks(catalog, default)[0]
    data = reference.reference_manifest(catalog, sample, ["idle", "dig"])
    assert data["only_directions"] == ["s", "ne"] and data["canvas"] == 1024 and data["shadow"] is False
    assert data["source"] == {"collection": "Reference"} and "holdout" not in data and "layer" not in data
    assert [a["name"] for a in data["animations"]] == ["idle", "dig"]
    assert data["animations"][1]["end"] == 25 and data["animations"][1]["loop"] is False
    report = validate_manifest_data(data, load_config(CONFIG_PATH))
    assert report.ok, [e.format() for e in report.errors]


def test_the_scene_script_uses_the_same_names_as_the_plan():
    text = (TOOL / "ci" / "player_reference_scene.py").read_text(encoding="utf-8")
    assert f'COLLECTION = "{reference.COLLECTION}"' in text
    assert f'TOOL_VISIBLE = "{reference.TOOL_VISIBLE}"' in text
    assert "import player_reference" not in text and "from player_reference" not in text
    assert "save_as_mainfile" in text and "--blend" in text and "driver_add" in text


def test_the_cli_writes_the_plan_and_the_manifest(tmp_path, capsys):
    out = tmp_path / "plan.json"
    code = reference.main([
        "plan", "--catalog", str(CATALOG), "--config", str(TOOL / "export_config.json"),
        "--layers", ",".join(PILOT_LAYERS), "--animations", ",".join(PILOT_ANIMATIONS), "--out", str(out),
    ])
    assert code == 0
    assert json.loads(out.read_text())["samples"] == ["reference-0"]
    assert "Referencias: 1 aspecto(s) (reference-0)" in capsys.readouterr().out
    manifest = tmp_path / "m.json"
    assert reference.main(["manifest", "--catalog", str(CATALOG), "--sample", "reference-0", "--animations", "idle,walk", "--out", str(manifest)]) == 0
    assert json.loads(manifest.read_text())["model"] == "player-reference-0"
    assert reference.main(["manifest", "--catalog", str(CATALOG), "--sample", "reference-9", "--animations", "idle", "--out", str(manifest)]) != 0
    assert reference.main(["manifest", "--catalog", str(CATALOG), "--sample", "reference-0", "--animations", "fly", "--out", str(manifest)]) != 0
    assert reference.main(["plan"]) != 0
