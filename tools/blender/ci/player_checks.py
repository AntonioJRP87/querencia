"""Checks of the scene of the player in the CI (spec 010b2; RF-5, RF-6, RF-7,
RF-20, RNF-4).

Run it with Blender, without opening any scene:

    blender -b --factory-startup --python-exit-code 1 \
        --python ci/player_checks.py -- [--blend models/generated/player-s1.blend]

It opens the generated .blend of a silhouette, measures the body from its
markers and prints one line per check ("CHECK <name>: OK|FAIL <value> /
<limit>"). It raises at the end if any failed, so that the job fails.
"""
import argparse
import importlib.util
import sys
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL))

import bpy  # noqa: E402

sys.path.insert(0, str(TOOL / "models"))

from player import layout  # noqa: E402
from sprite_export import model_measure  # noqa: E402
from sprite_export.config import load_config  # noqa: E402


def arguments():
    parser = argparse.ArgumentParser()
    parser.add_argument("--blend", default=str(TOOL / "models" / "generated" / layout.BLEND_NAME))
    return parser.parse_args(sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else [])


def collection_objects(name):
    collection = bpy.data.collections.get(name)
    assert collection is not None, f"Falta la colección {name}."
    return list(collection.all_objects)


def world_points(objects):
    """The vertices of every mesh and the position of every empty, in world space."""
    found = {}
    for obj in objects:
        if obj.type == "MESH":
            found[obj.name] = [tuple(obj.matrix_world @ v.co) for v in obj.data.vertices]
        else:
            found[obj.name] = [tuple(obj.matrix_world.translation)]
    return found


def materials_signature():
    from common import materials

    return {m.name: materials.signature(m) for m in bpy.data.materials if m.node_tree}


def skin_tones(objects):
    """The two tones that every material of the skin mixes (the colour sockets
    of its Mix node), as RGB."""
    tones = []
    for obj in objects:
        if obj.type != "MESH":
            continue
        for material in obj.data.materials:
            mixes = [n for n in material.node_tree.nodes if n.bl_idname == "ShaderNodeMix" and n.blend_type == "MIX"]
            assert mixes, f"El material {material.name} no mezcla dos tonos."
            for index in (6, 7):  # the colour sockets of a Mix node
                tones.append(tuple(mixes[0].inputs[index].default_value)[:3])
    return tones


def rebuilt_hashes():
    """The fingerprints (geometry and materials) of a fresh generation."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    spec = importlib.util.spec_from_file_location("player_build", TOOL / "models" / "player" / "build.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    body = module.build_model(bpy.context.scene)
    return (
        model_measure.geometry_hash(world_points(list(body.all_objects))),
        model_measure.signature_hash(materials_signature()),
    )


def main():
    args = arguments()
    config = load_config(TOOL / "export_config.json")
    bpy.ops.wm.open_mainfile(filepath=args.blend)
    bpy.context.scene.frame_set(1)
    bpy.context.view_layer.update()

    body = collection_objects(layout.BODY_COLLECTION)
    points = world_points(body)
    meshes = [p for obj in body if obj.type == "MESH" for p in points[obj.name]]
    low = tuple(min(p[axis] for p in meshes) for axis in range(3))
    high = tuple(max(p[axis] for p in meshes) for axis in range(3))
    markers = {}
    for name in layout.MARKERS:
        assert name in points, f"Falta el marcador {name}."
        markers[name.lower()] = points[name][0]

    measures = model_measure.player_layer_measures(markers, low[2])
    results = model_measure.player_layer_checks(measures, model_measure.origin_offset(low, high), {}, {}, config)
    results.append(model_measure.grey_check(skin_tones(body), layout.GREY_RANGE_MIN))
    features = [obj.name for obj in collection_objects(layout.FEATURES_COLLECTION)]
    expected = sorted(part.name for part in layout.FEATURE_PARTS)
    results.append(
        model_measure.CheckResult(
            "features", sorted(features) == expected, len(features), len(expected),
            () if sorted(features) == expected else (f"Los rasgos son {sorted(features)} y se esperaba {expected}.",),
        )
    )
    stored = (
        model_measure.geometry_hash(points),
        model_measure.signature_hash(materials_signature()),
    )

    failures = []
    for r in results:
        print(f"CHECK {r.name}: {'OK' if r.ok else 'FAIL'} {r.value:.4g} / {r.limit:.4g}")
        for text in r.details:
            print(f"  {text}")
        if not r.ok:
            failures.append(r.name)
    again = rebuilt_hashes()
    for name, before, after in zip(("same_geometry", "same_materials"), stored, again):
        print(f"CHECK {name}: {'OK' if before == after else 'FAIL'} two generations")
        if before != after:
            failures.append(name)
    if failures:
        raise RuntimeError(f"{len(failures)} comprobaciones del jugador fallidas: {', '.join(failures)}")
    print("CHECK all: OK")


main()
