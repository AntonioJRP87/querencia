"""Joining the chunks of the layers of the player (spec 010, RF-11)."""
import importlib.util
import json
import shutil
from pathlib import Path

import pytest

from conftest import CONFIG_PATH
from fake_renderer import FakeRenderer
from sprite_export import player_index
from sprite_export.config import load_config
from sprite_export.errors import ExitCode, ExportError
from sprite_export.exported import ExportedModel
from sprite_export.pipeline import run
from sprite_export.progress import Progress

TOOL = Path(__file__).resolve().parents[1]
CATALOG = TOOL.parents[1] / "assets" / "data" / "player_catalog.json"


def load(name):
    spec = importlib.util.spec_from_file_location(name, TOOL / "ci" / f"{name}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


merge_mod = load("player_merge")
manifest_mod = load("player_manifest")


def export_chunk(base: Path, layer: str, animations: list[str], name: str):
    """A chunk exported with the fake renderer (small frames, 512 canvas)."""
    catalog = player_index.load_catalog(CATALOG)
    data = manifest_mod.build_manifest_data(catalog, layer, animations)
    data["canvas"] = 512
    for item in data["animations"]:
        item["end"] = 3
    folder = base / "manifests"
    (folder / "generated").mkdir(parents=True, exist_ok=True)
    for blend in ("player-s1.blend", "player-s2.blend"):
        (folder / "generated" / blend).write_bytes(b"b")
    path = folder / f"{name}.json"
    path.write_text(json.dumps(data), encoding="utf-8")
    out = base / "chunks" / name
    run(path, load_config(CONFIG_PATH), FakeRenderer(depth=lambda plan: 1.0), out, progress=Progress(lambda s: None))
    return out


def job(layer, model, chunk, chunks, animations, kind="body"):
    return {
        "layer": layer, "model": model, "kind": kind, "chunk": chunk, "chunks": chunks,
        "animations": ",".join(animations), "name": f"{layer}-{chunk}", "minutes": 1,
    }


@pytest.fixture(scope="module")
def chunks(tmp_path_factory):
    base = tmp_path_factory.mktemp("chunks")
    export_chunk(base, "body-s1", ["idle"], "body-s1-1")
    export_chunk(base, "body-s1", ["walk"], "body-s1-2")
    export_chunk(base, "tool-hoe", ["dig"], "tool-hoe-1")
    return base / "chunks"


def plan_for(*jobs):
    matrices = {}
    for item in jobs:
        matrices.setdefault(item["kind"], {"include": []})["include"].append(item)
    return {"matrices": matrices}


FULL = plan_for(
    job("body-s1", "player-body-s1", 1, 2, ["idle"]),
    job("body-s1", "player-body-s1", 2, 2, ["walk"]),
    job("tool-hoe", "player-tool-hoe", 1, 1, ["dig"], kind="tool"),
)


def test_the_chunks_of_a_layer_become_one_json_with_its_atlases(chunks, tmp_path):
    models = merge_mod.merge(FULL, chunks, tmp_path / "out", "png")
    assert models == ["player-body-s1", "player-tool-hoe"]
    out = tmp_path / "out"
    body = ExportedModel(out, json_name="player-body-s1.json")
    assert body.animations == ("idle", "walk")
    assert body.frame("walk", "s", 0).shape[2] == 4
    document = json.loads((out / "player-body-s1.json").read_text(encoding="utf-8"))
    assert [a["name"] for a in document["passes"]["body"]["atlases"]]
    assert {p.name for p in out.glob("*.png")} == {a["file"] for m in ("player-body-s1", "player-tool-hoe")
        for a in json.loads((out / f"{m}.json").read_text(encoding="utf-8"))["passes"]["body"]["atlases"]}
    assert ExportedModel(out, json_name="player-tool-hoe.json").animations == ("dig",)


def test_the_order_of_the_animations_follows_the_chunks(chunks, tmp_path):
    merge_mod.merge(FULL, chunks, tmp_path)
    assert ExportedModel(tmp_path, json_name="player-body-s1.json").animations == ("idle", "walk")


def test_the_result_is_the_same_twice(chunks, tmp_path):
    merge_mod.merge(FULL, chunks, tmp_path / "a")
    merge_mod.merge(FULL, chunks, tmp_path / "b")
    names = sorted(p.name for p in (tmp_path / "a").iterdir())
    assert names == sorted(p.name for p in (tmp_path / "b").iterdir())
    for name in names:
        assert (tmp_path / "a" / name).read_bytes() == (tmp_path / "b" / name).read_bytes()


def error_of(plan, chunks_dir, tmp_path):
    with pytest.raises(ExportError) as error:
        merge_mod.merge(plan, chunks_dir, tmp_path / "out")
    return error.value


def test_a_chunk_that_is_not_there_is_an_error(chunks, tmp_path):
    plan = plan_for(job("body-s1", "player-body-s1", 1, 2, ["idle"]), job("body-s1", "player-body-s1", 2, 2, ["walk"]),
                    job("tool-hoe", "player-tool-hoe", 1, 1, ["dig"], kind="tool"))
    plan["matrices"]["body"]["include"][1]["name"] = "body-s1-9"
    assert error_of(plan, chunks, tmp_path).code == "player_merge.missing_chunk"


def test_a_plan_without_all_its_chunks_is_an_error(chunks, tmp_path):
    plan = plan_for(job("body-s1", "player-body-s1", 2, 2, ["walk"]))
    assert error_of(plan, chunks, tmp_path).code == "player_merge.missing_chunk"


def test_an_animation_in_two_chunks_is_an_error(chunks, tmp_path):
    plan = plan_for(job("body-s1", "player-body-s1", 1, 2, ["idle"]), job("body-s1", "player-body-s1", 2, 2, ["idle"]))
    plan["matrices"]["body"]["include"][1]["name"] = "body-s1-1"
    assert error_of(plan, chunks, tmp_path).code == "player_merge.repeated_animation"


def test_the_animations_must_be_the_ones_of_the_plan(chunks, tmp_path):
    plan = plan_for(job("body-s1", "player-body-s1", 1, 1, ["idle", "walk"]))
    assert error_of(plan, chunks, tmp_path).code == "player_merge.chunk_mismatch"


def test_a_chunk_of_another_model_is_an_error(chunks, tmp_path):
    plan = plan_for(job("body-s1", "player-body-s1", 1, 1, ["dig"]))
    plan["matrices"]["body"]["include"][0]["name"] = "tool-hoe-1"
    # the folder tool-hoe-1 holds player-tool-hoe.json, not player-body-s1.json
    assert error_of(plan, chunks, tmp_path).code == "player_merge.missing_chunk"
    copy = tmp_path / "copy"
    shutil.copytree(chunks / "tool-hoe-1", copy / "x")
    shutil.copy(copy / "x" / "player-tool-hoe.json", copy / "x" / "player-body-s1.json")
    plan["matrices"]["body"]["include"][0]["name"] = "x"
    assert error_of(plan, copy, tmp_path).code == "player_merge.wrong_model"


def test_chunks_that_describe_other_models_cannot_be_joined(chunks, tmp_path):
    work = tmp_path / "work"
    shutil.copytree(chunks, work)
    path = work / "body-s1-2" / "player-body-s1.json"
    document = json.loads(path.read_text(encoding="utf-8"))
    document["fps"] = 24
    path.write_text(json.dumps(document), encoding="utf-8")
    assert error_of(FULL, work, tmp_path).code == "player_merge.header_mismatch"


def test_the_same_atlas_in_two_chunks_is_an_error(chunks, tmp_path):
    work = tmp_path / "work"
    shutil.copytree(chunks, work)
    first = json.loads((work / "body-s1-1" / "player-body-s1.json").read_text(encoding="utf-8"))
    path = work / "body-s1-2" / "player-body-s1.json"
    document = json.loads(path.read_text(encoding="utf-8"))
    document["passes"]["body"]["atlases"] = first["passes"]["body"]["atlases"]
    path.write_text(json.dumps(document), encoding="utf-8")
    assert error_of(FULL, work, tmp_path).code == "player_merge.repeated_atlas"


def test_an_atlas_file_that_is_not_there_is_an_error(chunks, tmp_path):
    work = tmp_path / "work"
    shutil.copytree(chunks, work)
    next((work / "tool-hoe-1").glob("*.png")).unlink()
    assert error_of(FULL, work, tmp_path).code == "player_merge.missing_atlas"


def test_a_chunk_with_a_broken_json_is_an_error(chunks, tmp_path):
    work = tmp_path / "work"
    shutil.copytree(chunks, work)
    (work / "tool-hoe-1" / "player-tool-hoe.json").write_text("{", encoding="utf-8")
    assert error_of(FULL, work, tmp_path).code == "player_merge.invalid_chunk"


def run_command(tmp_path, plan, chunks_dir):
    path = tmp_path / "plan.json"
    path.write_text(json.dumps(plan), encoding="utf-8")
    lines = []
    code = merge_mod.main(["--plan", str(path), "--chunks", str(chunks_dir), "--out", str(tmp_path / "out")], emit=lines.append)
    return code, lines


def test_the_command_joins_the_chunks(chunks, tmp_path):
    code, lines = run_command(tmp_path, FULL, chunks)
    assert code == 0 and any("2" in line for line in lines)


def test_the_command_reports_the_errors(chunks, tmp_path):
    code, lines = run_command(tmp_path, plan_for(job("body-s1", "player-body-s1", 2, 2, ["walk"])), chunks)
    assert code == int(ExitCode.VALIDATION)
    assert any("player_merge.missing_chunk" in line for line in lines)


def test_the_command_reports_an_unreadable_plan(tmp_path):
    lines = []
    code = merge_mod.main(["--plan", str(tmp_path / "none.json"), "--chunks", str(tmp_path), "--out", str(tmp_path / "o")],
                          emit=lines.append)
    assert code == int(ExitCode.USAGE) and any("invalid_plan" in line for line in lines)
    assert merge_mod.main([], emit=lambda line: None) == int(ExitCode.USAGE)


def test_by_default_the_atlases_are_lossless_webp_with_the_same_pixels(chunks, tmp_path):
    import numpy as np

    merge_mod.merge(FULL, chunks, tmp_path / "png", "png")
    merge_mod.merge(FULL, chunks, tmp_path / "webp")
    out = tmp_path / "webp"
    assert not list(out.glob("*.png")) and list(out.glob("*.webp"))
    for model in ("player-body-s1", "player-tool-hoe"):
        document = json.loads((out / f"{model}.json").read_text(encoding="utf-8"))
        files = [a["file"] for a in document["passes"]["body"]["atlases"]]
        assert files and all(name.endswith(".webp") and (out / name).is_file() for name in files)
        plain = ExportedModel(tmp_path / "png", json_name=f"{model}.json")
        webp = ExportedModel(out, json_name=f"{model}.json")
        for animation in plain.animations:
            for direction in plain.directions:
                for index in range(plain.frame_count(animation, direction)):
                    assert np.array_equal(plain.frame(animation, direction, index), webp.frame(animation, direction, index))


def test_the_webp_atlases_are_smaller_than_the_png(chunks, tmp_path):
    merge_mod.merge(FULL, chunks, tmp_path / "png", "png")
    merge_mod.merge(FULL, chunks, tmp_path / "webp")
    size = lambda folder, suffix: sum(p.stat().st_size for p in folder.glob(f"*.{suffix}"))
    assert size(tmp_path / "webp", "webp") < size(tmp_path / "png", "png")


def test_the_webp_result_is_the_same_twice(chunks, tmp_path):
    merge_mod.merge(FULL, chunks, tmp_path / "a")
    merge_mod.merge(FULL, chunks, tmp_path / "b")
    for path in sorted((tmp_path / "a").iterdir()):
        assert path.read_bytes() == (tmp_path / "b" / path.name).read_bytes()


def test_an_unknown_format_is_an_error(chunks, tmp_path):
    with pytest.raises(ExportError) as error:
        merge_mod.merge(FULL, chunks, tmp_path, "jpeg")
    assert error.value.code == "player_merge.unknown_format"


def test_the_command_line_takes_the_format(chunks, tmp_path):
    plan = tmp_path / "plan.json"
    plan.write_text(json.dumps(FULL), encoding="utf-8")
    lines = []
    code = merge_mod.main(
        ["--plan", str(plan), "--chunks", str(chunks), "--out", str(tmp_path / "o"), "--format", "png"], emit=lines.append
    )
    assert code == 0 and list((tmp_path / "o").glob("*.png")) and not list((tmp_path / "o").glob("*.webp"))


@pytest.mark.parametrize("workers", [1, 2, 4])
def test_the_webp_does_not_depend_on_the_number_of_processes(chunks, tmp_path, workers):
    merge_mod.merge(FULL, chunks, tmp_path / "base", workers=1)
    merge_mod.merge(FULL, chunks, tmp_path / "many", workers=workers)
    names = sorted(p.name for p in (tmp_path / "base").iterdir())
    assert names == sorted(p.name for p in (tmp_path / "many").iterdir())
    assert len([n for n in names if n.endswith(".webp")]) >= 2  # several atlases, so that the pool is used
    for name in names:
        assert (tmp_path / "base" / name).read_bytes() == (tmp_path / "many" / name).read_bytes()


@pytest.mark.parametrize("workers", [1, 3])
def test_an_atlas_that_cannot_be_read_is_an_export_error_with_any_number_of_processes(chunks, tmp_path, workers):
    broken = tmp_path / "chunks"
    shutil.copytree(chunks, broken)
    victim = sorted(broken.rglob("*.png"))[-1]
    victim.write_bytes(b"not a png")
    with pytest.raises(ExportError) as error:
        merge_mod.merge(FULL, broken, tmp_path / "out", workers=workers)
    assert error.value.exit_code == ExitCode.RENDER and error.value.code.startswith("png.")


def test_the_command_line_takes_the_number_of_processes(chunks, tmp_path):
    plan = tmp_path / "plan.json"
    plan.write_text(json.dumps(FULL), encoding="utf-8")
    code = merge_mod.main(
        ["--plan", str(plan), "--chunks", str(chunks), "--out", str(tmp_path / "o"), "--workers", "2"], emit=lambda _: None
    )
    assert code == 0 and list((tmp_path / "o").glob("*.webp"))
