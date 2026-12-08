"""Checks of a generated model in the CI (spec 007b; RF-1, RF-3, RF-8, RF-9).

Run it with Blender, without opening any scene:

    blender -b --factory-startup --python-exit-code 1 \
        --python ci/model_checks.py -- --model border-collie

It opens the generated .blend of the manifest, measures it from its markers and
prints one line per check ("CHECK <name>: OK|FAIL <value> / <limit>"). It raises
at the end if any failed, so that the job fails.
"""
import argparse
import importlib.util
import sys
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL))

import bpy  # noqa: E402

from sprite_export import model_measure  # noqa: E402
from sprite_export.config import load_config  # noqa: E402
from sprite_export.validation import load_and_validate  # noqa: E402

MARKER_NAMES = ("Withers", "Chest", "Rump", "Nape", "Nose", "Elbow")


def arguments():
    parser = argparse.ArgumentParser()
    parser.add_argument("--model", required=True)
    return parser.parse_args(sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else [])


def collection_objects(collection_name):
    collection = bpy.data.collections.get(collection_name)
    assert collection is not None, f"Falta la colección {collection_name}."
    return list(collection.all_objects)


def world_points(objects):
    """The geometry of the collection in world space, by object name: the
    vertices of every mesh and the position of every empty."""
    found = {}
    for obj in objects:
        if obj.type == "MESH":
            found[obj.name] = [tuple(obj.matrix_world @ v.co) for v in obj.data.vertices]
        else:
            found[obj.name] = [tuple(obj.matrix_world.translation)]
    return found


def measure(objects):
    points = world_points(objects)
    meshes = [p for obj in objects if obj.type == "MESH" for p in points[obj.name]]
    low = tuple(min(p[axis] for p in meshes) for axis in range(3))
    high = tuple(max(p[axis] for p in meshes) for axis in range(3))
    markers = {}
    for name in MARKER_NAMES:
        assert name in points, f"Falta el marcador {name}."
        markers[name.lower()] = points[name][0]
    return points, low, high, markers


def rebuilt_hash(build_script):
    """The geometry hash of a fresh generation of the model."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    spec = importlib.util.spec_from_file_location("model_build", build_script)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    collection = module.build_model(bpy.context.scene)
    bpy.context.view_layer.update()  # a new object has no world matrix until then
    return model_measure.geometry_hash(world_points(list(collection.all_objects)))


def main():
    args = arguments()
    config = load_config(TOOL / "export_config.json")
    manifest, report = load_and_validate(TOOL / "models" / f"{args.model}.json", config)
    assert manifest is not None, "; ".join(e.message for e in report.errors)
    bpy.ops.wm.open_mainfile(filepath=str(manifest.blend))
    objects = collection_objects(manifest.source_name)
    points, low, high, markers = measure(objects)
    stored_hash = model_measure.geometry_hash(points)

    results = model_measure.dog_checks(
        model_measure.dog_measures(markers, low[2]), model_measure.origin_offset(low, high), config
    )
    failures = []
    for r in results:
        print(f"CHECK {r.name}: {'OK' if r.ok else 'FAIL'} {r.value:.4g} / {r.limit:.4g}")
        for text in r.details:
            print(f"  {text}")
        if not r.ok:
            failures.append(r.name)

    build_script = TOOL / "models" / args.model.replace("-", "_") / "build.py"
    same = rebuilt_hash(build_script) == stored_hash
    print(f"CHECK same_geometry: {'OK' if same else 'FAIL'} two generations")
    if not same:
        failures.append("same_geometry")
    if failures:
        raise RuntimeError(f"{len(failures)} comprobaciones del modelo fallidas: {', '.join(failures)}")
    print("CHECK all: OK")


main()
