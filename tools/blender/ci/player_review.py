"""The review of the player in the CI (spec 010, RF-9, RF-11, RF-12, RF-15).

    python ci/player_review.py --catalog assets/data/player_catalog.json \
        --changed <merged layers> --base assets/player [--all] \
        [--references <folder with reference-0, reference-1, reference-2>] \
        --out <folder for the review> [--print-samples]

The layers are read from ``--changed`` (what the CI has just exported and
merged) and, for the rest, from ``--base``. It checks:

- the coherence between layers (RF-9) of the layers that changed;
- the composition against the reference render (RF-15) of the samples that use
  some changed layer. The samples are the default look and two looks drawn with
  a fixed seed (``--print-samples`` lists them for the job that renders the
  references); each is exported apart in ``<references>/<name>``;

and it writes the sheets and GIF (RF-12), the index of the art and a summary in
Markdown, even when a check fails. It prints one line per check
(``CHECK <name>: OK|FAIL <value> / <limit>``) and exits with 1 if one fails.
``--all`` takes every layer as changed.
"""
import argparse
import json
import random
import sys
from dataclasses import dataclass, replace
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL))

from sprite_export import compose, layers as layer_checks, player_index, player_sheets, reference  # noqa: E402
from sprite_export.config import load_config  # noqa: E402
from sprite_export.errors import ExitCode, ExportError  # noqa: E402
from sprite_export.exported import ExportedModel  # noqa: E402
from sprite_export.png_io import write_png  # noqa: E402
from sprite_export.quality import CheckResult  # noqa: E402

SEED = 2010
SAMPLE_COUNT = 3
MAX_DRAWS = 50  # tries to draw a look that differs from the earlier ones
MAX_DETAILS = 5
# Hair is thousands of strands with the denoiser: rendered alone or with the body it is not the same
# noise (010g, T7: in the hair pixels the mean difference is 9/255, in the outfit 0,6), so every look
# with hair has its own limits (``quality.reference_hair_*``, measured on the 18 animations with a 20 %
# margin). Long hair and the braid hang inside the volume of a thick outfit (the collar of the coat hides
# them in the one-piece render, and the layer of the hair only holds out the body), so they have
# still wider ones (``quality.reference_loose_hair_*``).
LOOSE_HAIRSTYLES = ("long", "braid")


@dataclass(frozen=True)
class Sample:
    """A look measured against its reference render. The skin and the hair
    colour do not matter: the comparison is neutral."""

    name: str
    silhouette: str
    hairstyle: str | None
    outfit: str

    @property
    def optional(self) -> bool:
        """An outfit sample (no hair, no tool): it is measured only when its
        layers are among those exported and it is left out without a note."""
        return self.hairstyle is None


def sample_looks(catalog: player_index.Catalog, default: player_sheets.Look, seed: int = SEED) -> list[Sample]:
    """The default look and two looks drawn with ``seed``."""
    found = [Sample("reference-0", default.silhouette, default.hairstyle, default.outfit)]
    drawn = random.Random(seed)
    for number in range(1, SAMPLE_COUNT):
        # A look that repeats an earlier one is drawn again: two equal references would measure
        # the same thing twice.
        for _ in range(MAX_DRAWS):
            sample = Sample(
                f"reference-{number}",
                drawn.choice(catalog.silhouettes),
                drawn.choice(catalog.hairstyles),
                drawn.choice(catalog.outfits),
            )
            if all((sample.silhouette, sample.hairstyle, sample.outfit) != (o.silhouette, o.hairstyle, o.outfit) for o in found):
                break
        found.append(sample)
    return found


OUTFIT_ANIMATIONS = ("idle", "walk", "sleep", "celebrate")  # the ones an outfit sample is measured in


def outfit_samples(catalog: player_index.Catalog) -> list[Sample]:
    """One sample per outfit and silhouette: body, features and that outfit
    (spec 010f, T7)."""
    return [
        Sample(f"reference-outfit-{outfit}-{silhouette}", silhouette, None, outfit)
        for outfit in catalog.outfits
        for silhouette in catalog.silhouettes
    ]


def all_samples(catalog: player_index.Catalog, default: player_sheets.Look) -> list[Sample]:
    """The looks of the review and the outfit samples."""
    return sample_looks(catalog, default) + outfit_samples(catalog)


def base_models(sample: Sample) -> list[tuple[str, str]]:
    """(kind, model) of the layers of a sample that are always drawn."""
    s = sample.silhouette
    models = [
        ("body", f"player-body-{s}"),
        ("features", f"player-features-{s}"),
        ("outfit", f"player-outfit-{sample.outfit}-{s}"),
    ]
    if sample.hairstyle is not None:
        models.append(("hair", f"player-hair-{sample.hairstyle}-{s}"))
    return models


def load_layers(catalog, changed_dir, base_dir):
    """The exported layers found (by model) and the models that come from
    ``changed_dir``."""
    layers, changed = {}, set()
    for layer in player_index.required_layers(catalog):
        for folder, is_changed in ((changed_dir, True), (base_dir, False)):
            if folder is not None and (Path(folder) / f"{layer.model}.json").is_file():
                layers[layer.model] = ExportedModel(folder, json_name=f"{layer.model}.json")
                if is_changed:
                    changed.add(layer.model)
                break
    return layers, changed


def check_coherence(layers, changed, catalog) -> CheckResult:
    """RF-9 between the changed layers and the body of their silhouette (the
    tools, the first one)."""
    first = catalog.silhouettes[0]
    found = []
    for silhouette in catalog.silhouettes:
        body = f"player-body-{silhouette}"
        members = [layer_checks.LayerExport(body, "body", layers[body])] if body in layers else []
        for layer in player_index.required_layers(catalog):
            if layer.model == body or layer.model not in changed or layer.model not in layers:
                continue
            belongs = silhouette == first if layer.kind == "tool" else layer.model.endswith(f"-{silhouette}")
            if belongs and layer.kind != "body":
                members.append(layer_checks.LayerExport(layer.model, layer.kind, layers[layer.model]))
        found += layer_checks.check_layers(members)
    return CheckResult(
        layer_checks.CHECK_NAME, not found, len(found), 0, tuple(item.describe() for item in found)
    )


def check_samples(layers, references, samples, catalog, thresholds, changed, tools):
    """RF-15 for every sample that uses a changed layer. Returns the checks
    and the notes of what was not measured."""
    results, notes = [], []
    if not references:
        return results, ["RF-15: no hay renders de referencia; no se mide la composición."]
    for sample in samples:
        wanted = base_models(sample)
        missing = [model for _, model in wanted if model not in layers]
        used = {model for _, model in wanted} | {f"player-tool-{t}" for t in tools}
        if sample.optional and (missing or not used & changed):
            continue
        if not used & changed:
            notes.append(f"{sample.name}: no usa capas cambiadas; no se mide.")
        elif missing:
            notes.append(f"{sample.name}: faltan las capas {', '.join(missing)}; no se mide.")
        elif sample.name not in references:
            results.append(
                CheckResult(f"reference[{sample.name}]", False, 0.0, thresholds.reference_mean_max,
                            (f"falta el render de referencia {sample.name}",))
            )
        else:
            results.append(_measure(sample, wanted, layers, references[sample.name], catalog, thresholds))
    return results, notes


def limits_for(sample: Sample, thresholds):
    """The thresholds of RF-15 for a sample: the loose-hair ones with long hair or a braid, the hair
    ones with any other hairstyle and the general ones for an outfit alone."""
    if sample.hairstyle is None:
        return thresholds
    loose = sample.hairstyle in LOOSE_HAIRSTYLES
    return replace(
        thresholds,
        reference_mean_max=thresholds.reference_loose_hair_mean_max if loose else thresholds.reference_hair_mean_max,
        reference_far_max_fraction=(
            thresholds.reference_loose_hair_far_max_fraction if loose else thresholds.reference_hair_far_max_fraction
        ),
    )


def _measure(sample, wanted, layers, ref, catalog, thresholds) -> CheckResult:
    thresholds = limits_for(sample, thresholds)
    worst, details, ok = 0.0, [], True
    tool_of = {spec.name: (spec.tools[0] if spec.tools else None) for spec in catalog.animations}
    body = layers[wanted[0][1]]
    measured = 0
    # Every animation of the body, in s and ne, must be in the reference: a
    # broken or cut reference must not let the comparison pass.
    for animation in body.animations:
        if animation not in tool_of or (sample.optional and animation not in OUTFIT_ANIMATIONS):
            continue
        members = list(wanted)
        if tool_of[animation] is not None and f"player-tool-{tool_of[animation]}" in layers:
            members.append(("tool", f"player-tool-{tool_of[animation]}"))
        stack = [layer_checks.LayerExport(model, kind, layers[model]) for kind, model in members]
        for direction in player_sheets.GIF_DIRECTIONS:
            if direction not in body.animation_directions(animation):
                continue
            if direction not in ref.animation_directions(animation):
                ok = False
                details.append(f"{animation}/{direction}: falta en el render de referencia")
                continue
            for index in range(ref.frame_count(animation, direction)):
                where = f"{animation}/{direction}/{index}"
                try:
                    composed = compose.compose_layers(stack, animation, direction, index)
                    result = reference.compare(composed, ref.frame(animation, direction, index), thresholds)
                except ExportError as error:
                    ok = False
                    details.append(f"{where}: {error.message}")
                    continue
                measured += 1
                worst = max(worst, result.value)
                if not result.ok:
                    ok = False
                    details += [f"{where}: {text}" for text in result.details]
    if measured == 0 and ok:
        ok = False
        details.append("no se ha medido ningún fotograma")
    return CheckResult(f"reference[{sample.name}]", ok, worst, thresholds.reference_mean_max, tuple(details[:MAX_DETAILS]))


def documents_of(layers) -> dict:
    return {
        model: json.loads((layer.out / f"{model}.json").read_text(encoding="utf-8")) for model, layer in layers.items()
    }


def summary(results, notes, index_text, files) -> str:
    lines = ["## Revisión del jugador", "", "| Comprobación | Estado | Valor | Límite |", "|---|---|---|---|"]
    for r in results:
        lines.append(f"| {r.name} | {'OK' if r.ok else 'FAIL'} | {r.value:.4g} | {r.limit:.4g} |")
    failures = [r for r in results if not r.ok]
    if failures:
        lines += ["", "### Fallos", ""]
        for r in failures:
            lines += [f"- **{r.name}**: {text}" for text in r.details]
    if notes:
        lines += ["", "### Notas", ""] + [f"- {note}" for note in notes]
    lines += ["", "### Índice del arte", "", "```", index_text, "```", "", "### Archivos", ""]
    lines += [f"- {name}" for name in files]
    return "\n".join(lines) + "\n"


def review(args, emit) -> int:
    catalog = player_index.load_catalog(args.catalog)
    catalog_data = json.loads(Path(args.catalog).read_text(encoding="utf-8"))
    options = player_sheets.read_options(catalog_data)
    config = load_config(Path(args.config))
    samples = all_samples(catalog, options.default_look)
    if args.print_samples:
        emit(json.dumps([s.__dict__ for s in samples], indent=2))
        return int(ExitCode.OK)
    layers, changed = load_layers(catalog, args.changed, args.base)
    if args.all:
        changed = set(layers)
    references = {}
    if args.references and Path(args.references).is_dir():
        for sample in samples:
            root = Path(args.references)
            flat = f"player-{sample.name}.json"  # the output of player_merge.py
            if (root / flat).is_file():
                references[sample.name] = ExportedModel(root, json_name=flat)
            elif (root / sample.name).is_dir():
                references[sample.name] = ExportedModel(root / sample.name)
    tools = [spec.tools[0] for spec in catalog.animations if spec.tools]
    results = [check_coherence(layers, changed, catalog)]
    sample_results, notes = check_samples(layers, references, samples, catalog, config.quality, changed, tools)
    results += sample_results

    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    shown = player_sheets.review(layers, catalog, options)
    files = [path.name for path in player_sheets.write_review(shown, out / "sheets")]
    notes += [f"capa que falta: {text}" for text in shown.missing]
    built = player_index.build_index(documents_of(layers), catalog)
    (out / player_index.INDEX_NAME).write_text(player_index.dumps(built.index), encoding="utf-8")
    files.append(player_index.INDEX_NAME)
    notes += [f"índice: {problem}" for problem in built.problems] + [f"índice: aviso: {w}" for w in built.warnings]
    for r in results:
        emit(f"CHECK {r.name}: {'OK' if r.ok else 'FAIL'} {r.value:.4g} / {r.limit:.4g}")
        for text in r.details:
            emit(f"  {text}")
    (out / "summary.md").write_text(summary(results, notes, player_index.summary(built), files), encoding="utf-8")
    return int(ExitCode.OK) if all(r.ok for r in results) else int(ExitCode.VALIDATION)


def main(argv=None, *, emit=print) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--catalog", required=True)
    parser.add_argument("--config", default=str(TOOL / "export_config.json"))
    parser.add_argument("--changed", help="folder with the layers just exported and merged")
    parser.add_argument("--base", help="folder with the rest of the layers (assets/player)")
    parser.add_argument("--all", action="store_true", help="take every layer as changed")
    parser.add_argument("--references", help="folder with reference-0, reference-1 and reference-2")
    parser.add_argument("--out", help="folder for the sheets, the GIF, the index and the summary")
    parser.add_argument("--print-samples", action="store_true", help="list the looks of the references and stop")
    try:
        args = parser.parse_args(argv)
    except SystemExit:
        return int(ExitCode.USAGE)
    if not args.print_samples and not args.out:
        emit("Indica --out.")
        return int(ExitCode.USAGE)
    try:
        return review(args, emit)
    except ExportError as error:
        emit(f"{error.code}: {error.format()}")
        return int(error.exit_code)


if __name__ == "__main__":  # pragma: no cover
    sys.exit(main())
