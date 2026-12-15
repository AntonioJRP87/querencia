"""The manifest of a layer of the player and a chunk of its animations (spec
010, RF-5, RF-11), for the export jobs of the CI.

    python ci/player_manifest.py --catalog assets/data/player_catalog.json \
        --layer outfit-garden-s1 --animations idle,walk --out manifest.json

There is one ``.blend`` per silhouette (``generated/player-s1.blend``; a tool,
which has no silhouette, is in the first one). Every layer is a collection of
it (``Body``, ``Features``, ``Outfit_<id>``, ``Hair_<id>``, ``Tool_<id>``) and
all share the rig ``PlayerRig``. Conventions (the Blender scene follows them):

- the layers other than the body hold out the collection ``Body``: what the
  body hides is not in their frames;
- only the box that holds the layer is rendered (a border render), and every
  frame records its depth, and the atlases are packed per clip;
- there is no shadow pass (the game draws it);
- the source rate is 24 fps: an animation lasts ``seconds x 24`` frames of the
  action (``1`` to that). One that plays once has its last pose on the last
  frame and the exporter spreads its frames from the first to the last, so that
  the game gets ``seconds x fps`` frames, as the catalog says.
"""
import argparse
import json
import sys
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL))

from sprite_export import player_index  # noqa: E402
from sprite_export.errors import ExitCode, ExportError  # noqa: E402

SOURCE_FPS = 24
BLEND = "generated/player-{silhouette}.blend"
ARMATURE = "PlayerRig"
CANVAS = 1024
_VARIANT = ("outfit", "hair", "tool")
_SILHOUETTE = ("body", "features", "outfit", "hair")


def build_manifest_data(catalog: player_index.Catalog, layer_name: str, animations) -> dict:
    """The manifest (a dict) of a layer for the chunk ``animations`` (names)."""
    layer = player_index.find_layer(catalog, layer_name)
    if layer is None:
        raise ExportError(
            "player_manifest.unknown_layer", f"{layer_name} no es una capa del catálogo.", layer=layer_name
        )
    if not animations:
        raise ExportError("player_manifest.no_animations", "Un trozo necesita al menos una animación.")
    by_name = {spec.name: spec for spec in layer.animations}
    chosen = []
    for name in animations:
        if name not in by_name:
            raise ExportError(
                "player_manifest.unknown_animation",
                f"La capa {layer.model} no tiene la animación {name} en el catálogo.",
                layer=layer.model,
                animation=name,
            )
        if name in [spec.name for spec in chosen]:
            raise ExportError(
                "player_manifest.repeated_animation", f"La animación {name} está repetida.", animation=name
            )
        chosen.append(by_name[name])

    short = player_index.layer_id(layer.model)
    parts = short.split("-")
    spec: dict = {"kind": layer.kind}
    if layer.kind in _VARIANT:
        spec["variant"] = "-".join(parts[1:-1]) if layer.kind != "tool" else "-".join(parts[1:])
    if layer.kind in _SILHOUETTE:
        spec["silhouette"] = parts[-1]
    silhouette = spec.get("silhouette", catalog.silhouettes[0])
    data = {
        "model": layer.model,
        "type": "player",
        "blend": BLEND.format(silhouette=silhouette),
        "source": {"collection": player_index.collection_name(layer.model)},
        "armature": ARMATURE,
        "front": "-Y",
        "directions": 8,
        "canvas": CANVAS,
        "shadow": False,
        "depth": True,
        "render_box": True,
        "atlas_group": "clip",
        "layer": spec,
        "animations": [_animation(item) for item in chosen],
    }
    if layer.kind != "body":
        data["holdout"] = [player_index.collection_name(f"player-body-{silhouette}")]
    return data


def _animation(spec: player_index.AnimationSpec) -> dict:
    end = round(spec.seconds * SOURCE_FPS)
    return {"name": spec.name, "action": spec.name, "start": 1, "end": end, "loop": spec.loop}


def main(argv=None, *, emit=print) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--catalog", required=True)
    parser.add_argument("--layer", required=True, help="short id, such as outfit-garden-s1")
    parser.add_argument("--animations", required=True, help="the chunk, separated by commas")
    parser.add_argument("--out", required=True, help="the manifest file to write")
    try:
        args = parser.parse_args(argv)
    except SystemExit:
        return int(ExitCode.USAGE)
    try:
        catalog = player_index.load_catalog(args.catalog)
        names = [item.strip() for item in args.animations.split(",") if item.strip()]
        data = build_manifest_data(catalog, args.layer, names)
    except ExportError as error:
        emit(f"{error.code}: {error.format()}")
        return int(error.exit_code)
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    emit(f"Manifiesto de {data['model']}: {', '.join(names)} → {out}")
    return int(ExitCode.OK)


if __name__ == "__main__":  # pragma: no cover
    sys.exit(main())
