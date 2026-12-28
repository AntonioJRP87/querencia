"""The reference renders of the player in the CI (spec 010, RF-15; spec 010b2, T6).

    python ci/player_reference.py plan --catalog assets/data/player_catalog.json \
        --config tools/blender/export_config.json [--layers a,b] [--animations x,y] --out plan.json
    python ci/player_reference.py manifest --catalog assets/data/player_catalog.json \
        --sample reference-0 --animations idle,walk --out manifest.json

The review compares the layers composed by depth with the player rendered in one
piece. A reference is that piece: the collections of a look (body, features,
outfit and hairstyle, in greys like the layers) in one collection, rendered in
two directions (s and ne, the ones the review measures) and in every animation of
the body; the tool of an animation shows only while that animation plays (the
scene script ``player_reference_scene.py`` does it).

``plan`` lists the samples of the review (``player_review.py --print-samples``)
that can be built with the layers asked for (the pilot has only some) and splits
each in chunks of animations that fit a job, in the same shape as the plan of the
layers so that ``player_merge.py`` joins the chunks: the model of a sample is
``player-<sample>`` and its folder in the merged output is flat. A sample that
cannot be built is a note, not a failure. ``manifest`` writes the manifest of a
chunk.
"""
import argparse
import dataclasses
import fnmatch
import json
import sys
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL))
sys.path.insert(0, str(Path(__file__).resolve().parent))

import player_manifest  # noqa: E402
import player_plan  # noqa: E402
import player_review  # noqa: E402
from sprite_export import player_index, player_sheets  # noqa: E402
from sprite_export.errors import ExitCode, ExportError  # noqa: E402

ONLY_DIRECTIONS = player_sheets.GIF_DIRECTIONS  # s and ne: where the review measures
COLLECTION = "Reference"
# A reference render (the whole figure with its hair, its outfit and the hidden tools) costs more than a
# layer: 5 s in the fastest ones, 14-17 s in others (spec 010g, T7: reference-0 rendered at 16-17 s and went
# over the 60 minutes of the job twice). The plan counts 20 s (the slowest measured, 17.6 s, plus a margin).
REFERENCE_SECONDS_PER_RENDER = 20
TOOL_VISIBLE = "tool_visible"


def model_of(sample_name: str) -> str:
    return f"player-{sample_name}"


def blend_of(sample: player_review.Sample) -> str:
    return player_manifest.BLEND.format(silhouette=sample.silhouette)


def reference_blend_of(sample: player_review.Sample) -> str:
    """The generated scene of the reference, next to the one of the layers."""
    return f"generated/player-{sample.name}.blend"


def reference_manifest(catalog: player_index.Catalog, sample: player_review.Sample, animations) -> dict:
    """The manifest (a dict) of a chunk of the reference of ``sample``."""
    specs = {a.name: a for a in catalog.animations}
    chosen = []
    for name in animations:
        if name not in specs:
            raise ExportError(
                "player_reference.unknown_animation", f"{name} no es una animación del catálogo.", animation=name
            )
        chosen.append(specs[name])
    if not chosen:
        raise ExportError("player_reference.no_animations", "Un trozo necesita al menos una animación.")
    return {
        "model": model_of(sample.name),
        "type": "player",
        "blend": reference_blend_of(sample),
        "source": {"collection": COLLECTION},
        "armature": player_manifest.ARMATURE,
        "front": "-Y",
        "directions": 8,
        "only_directions": list(ONLY_DIRECTIONS),
        "origin_check": False,  # a whole look: its box is off-centre by its clothes
        "canvas": player_manifest.CANVAS,
        "shadow": False,
        "atlas_group": "clip",
        "animations": [player_manifest._animation(item) for item in chosen],
    }


def scene_arguments(sample: player_review.Sample, tool_animations: dict[str, str]) -> str:
    """The arguments of the Blender script that builds the scene of the sample."""
    collections = [player_index.collection_name(model) for _, model in player_review.base_models(sample)]
    parts = [
        "--blend", f"models/{blend_of(sample)}",
        "--out", f"models/{reference_blend_of(sample)}",
        "--collections", ",".join(collections),
    ]
    # One ``--tool <collection>=<animations>`` per tool: each shows only in the animations that use it.
    for tool in sorted(set(tool_animations.values())):
        shown = [name for name, used in tool_animations.items() if used == tool]
        parts += ["--tool", f"{player_index.collection_name(f'player-tool-{tool}')}={','.join(shown)}"]
    return " ".join(parts)


def _matches(model: str, patterns) -> bool:
    return patterns is None or any(fnmatch.fnmatchcase(player_index.layer_id(model), p) for p in patterns)


def planned_layers(path) -> set[str]:
    """The short ids of the layers in a plan of ``player_plan.py``."""
    data = json.loads(Path(path).read_text(encoding="utf-8"))
    return {item["layer"] for matrix in data.get("matrices", {}).values() for item in matrix.get("include", [])}


def build_plan(catalog, default_look, config, patterns=None, animations=None, planned=None) -> dict:
    """The plan of the references: the samples that can be built and their chunks.
    With ``planned`` (the layers this run exports) a sample is built only if all
    its layers are among them: a reference is compared with the layers of the
    same run, and none is rendered when no layer is."""
    notes: list[str] = []
    include = []
    built = []
    minutes = 0.0
    for sample in player_review.all_samples(catalog, default_look):
        wanted = [model for _, model in player_review.base_models(sample)]
        missing = [
            m for m in wanted if not _matches(m, patterns) or (planned is not None and player_index.layer_id(m) not in planned)
        ]
        if missing and sample.optional:
            continue
        if missing:
            notes.append(f"{sample.name}: no se renderiza, faltan las capas {', '.join(player_index.layer_id(m) for m in missing)}")
            continue
        body = next(l for l in player_index.required_layers(catalog) if l.model == wanted[0])
        specs = [
            a
            for a in body.animations
            if (animations is None or a.name in animations)
            and (not sample.optional or a.name in player_review.OUTFIT_ANIMATIONS)
        ]
        tool_animations: dict[str, str] = {}
        usable = []
        for spec in specs:
            tool = spec.tools[0] if spec.tools else None
            if tool is not None and (
                not _matches(f"player-tool-{tool}", patterns) or (planned is not None and f"tool-{tool}" not in planned)
            ):
                notes.append(f"{sample.name}: {spec.name} no se renderiza, falta la herramienta {tool}")
                continue
            if tool is not None:
                tool_animations[spec.name] = tool
            usable.append(spec)
        if not usable:
            notes.append(f"{sample.name}: no se renderiza, ninguna animación cabe")
            continue
        layer = player_index.RequiredLayer("body", wanted[0], tuple(usable))
        chunks = player_plan.split_layer(layer, config, notes, directions=len(ONLY_DIRECTIONS))
        arguments = scene_arguments(sample, tool_animations)
        built.append(sample.name)
        for number, chunk in enumerate(chunks, start=1):
            cost = sum(player_plan.animation_minutes(a, len(ONLY_DIRECTIONS), config) for a in chunk)
            minutes += cost + config.setup_minutes
            include.append(
                {
                    "layer": sample.name,
                    "sample": sample.name,
                    "model": model_of(sample.name),
                    "kind": "reference",
                    "chunk": number,
                    "chunks": len(chunks),
                    "animations": ",".join(a.name for a in chunk),
                    "name": f"{sample.name}-{number}",
                    "scene_args": arguments,
                    "minutes": cost,
                }
            )
    return {
        "samples": built,
        "matrices": {"reference": {"include": include}} if include else {},
        "jobs": len(include),
        "estimated_minutes": minutes,
        "empty": not include,
        "warnings": notes,
    }


def main(argv=None, *, emit=print) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    sub = parser.add_subparsers(dest="command", required=True)
    plan = sub.add_parser("plan")
    plan.add_argument("--catalog", required=True)
    plan.add_argument("--config", required=True)
    plan.add_argument("--layers")
    plan.add_argument("--animations")
    plan.add_argument("--layer-plan", help="the plan of the layers of this run (player_plan.py --out)")
    plan.add_argument("--out", required=True)
    manifest = sub.add_parser("manifest")
    manifest.add_argument("--catalog", required=True)
    manifest.add_argument("--sample", required=True)
    manifest.add_argument("--animations", required=True)
    manifest.add_argument("--out", required=True)
    try:
        args = parser.parse_args(argv)
    except SystemExit:
        return int(ExitCode.USAGE)
    try:
        catalog = player_index.load_catalog(args.catalog)
        data = json.loads(Path(args.catalog).read_text(encoding="utf-8"))
        default = player_sheets.read_options(data).default_look
        if args.command == "plan":
            config = player_plan.load_plan_config(args.config)
            config = dataclasses.replace(
                config, seconds_per_render=max(config.seconds_per_render, REFERENCE_SECONDS_PER_RENDER)
            )
            planned = planned_layers(args.layer_plan) if args.layer_plan else None
            result = build_plan(
                catalog, default, config, player_plan._split(args.layers), player_plan._split(args.animations), planned
            )
            Path(args.out).parent.mkdir(parents=True, exist_ok=True)
            Path(args.out).write_text(json.dumps(result, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
            for warning in result["warnings"]:
                emit(f"aviso: {warning}")
            emit(
                f"Referencias: {len(result['samples'])} aspecto(s) ({', '.join(result['samples']) or 'ninguno'}), "
                f"{result['jobs']} trabajos, ≈ {result['estimated_minutes'] / 60:.1f} h de ejecutor"
            )
        else:
            samples = {s.name: s for s in player_review.all_samples(catalog, default)}
            if args.sample not in samples:
                raise ExportError(
                    "player_reference.unknown_sample", f"{args.sample} no es un aspecto de referencia.", sample=args.sample
                )
            names = [item.strip() for item in args.animations.split(",") if item.strip()]
            manifest_data = reference_manifest(catalog, samples[args.sample], names)
            Path(args.out).parent.mkdir(parents=True, exist_ok=True)
            Path(args.out).write_text(json.dumps(manifest_data, indent=2) + "\n", encoding="utf-8")
            emit(f"Manifiesto de {manifest_data['model']}: {', '.join(names)} → {args.out}")
    except ExportError as error:
        emit(f"{error.code}: {error.format()}")
        return int(error.exit_code)
    return int(ExitCode.OK)


if __name__ == "__main__":  # pragma: no cover
    sys.exit(main())
