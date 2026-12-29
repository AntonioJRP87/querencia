"""The review of the player in the CI (spec 010, RF-9, RF-11, RF-12, RF-15)."""
import functools
import importlib.util
import json
import shutil
from pathlib import Path

import numpy as np
import pytest

from conftest import CONFIG_PATH
from fake_renderer import FakeRenderer
from sprite_export import compose, layers as layer_checks, player_index, player_sheets
from sprite_export.config import load_config
from sprite_export.errors import ExitCode, ExportError
from sprite_export.layers import LayerExport
from sprite_export.pipeline import run
from sprite_export.progress import Progress

TOOL = Path(__file__).resolve().parents[1]
CATALOG = TOOL.parents[1] / "assets" / "data" / "player_catalog.json"


def load(name):
    spec = importlib.util.spec_from_file_location(name, TOOL / "ci" / f"{name}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


review = load("player_review")
manifest_mod = load("player_manifest")


@pytest.fixture(scope="module")
def catalog():
    return player_index.load_catalog(CATALOG)


@pytest.fixture(scope="module")
def options():
    return player_sheets.read_options(json.loads(CATALOG.read_text(encoding="utf-8")))


@pytest.fixture(scope="module")
def thresholds():
    return load_config(CONFIG_PATH).quality


# ---- the samples ----------------------------------------------------------


def test_the_samples_are_the_default_look_and_two_drawn_with_the_seed(catalog, options):
    samples = review.sample_looks(catalog, options.default_look)
    assert [s.name for s in samples] == ["reference-0", "reference-1", "reference-2"]
    assert samples[0] == review.Sample("reference-0", "s1", "short", "workwear")
    assert samples == review.sample_looks(catalog, options.default_look)
    assert samples != review.sample_looks(catalog, options.default_look, seed=review.SEED + 1)
    assert all(s.hairstyle in catalog.hairstyles and s.outfit in catalog.outfits for s in samples)


def test_the_three_looks_are_different_and_the_fixed_ones_cover_both_silhouettes(catalog, options):
    samples = review.sample_looks(catalog, options.default_look)
    looks = {(s.silhouette, s.hairstyle, s.outfit) for s in samples}
    assert len(looks) == 3
    assert [(s.silhouette, s.hairstyle, s.outfit) for s in samples[1:]] == [("s1", "braid", "festive"), ("s2", "long", "rain")]


def test_with_only_one_possible_look_the_draw_gives_up_after_its_tries(catalog, options):
    from dataclasses import replace

    tiny = replace(catalog, silhouettes=("s1",), hairstyles=("short",), outfits=("workwear",))
    samples = review.sample_looks(tiny, options.default_look)
    assert [s.name for s in samples] == ["reference-0", "reference-1", "reference-2"]
    assert {(s.silhouette, s.hairstyle, s.outfit) for s in samples} == {("s1", "short", "workwear")}


def test_the_layers_of_a_sample(catalog):
    sample = review.Sample("reference-1", "s2", "bun", "garden")
    assert review.base_models(sample) == [
        ("body", "player-body-s2"),
        ("features", "player-features-s2"),
        ("outfit", "player-outfit-garden-s2"),
        ("hair", "player-hair-bun-s2"),
    ]


# ---- RF-15 with fake layers -----------------------------------------------


@functools.lru_cache(maxsize=None)
def _image(color, box):
    image = np.zeros((64, 64, 4), dtype=np.uint8)
    x0, y0, x1, y1 = box
    image[y0:y1, x0:x1] = (*color, 255)
    image.flags.writeable = False
    return image


class FakeLayer:
    def __init__(self, color, box, animations=("idle",), directions=("s", "ne"), frames=2, depth=1.0):
        self.color, self.box, self.animations = color, box, tuple(animations)
        self.directions, self.frames, self._depth = tuple(directions), frames, depth
        self.canvas = (64, 64)

    def animation_directions(self, animation):
        return self.directions if animation in self.animations else ()

    def frame_count(self, animation, direction=None):
        return self.frames

    def frame(self, animation, direction, index, pass_name="body"):
        if index >= self.frames:
            raise ExportError("exported.missing_frame", "no hay ese fotograma")
        return _image(self.color, self.box)

    def depth(self, animation, direction, index):
        return self._depth


SAMPLE = review.Sample("reference-0", "s1", "short", "workwear")
LOOK = {
    "player-body-s1": FakeLayer((128, 128, 128), (10, 10, 40, 50)),
    "player-features-s1": FakeLayer((20, 20, 20), (20, 12, 30, 16)),
    "player-outfit-workwear-s1": FakeLayer((200, 60, 60), (10, 25, 40, 45)),
    "player-hair-short-s1": FakeLayer((90, 90, 90), (12, 5, 38, 12)),
}


def composed_reference(layers, **kwargs):
    stack = [LayerExport(m, k, layers[m]) for k, m in review.base_models(SAMPLE)]
    image = compose.compose_layers(stack, "idle", "s", 0)
    ref = FakeLayer((0, 0, 0), (0, 0, 0, 0), **kwargs)
    ref.frame = lambda *a, **k: image
    return ref


def test_a_composition_equal_to_the_reference_passes(catalog, thresholds):
    results, notes = review.check_samples(
        LOOK, {"reference-0": composed_reference(LOOK)}, [SAMPLE], catalog, thresholds, set(LOOK), []
    )
    assert [(r.name, r.ok, r.value) for r in results] == [("reference[reference-0]", True, 0.0)]
    assert notes == []


def test_a_composition_that_differs_from_the_reference_fails_with_where(catalog, thresholds):
    other = dict(LOOK, **{"player-outfit-workwear-s1": FakeLayer((20, 200, 60), (10, 25, 40, 45))})
    reference = composed_reference(other)
    results, _ = review.check_samples(LOOK, {"reference-0": reference}, [SAMPLE], catalog, thresholds, set(LOOK), [])
    (result,) = results
    assert not result.ok and result.value > thresholds.reference_mean_max
    assert result.details[0].startswith("idle/s/0:")
    assert len(result.details) <= review.MAX_DETAILS


@pytest.mark.parametrize("hairstyle", ["long", "braid"])
def test_long_hair_and_the_braid_have_their_own_limits(thresholds, hairstyle):
    limits = review.limits_for(review.Sample("reference-9", "s1", hairstyle, "workwear"), thresholds)
    assert limits.reference_mean_max == thresholds.reference_loose_hair_mean_max > thresholds.reference_mean_max
    assert limits.reference_far_max_fraction == thresholds.reference_loose_hair_far_max_fraction
    assert limits.reference_far_level == thresholds.reference_far_level


@pytest.mark.parametrize("hairstyle", ["short", "bob", "buzz"])
def test_the_other_hairstyles_have_the_hair_limits_between_the_two(thresholds, hairstyle):
    limits = review.limits_for(review.Sample("reference-9", "s1", hairstyle, "workwear"), thresholds)
    assert thresholds.reference_mean_max < limits.reference_mean_max == thresholds.reference_hair_mean_max
    assert limits.reference_mean_max < thresholds.reference_loose_hair_mean_max
    assert limits.reference_far_max_fraction == thresholds.reference_hair_far_max_fraction
    assert thresholds.reference_far_max_fraction < limits.reference_far_max_fraction < thresholds.reference_loose_hair_far_max_fraction


def test_an_outfit_alone_keeps_the_general_limits(thresholds):
    assert review.limits_for(review.Sample("reference-outfit-rain-s1", "s1", None, "rain"), thresholds) is thresholds


def test_a_frame_a_layer_lacks_is_a_failure_not_a_crash(catalog, thresholds):
    short = dict(LOOK, **{"player-hair-short-s1": FakeLayer((90, 90, 90), (12, 5, 38, 12), frames=1)})
    reference = composed_reference(LOOK, frames=2)
    results, _ = review.check_samples(short, {"reference-0": reference}, [SAMPLE], catalog, thresholds, set(LOOK), [])
    assert not results[0].ok and "idle/s/1: no hay ese fotograma" in results[0].details


def test_the_animations_the_reference_has_and_the_body_lacks_are_ignored(catalog, thresholds):
    reference = composed_reference(LOOK, animations=("idle", "juggle"), directions=("s", "ne", "up"))
    results, _ = review.check_samples(LOOK, {"reference-0": reference}, [SAMPLE], catalog, thresholds, set(LOOK), [])
    assert results[0].ok


@pytest.mark.parametrize("directions", [("s",), ("ne",), ()])
def test_a_reference_without_s_or_ne_fails(catalog, thresholds, directions):
    reference = composed_reference(LOOK, directions=directions)
    results, _ = review.check_samples(LOOK, {"reference-0": reference}, [SAMPLE], catalog, thresholds, set(LOOK), [])
    assert not results[0].ok
    assert any("falta en el render de referencia" in text for text in results[0].details)


def test_a_reference_without_the_animations_of_the_body_fails(catalog, thresholds):
    reference = composed_reference(LOOK, animations=())
    results, _ = review.check_samples(LOOK, {"reference-0": reference}, [SAMPLE], catalog, thresholds, set(LOOK), [])
    assert not results[0].ok and results[0].value == 0.0


def test_a_reference_with_no_frames_fails_because_nothing_was_measured(catalog, thresholds):
    reference = composed_reference(LOOK, frames=0)
    results, _ = review.check_samples(LOOK, {"reference-0": reference}, [SAMPLE], catalog, thresholds, set(LOOK), [])
    assert not results[0].ok and "no se ha medido ningún fotograma" in results[0].details


def test_a_sample_that_uses_no_changed_layer_is_not_measured(catalog, thresholds):
    results, notes = review.check_samples(
        LOOK, {"reference-0": composed_reference(LOOK)}, [SAMPLE], catalog, thresholds, {"player-tool-hoe"}, []
    )
    assert results == [] and notes == ["reference-0: no usa capas cambiadas; no se mide."]


def test_a_changed_tool_makes_the_samples_that_use_it_be_measured(catalog, thresholds):
    layers = dict(LOOK, **{"player-tool-hoe": FakeLayer((240, 240, 0), (30, 30, 36, 40), animations=("dig",))})
    results, _ = review.check_samples(
        layers, {"reference-0": composed_reference(LOOK)}, [SAMPLE], catalog, thresholds,
        {"player-tool-hoe"}, ["hoe"],
    )
    assert len(results) == 1


def test_a_sample_with_missing_layers_is_a_note(catalog, thresholds):
    partial = {k: v for k, v in LOOK.items() if k != "player-hair-short-s1"}
    results, notes = review.check_samples(
        partial, {"reference-0": composed_reference(LOOK)}, [SAMPLE], catalog, thresholds, set(partial), []
    )
    assert results == [] and "faltan las capas player-hair-short-s1" in notes[0]


def test_a_sample_without_its_reference_fails(catalog, thresholds):
    results, _ = review.check_samples(
        LOOK, {"reference-9": composed_reference(LOOK)}, [SAMPLE], catalog, thresholds, set(LOOK), []
    )
    assert not results[0].ok and "falta el render de referencia reference-0" in results[0].details[0]


def test_without_references_nothing_is_measured(catalog, thresholds):
    results, notes = review.check_samples(LOOK, {}, [SAMPLE], catalog, thresholds, set(LOOK), [])
    assert results == [] and "no hay renders de referencia" in notes[0]


# ---- outfit samples (spec 010f, T7) ----------------------------------------

OUTFIT_SAMPLE = review.Sample("reference-outfit-workwear-s1", "s1", None, "workwear")
OUTFIT_LOOK = {k: v for k, v in LOOK.items() if "hair" not in k}


def outfit_reference(layers, **kwargs):
    stack = [LayerExport(m, k, layers[m]) for k, m in review.base_models(OUTFIT_SAMPLE)]
    image = compose.compose_layers(stack, "idle", "s", 0)
    ref = FakeLayer((0, 0, 0), (0, 0, 0, 0), **kwargs)
    ref.frame = lambda *a, **k: image
    return ref


def test_an_outfit_sample_is_measured_without_hair(catalog, thresholds):
    results, notes = review.check_samples(
        OUTFIT_LOOK, {OUTFIT_SAMPLE.name: outfit_reference(OUTFIT_LOOK)}, [OUTFIT_SAMPLE], catalog, thresholds,
        set(OUTFIT_LOOK), [],
    )
    assert [(r.name, r.ok) for r in results] == [("reference[reference-outfit-workwear-s1]", True)] and notes == []


def test_an_outfit_sample_is_only_measured_in_its_animations(catalog, thresholds):
    body = FakeLayer((128, 128, 128), (10, 10, 40, 50), animations=("idle", "run"))
    layers = dict(OUTFIT_LOOK, **{"player-body-s1": body, "player-outfit-workwear-s1": FakeLayer((200, 60, 60), (10, 25, 40, 45), animations=("idle", "run"))})
    ref = outfit_reference(layers, animations=("idle",))
    results, _ = review.check_samples(layers, {OUTFIT_SAMPLE.name: ref}, [OUTFIT_SAMPLE], catalog, thresholds, set(layers), [])
    assert results[0].ok  # run is not an outfit animation: the reference does not need it


def test_an_outfit_sample_is_skipped_without_a_note_when_it_does_not_apply(catalog, thresholds):
    partial = {k: v for k, v in OUTFIT_LOOK.items() if "outfit" not in k}
    for layers, changed in ((partial, set(partial)), (OUTFIT_LOOK, {"player-tool-hoe"})):
        results, notes = review.check_samples(layers, {OUTFIT_SAMPLE.name: outfit_reference(OUTFIT_LOOK)}, [OUTFIT_SAMPLE], catalog, thresholds, changed, [])
        assert results == [] and notes == []


def test_an_outfit_sample_that_differs_from_its_reference_fails(catalog, thresholds):
    other = dict(OUTFIT_LOOK, **{"player-outfit-workwear-s1": FakeLayer((20, 200, 60), (10, 25, 40, 45))})
    results, _ = review.check_samples(
        OUTFIT_LOOK, {OUTFIT_SAMPLE.name: outfit_reference(other)}, [OUTFIT_SAMPLE], catalog, thresholds, set(OUTFIT_LOOK), []
    )
    assert not results[0].ok


# ---- the command, with real exports ----------------------------------------


def export_layer(base: Path, layer: str, folder: Path, end: int = 4, animation: str = "idle", flat: bool = True):
    """A layer exported with the fake renderer into a flat folder, as the
    merge writes it (512 canvas, idle only)."""
    catalog = player_index.load_catalog(CATALOG)
    data = manifest_mod.build_manifest_data(catalog, layer, [animation])
    data["canvas"] = 512
    data["animations"][0]["end"] = end
    work = base / "work" / f"{layer}-{end}-{flat}"
    (work / "generated").mkdir(parents=True, exist_ok=True)
    for blend in ("player-s1.blend", "player-s2.blend"):
        (work / "generated" / blend).write_bytes(b"b")
    path = work / "m.json"
    path.write_text(json.dumps(data), encoding="utf-8")
    out = folder if not flat else work / "out"
    run(path, load_config(CONFIG_PATH), FakeRenderer(depth=lambda plan: 1.0), out, progress=Progress(lambda s: None))
    if flat:
        folder.mkdir(parents=True, exist_ok=True)
        for item in out.iterdir():
            if not item.name.startswith("."):
                shutil.copy(item, folder / item.name)


def run_review(tmp_path, *args):
    lines = []
    code = review.main(
        ["--catalog", str(CATALOG), "--config", str(CONFIG_PATH), "--out", str(tmp_path / "out"), *args], emit=lines.append
    )
    return code, lines


@pytest.fixture
def layers_dirs(tmp_path):
    changed, base = tmp_path / "changed", tmp_path / "base"
    export_layer(tmp_path, "body-s1", base)
    export_layer(tmp_path, "outfit-workwear-s1", changed)
    return changed, base


def test_the_changed_layers_are_checked_against_the_body_of_the_base(tmp_path, layers_dirs):
    changed, base = layers_dirs
    code, lines = run_review(tmp_path, "--changed", str(changed), "--base", str(base))
    assert code == 0
    assert "CHECK layer_coherence: OK 0 / 0" in lines
    out = tmp_path / "out"
    summary = (out / "summary.md").read_text(encoding="utf-8")
    assert "layer_coherence" in summary and "parcial" in summary and "capa que falta" in summary
    index = json.loads((out / "player_art_index.json").read_text(encoding="utf-8"))
    assert sorted(index["models"]) == ["player-body-s1", "player-outfit-workwear-s1"]
    assert (out / "sheets" / "hairstyles_sheet.png").is_file()
    assert (out / "sheets" / "player-body-s1_sheet.png").is_file()


def test_an_incoherent_layer_fails_but_everything_is_written(tmp_path, layers_dirs):
    changed, base = layers_dirs
    export_layer(tmp_path, "outfit-workwear-s1", changed, end=6)
    code, lines = run_review(tmp_path, "--changed", str(changed), "--base", str(base))
    assert code == int(ExitCode.VALIDATION)
    assert any(line.startswith("CHECK layer_coherence: FAIL") for line in lines)
    assert any("frames" in line for line in lines)
    assert (tmp_path / "out" / "summary.md").is_file() and (tmp_path / "out" / "player_art_index.json").is_file()


def test_a_tool_is_compared_with_the_first_body(tmp_path, layers_dirs):
    changed, base = layers_dirs
    shutil.rmtree(changed)
    export_layer(tmp_path, "tool-hoe", changed, animation="dig")
    code, lines = run_review(tmp_path, "--changed", str(changed), "--base", str(base))
    assert code == 1
    assert any("dig" in line and "animation" in line for line in lines)  # the body has no dig


def test_all_takes_every_layer_as_changed(tmp_path, layers_dirs):
    _, base = layers_dirs
    code, lines = run_review(tmp_path, "--base", str(base), "--all")
    assert code == 0 and "CHECK layer_coherence: OK 0 / 0" in lines


def test_the_references_are_compared_with_the_composition(tmp_path):
    changed = tmp_path / "changed"
    for layer in ("body-s1", "features-s1", "outfit-workwear-s1", "hair-short-s1"):
        export_layer(tmp_path, layer, changed)
    references = tmp_path / "references"
    # a reference with its registry, as the pipeline leaves it: here a body of
    # another silhouette, which does not look like the composition
    export_layer(tmp_path, "body-s2", references / "reference-0", flat=False)
    code, lines = run_review(tmp_path, "--changed", str(changed), "--references", str(references))
    assert code == int(ExitCode.VALIDATION)
    assert any(line.startswith("CHECK reference[reference-0]: FAIL") for line in lines)
    assert not any("reference[reference-1]" in line for line in lines)  # its layers are missing
    summary = (tmp_path / "out" / "summary.md").read_text(encoding="utf-8")
    assert "reference[reference-0]" in summary and "faltan las capas" in summary


def test_the_samples_can_be_printed(tmp_path):
    lines = []
    code = review.main(["--catalog", str(CATALOG), "--print-samples"], emit=lines.append)
    assert code == 0
    printed = json.loads("\n".join(lines))
    assert [s["name"] for s in printed][:3] == ["reference-0", "reference-1", "reference-2"]
    assert "reference-outfit-festive-s2" in [s["name"] for s in printed]


def test_the_command_needs_out_and_a_good_catalog(tmp_path):
    assert review.main(["--catalog", str(CATALOG)], emit=lambda line: None) == int(ExitCode.USAGE)
    assert review.main([], emit=lambda line: None) == int(ExitCode.USAGE)
    lines = []
    code = review.main(["--catalog", str(tmp_path / "none.json"), "--out", str(tmp_path / "o")], emit=lines.append)
    assert code == int(ExitCode.USAGE) and "catalog_unreadable" in lines[0]


def test_the_tool_of_the_animation_is_part_of_the_composition(catalog, thresholds):
    tool = FakeLayer((240, 240, 0), (30, 30, 36, 40), animations=("dig",))
    layers = {name: FakeLayer(l.color, l.box, animations=("idle", "dig")) for name, l in LOOK.items()}
    layers["player-tool-hoe"] = tool
    stack = [LayerExport(m, k, layers[m]) for k, m in review.base_models(SAMPLE) + [("tool", "player-tool-hoe")]]
    with_tool = compose.compose_layers(stack, "dig", "s", 0)
    plain = compose.compose_layers(stack[:-1], "idle", "s", 0)
    reference = FakeLayer((0, 0, 0), (0, 0, 0, 0), animations=("idle", "dig"))
    reference.frame = lambda animation, *a, **k: with_tool if animation == "dig" else plain
    results, _ = review.check_samples(layers, {"reference-0": reference}, [SAMPLE], catalog, thresholds, {"player-tool-hoe"}, ["hoe"])
    assert results[0].ok and results[0].value == 0.0
    without = {k: v for k, v in layers.items() if k != "player-tool-hoe"}
    results, _ = review.check_samples(without, {"reference-0": reference}, [SAMPLE], catalog, thresholds, set(without), [])
    assert not results[0].ok  # the tool is missing from the composition


def test_what_the_body_does_not_have_is_not_asked_of_the_reference(catalog, thresholds):
    """An animation outside the catalog and a direction the body lacks."""
    body = FakeLayer((128, 128, 128), (10, 10, 40, 50), animations=("idle", "juggle"), directions=("s",))
    layers = dict(LOOK, **{"player-body-s1": body})
    reference = composed_reference(layers, directions=("s",))
    results, _ = review.check_samples(layers, {"reference-0": reference}, [SAMPLE], catalog, thresholds, set(layers), [])
    assert results[0].ok and results[0].value == 0.0


def test_the_review_reads_the_flat_output_of_the_merge_as_a_reference(tmp_path):
    from sprite_export.exported import ExportedModel  # noqa: F401  (the same reader the review uses)

    text = (Path(__file__).resolve().parents[1] / "ci" / "player_review.py").read_text(encoding="utf-8")
    assert 'f"player-{sample.name}.json"' in text and "json_name=flat" in text
