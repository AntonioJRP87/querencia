"""The index of the art of the player (spec 010, RF-3)."""
import copy
import json
from pathlib import Path

import pytest

from sprite_export import player_index
from sprite_export.errors import ExitCode, ExportError

ROOT = Path(__file__).resolve().parents[3]
CATALOG = ROOT / "assets" / "data" / "player_catalog.json"
SAMPLE = ROOT / "test" / "fixtures" / "player" / "player_art_index.json"


@pytest.fixture
def catalog_data():
    return json.loads(CATALOG.read_text(encoding="utf-8"))


@pytest.fixture
def catalog(catalog_data):
    found, report = player_index.parse_catalog(catalog_data)
    assert report == [], report
    return found


def document(model, animations, directions=player_index.FACINGS):
    """The JSON of an exported layer: ``animations`` is {name: frames}."""
    return {
        "model": model,
        "animations": [
            {
                "name": name,
                "directions": {d: [{"name": f"{name}_{i:03d}"} for i in range(frames)] for d in directions},
            }
            for name, frames in animations.items()
        ],
    }


def full_documents(catalog):
    """The documents of every layer of the catalog, right."""
    return {
        layer.model: document(layer.model, {a.name: a.frames for a in layer.animations})
        for layer in player_index.required_layers(catalog)
    }


def write_documents(folder: Path, documents):
    for model, doc in documents.items():
        target = folder / model
        target.mkdir(parents=True, exist_ok=True)
        (target / f"{model}.json").write_text(json.dumps(doc), encoding="utf-8")


# ---- the catalog ---------------------------------------------------------


def test_the_real_catalog_is_right(catalog):
    assert catalog.fps == 12
    assert len(catalog.animations) == 18


def test_the_catalog_needs_52_layers(catalog):
    layers = player_index.required_layers(catalog)
    kinds = [layer.kind for layer in layers]
    assert len(layers) == 2 + 2 + 2 * 12 + 2 * 8 + 8
    assert kinds.count("body") == 2
    assert kinds.count("features") == 2
    assert kinds.count("outfit") == 24
    assert kinds.count("hair") == 16
    assert kinds.count("tool") == 8
    assert layers[0].model == "player-body-s1"
    assert "player-outfit-garden-s2" in [layer.model for layer in layers]
    assert "player-tool-hoe" in [layer.model for layer in layers]


def test_a_tool_has_only_the_animations_that_use_it(catalog):
    by_model = {layer.model: layer for layer in player_index.required_layers(catalog)}
    assert [a.name for a in by_model["player-tool-hoe"].animations] == ["dig"]
    assert len(by_model["player-body-s1"].animations) == 18


def test_frames_are_the_seconds_times_fps_rounded(catalog):
    walk_tired = next(a for a in catalog.animations if a.name == "walk-tired")
    run = next(a for a in catalog.animations if a.name == "run")
    assert (walk_tired.frames, run.frames) == (16, 8)


def test_half_a_frame_goes_up():
    assert player_index.round_half_up(7.5) == 8
    assert player_index.round_half_up(7.49) == 7


@pytest.mark.parametrize(
    "mutate, expected",
    [
        (lambda d: d.pop("fps"), "fps"),
        (lambda d: d.update(fps=0), "fps"),
        (lambda d: d.update(fps=True), "fps"),
        (lambda d: d.update(silhouettes=["s1"]), "silhouettes"),
        (lambda d: d.update(silhouettes="s1"), "silhouettes"),
        (lambda d: d["silhouettes"].__setitem__(1, "s1"), "silhouettes[1]"),
        (lambda d: d["silhouettes"].__setitem__(1, ""), "silhouettes[1]"),
        (lambda d: d["hairstyles"].pop(), "hairstyles"),
        (lambda d: d["outfits"].pop(), "outfits"),
        (lambda d: d["tools"].pop(), "tools"),
        (lambda d: d.pop("animations"), "animations"),
        (lambda d: d["animations"].pop(), "animations"),
        (lambda d: d["animations"].append(dict(d["animations"][0])), "animations"),
        (lambda d: d["animations"][0].update(id="fly"), "animations[0].id"),
        (lambda d: d["animations"][0].update(id=4), "animations[0].id"),
        (lambda d: d["animations"][0].update(seconds=0), "animations[0].seconds"),
        (lambda d: d["animations"][0].update(seconds="1"), "animations[0].seconds"),
        (lambda d: d["animations"][0].update(seconds=1.04), "animations[0].seconds"),
        (lambda d: d["animations"][5].update(seconds=2), "animations[5].seconds"),
        (lambda d: d["animations"][5].update(seconds=0.5), "animations[5].seconds"),
        (lambda d: d["animations"][0].update(loop="yes"), "animations[0].loop"),
        (lambda d: d["animations"][0].update(tools=["axe"]), "animations[0].tools[0]"),
        (lambda d: d["animations"][0].update(tools="hoe"), "animations[0].tools"),
        (lambda d: d["animations"].__setitem__(0, 3), "animations[0]"),
    ],
)
def test_a_wrong_catalog_says_where(catalog_data, mutate, expected):
    mutate(catalog_data)
    found, report = player_index.parse_catalog(catalog_data)
    assert found is None
    assert any(expected in line for line in report), report


def test_a_catalog_that_is_not_an_object_is_wrong():
    found, report = player_index.parse_catalog([])
    assert found is None
    assert report == ["catálogo: debe ser un objeto JSON"]


def test_the_catalog_file_must_exist_and_be_json(tmp_path):
    with pytest.raises(ExportError) as lacking:
        player_index.load_catalog(tmp_path / "no.json")
    assert lacking.value.code == "player_index.catalog_unreadable"
    broken = tmp_path / "broken.json"
    broken.write_text("{", encoding="utf-8")
    with pytest.raises(ExportError) as invalid:
        player_index.load_catalog(broken)
    assert invalid.value.code == "player_index.catalog_unreadable"


def test_a_wrong_catalog_file_raises_with_every_problem(tmp_path, catalog_data):
    catalog_data["fps"] = 0
    catalog_data["silhouettes"] = ["s1"]
    path = tmp_path / "catalog.json"
    path.write_text(json.dumps(catalog_data), encoding="utf-8")
    with pytest.raises(ExportError) as error:
        player_index.load_catalog(path)
    assert error.value.code == "player_index.catalog_invalid"
    assert "fps" in error.value.message and "silhouettes" in error.value.message


def test_the_real_catalog_file_loads():
    assert player_index.load_catalog(CATALOG).fps == 12


# ---- the layers found ----------------------------------------------------


def test_the_layers_are_found_in_a_folder_tree(tmp_path, catalog):
    docs = full_documents(catalog)
    write_documents(tmp_path, {k: docs[k] for k in list(docs)[:3]})
    (tmp_path / "notes.json").write_text(json.dumps({"hello": 1}), encoding="utf-8")
    (tmp_path / "list.json").write_text("[]", encoding="utf-8")
    (tmp_path / "registry.json").write_text(json.dumps({"model": "x", "animations": 3}), encoding="utf-8")
    (tmp_path / "broken.json").write_text("{", encoding="utf-8")
    found = player_index.collect_documents(tmp_path)
    assert sorted(found) == sorted(list(docs)[:3])


def test_a_model_in_two_folders_is_an_error(tmp_path):
    doc = document("player-tool-hoe", {"dig": 12})
    write_documents(tmp_path / "a", {"player-tool-hoe": doc})
    write_documents(tmp_path / "b", {"player-tool-hoe": doc})
    with pytest.raises(ExportError) as error:
        player_index.collect_documents(tmp_path)
    assert error.value.code == "player_index.duplicate_model"


def test_a_missing_folder_is_an_error(tmp_path):
    with pytest.raises(ExportError) as error:
        player_index.collect_documents(tmp_path / "none")
    assert error.value.code == "player_index.folder_missing"
    assert error.value.exit_code == ExitCode.USAGE


# ---- the index -----------------------------------------------------------


def test_a_full_export_makes_a_complete_index(catalog):
    result = player_index.build_index(full_documents(catalog), catalog)
    assert result.complete
    assert result.problems == []
    assert result.index["fps"] == 12
    assert len(result.index["models"]) == 52
    body = result.index["models"]["player-body-s1"]
    assert list(body["run"]) == list(player_index.FACINGS)
    assert body["run"]["s"] == 8
    assert list(result.index["models"]["player-tool-hoe"]) == ["dig"]


def test_the_index_follows_the_order_of_the_catalog(catalog):
    docs = full_documents(catalog)
    shuffled = dict(reversed(list(docs.items())))
    result = player_index.build_index(shuffled, catalog)
    assert list(result.index["models"]) == [layer.model for layer in player_index.required_layers(catalog)]
    assert list(result.index["models"]["player-body-s1"]) == [a.name for a in catalog.animations]


def test_what_is_missing_is_said_and_the_index_is_still_made(catalog):
    docs = full_documents(catalog)
    del docs["player-hair-bun-s2"]
    del docs["player-tool-hoe"]
    docs["player-body-s1"]["animations"] = [a for a in docs["player-body-s1"]["animations"] if a["name"] != "sleep"]
    del docs["player-body-s2"]["animations"][0]["directions"]["se"]
    result = player_index.build_index(docs, catalog)
    assert not result.complete
    assert len(result.index["models"]) == 50
    assert "player-hair-bun-s2" not in result.index["models"]
    assert "sleep" not in result.index["models"]["player-body-s1"]
    assert "se" not in result.index["models"]["player-body-s2"]["idle"]
    assert "falta la capa player-hair-bun-s2" in result.problems
    assert "falta la capa player-tool-hoe" in result.problems
    assert "player-body-s1: falta la animación sleep" in result.problems
    assert "player-body-s2: falta idle en la dirección se" in result.problems


def test_a_wrong_number_of_frames_is_said_and_kept(catalog):
    docs = full_documents(catalog)
    docs["player-body-s1"]["animations"][2]["directions"]["w"].pop()
    result = player_index.build_index(docs, catalog)
    assert not result.complete
    assert result.index["models"]["player-body-s1"]["run"]["w"] == 7
    assert result.problems == ["player-body-s1: run en w tiene 7 fotogramas y el catálogo dice 8"]


def test_a_direction_with_no_frames_counts_as_missing(catalog):
    docs = full_documents(catalog)
    docs["player-body-s1"]["animations"][0]["directions"]["s"] = []
    result = player_index.build_index(docs, catalog)
    assert "player-body-s1: falta idle en la dirección s" in result.problems
    assert "s" not in result.index["models"]["player-body-s1"]["idle"]


def test_an_animation_the_catalog_does_not_use_is_a_warning(catalog):
    docs = full_documents(catalog)
    docs["player-tool-hoe"] = document("player-tool-hoe", {"dig": 12, "sleep": 24})
    result = player_index.build_index(docs, catalog)
    assert result.complete
    assert result.warnings == ["player-tool-hoe: la animación sleep no la usa esta capa en el catálogo"]
    assert "sleep" not in result.index["models"]["player-tool-hoe"]


def test_a_model_that_is_not_in_the_catalog_is_a_warning(catalog):
    docs = full_documents(catalog)
    docs["player-hat-red"] = document("player-hat-red", {"idle": 12})
    result = player_index.build_index(docs, catalog)
    assert result.complete
    assert result.warnings == ["player-hat-red: no es una capa del catálogo y no entra en el índice"]
    assert "player-hat-red" not in result.index["models"]


def test_an_unknown_direction_is_a_warning(catalog):
    docs = full_documents(catalog)
    docs["player-tool-hoe"]["animations"][0]["directions"]["up"] = [{"name": "x"}]
    result = player_index.build_index(docs, catalog)
    assert result.complete
    assert result.warnings == ["player-tool-hoe: la dirección up de dig no existe"]


def test_the_summary_says_what_is_missing(catalog):
    docs = full_documents(catalog)
    del docs["player-tool-hoe"]
    text = player_index.summary(player_index.build_index(docs, catalog))
    assert "parcial" in text and "51" in text and "falta la capa player-tool-hoe" in text
    full = player_index.summary(player_index.build_index(full_documents(catalog), catalog))
    assert "completo" in full and "52" in full


def test_dumps_is_stable_and_ends_with_a_new_line(catalog):
    result = player_index.build_index(full_documents(catalog), catalog)
    text = player_index.dumps(result.index)
    assert text.endswith("\n")
    assert json.loads(text) == result.index
    assert text == player_index.dumps(copy.deepcopy(result.index))


def test_the_sample_of_the_game_is_what_the_tool_writes(catalog):
    """The Dart reader (test/design_data) reads this same file."""
    result = player_index.build_index(full_documents(catalog), catalog)
    assert SAMPLE.read_text(encoding="utf-8") == player_index.dumps(result.index)


# ---- the command ---------------------------------------------------------


def run(tmp_path, catalog, *extra, drop=()):
    docs = full_documents(catalog)
    for model in drop:
        del docs[model]
    exports = tmp_path / "exports"
    write_documents(exports, docs)
    out = tmp_path / "out" / "player_art_index.json"
    lines = []
    code = player_index.main(
        ["--exports", str(exports), "--catalog", str(CATALOG), "--out", str(out), *extra],
        emit=lines.append,
    )
    return code, out, lines


def test_the_command_writes_a_complete_index(tmp_path, catalog):
    code, out, lines = run(tmp_path, catalog)
    assert code == 0
    assert json.loads(out.read_text(encoding="utf-8"))["fps"] == 12
    assert any("completo" in line for line in lines)


def test_the_command_writes_a_partial_index_with_a_warning(tmp_path, catalog):
    code, out, lines = run(tmp_path, catalog, drop=["player-tool-hoe"])
    assert code == 0
    assert out.is_file()
    assert any("falta la capa player-tool-hoe" in line for line in lines)


def test_strict_makes_a_partial_index_an_error(tmp_path, catalog):
    code, out, lines = run(tmp_path, catalog, "--strict", drop=["player-tool-hoe"])
    assert code == int(ExitCode.VALIDATION)
    assert out.is_file()


def test_the_command_reports_an_error_of_the_tool(tmp_path):
    lines = []
    code = player_index.main(
        ["--exports", str(tmp_path / "none"), "--catalog", str(CATALOG), "--out", str(tmp_path / "i.json")],
        emit=lines.append,
    )
    assert code == int(ExitCode.USAGE)
    assert any("player_index.folder_missing" in line or "carpeta" in line for line in lines)


def test_the_command_with_no_arguments_is_a_usage_error():
    assert player_index.main([], emit=lambda line: None) == int(ExitCode.USAGE)


def test_the_command_prints_with_print_by_default(tmp_path, catalog, capsys):
    exports = tmp_path / "exports"
    write_documents(exports, full_documents(catalog))
    code = player_index.main(["--exports", str(exports), "--catalog", str(CATALOG), "--out", str(tmp_path / "i.json")])
    assert code == 0
    assert "completo" in capsys.readouterr().out
