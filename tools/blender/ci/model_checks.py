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

sys.path.insert(0, str(TOOL / "models"))

from sprite_export import model_measure  # noqa: E402
from sprite_export.config import load_config  # noqa: E402
from sprite_export.validation import load_and_validate  # noqa: E402

MARKER_NAMES = ("Withers", "Chest", "Rump", "Nape", "Nose", "Elbow")


def assign_action(rig, action):
    """Assign an action to the armature, picking its slot when Blender did not."""
    rig.animation_data.action = action
    if getattr(rig.animation_data, "action_slot", None) is None and getattr(action, "slots", None):
        rig.animation_data.action_slot = action.slots[0]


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


def pose_points(rig):
    """The head and the tail of every bone, in armature space."""
    return [tuple(point) for bone in rig.pose.bones for point in (bone.head, bone.tail)]


def animation_checks(manifest, config, rig, speeds, layout):
    """Duration, closed loop and, for the gaits of the game, the speed of the
    planted foot of every animation (RF-12, RF-13, RF-15)."""
    quality = config.quality
    scene = bpy.context.scene
    results = []
    for spec in manifest.animations:
        action = bpy.data.actions.get(spec.action)
        if action is None:
            results.append(
                model_measure.CheckResult(f"{spec.name}_action", False, 0, 1, (f"Falta la acción {spec.action}.",))
            )
            continue
        assign_action(rig, action)
        frames = spec.end - spec.start + 1
        results.append(
            model_measure.duration_check(
                spec.name, frames, layout.DURATION_SECONDS[spec.name], 24, quality.duration_tolerance_frames
            )
        )
        scene.frame_set(spec.start)
        first = pose_points(rig)
        scene.frame_set(spec.end + 1)
        results.append(
            model_measure.loop_closed_check(spec.name, first, pose_points(rig), config.in_place_tolerance_tiles)
        )
        if spec.name in speeds:
            results.append(stride_result(spec, quality, rig, speeds[spec.name]))
    return results


def stride_result(spec, quality, rig, target):
    """The speed of each planted foot, sampled eight times per source frame."""
    scene = bpy.context.scene
    legs = {name: [] for name in ("leg_fl", "leg_fr", "leg_bl", "leg_br")}
    steps = 8
    for index in range((spec.end + 1 - spec.start) * steps + 1):
        frame, sub = divmod(index, steps)
        scene.frame_set(spec.start + frame, subframe=sub / steps)
        for name, samples in legs.items():
            foot = rig.pose.bones[name].tail
            samples.append((index / steps / 24, foot.y, foot.z))
    speeds = {}
    for name, samples in legs.items():
        try:
            speeds[name] = model_measure.stance_speed(samples, quality.stance_height_tiles)
        except ValueError as error:
            return model_measure.CheckResult(f"{spec.name}_stride", False, 0, target, (f"{name}: {error}",))
    return model_measure.stride_check(spec.name, speeds, target, quality.stride_speed_tolerance)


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
    rig = bpy.data.objects.get(manifest.armature)
    assert rig is not None, f"Falta el armazón {manifest.armature}."
    idle = bpy.data.actions.get("idle")
    assert idle is not None, "Falta la acción idle."
    assign_action(rig, idle)  # the markers are measured at the first frame of the idle
    bpy.context.scene.frame_set(1)
    bpy.context.view_layer.update()
    objects = collection_objects(manifest.source_name)
    points, low, high, markers = measure(objects)
    stored_hash = model_measure.geometry_hash(points)

    results = model_measure.dog_checks(
        model_measure.dog_measures(markers, low[2]), model_measure.origin_offset(low, high), config
    )
    from border_collie import gait, layout

    rules = TOOL.parents[1] / "assets" / "data" / "controls_rules.json"
    results += animation_checks(manifest, config, rig, gait.controls_speeds(rules), layout)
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
