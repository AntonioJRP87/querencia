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


def measure(objects, marker_names):
    points = world_points(objects)
    meshes = [p for obj in objects if obj.type == "MESH" for p in points[obj.name]]
    low = tuple(min(p[axis] for p in meshes) for axis in range(3))
    high = tuple(max(p[axis] for p in meshes) for axis in range(3))
    markers = {}
    for name in marker_names:
        assert name in points, f"Falta el marcador {name}."
        markers[name.lower()] = points[name][0]
    return points, low, high, markers


def pose_points(rig):
    """The head and the tail of every bone, in armature space."""
    return [tuple(point) for bone in rig.pose.bones for point in (bone.head, bone.tail)]


DOG_LEGS = ("leg_fl", "leg_fr", "leg_bl", "leg_br")


def animation_checks(manifest, config, rig, speeds, layout, legs=DOG_LEGS):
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
            results.append(stride_result(spec, quality, rig, speeds[spec.name], legs))
    return results


def stride_result(spec, quality, rig, target, leg_names=DOG_LEGS):
    """The speed of each planted foot, sampled eight times per source frame over two loops."""
    scene = bpy.context.scene
    legs = {name: [] for name in leg_names}
    steps = 8
    length = spec.end + 1 - spec.start
    # Two loops: with one step cycle per loop a foot is planted from the start and
    # no planting is whole. The loop is closed, so the second one repeats the first.
    for index in range(2 * length * steps + 1):
        frame, sub = divmod(index, steps)
        scene.frame_set(spec.start + frame % length, subframe=sub / steps)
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


def fur_signature(objects):
    """The hair of every part: seed, strands, children and length."""
    found = {}
    for obj in objects:
        for system in getattr(obj, "particle_systems", []):
            settings = system.settings
            found[obj.name] = [
                system.seed, settings.count, settings.rendered_child_count, settings.hair_length,
                *settings.object_align_factor,
            ]
    return found


def materials_signature():
    """Every material as plain data (nodes, values and links)."""
    from common import materials

    return {m.name: materials.signature(m) for m in bpy.data.materials if m.node_tree}


def fur_seeds_check(objects, layout):
    """Every part of layout.FUR has its hair, with the fixed seed and count."""
    found = fur_signature(objects)
    bad = []
    for spec in getattr(layout, "FUR", []):
        row = found.get(spec.part)
        if row is None or row[0] != spec.seed or row[1] != spec.count:
            bad.append(spec.part)
    details = (f"Pelo sin la semilla o el número fijados: {', '.join(bad)}.",) if bad else ()
    return model_measure.CheckResult("fur_seeds", not bad, len(bad), 0, details)


def plumage_check(layout, config):
    """The hue of every material of the plumage (both tones of the coat mix) is
    within the tolerance of the base hue (RF-7). Only for a model that defines
    the colour of its plumage."""
    base = getattr(layout, "PLUMAGE", None)
    if base is None:
        return None
    colors = []
    for part in layout.PARTS:
        if part.color != base:
            continue
        material = bpy.data.materials.get(part.name + "_mat")
        assert material is not None, f"Falta el material de {part.name}."
        mixes = [n for n in material.node_tree.nodes if n.bl_idname == "ShaderNodeMix" and n.blend_type == "MIX"]
        assert mixes, f"El material de {part.name} no mezcla dos tonos."
        for index in (6, 7):  # the colour sockets of a Mix node
            colors.append(tuple(mixes[0].inputs[index].default_value)[:3])
    return model_measure.plumage_hue_check(colors, base, config)


def rebuilt_signatures(build_script):
    """The fingerprints (geometry, hair, materials) of a fresh generation."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    spec = importlib.util.spec_from_file_location("model_build", build_script)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    collection = module.build_model(bpy.context.scene)
    bpy.context.view_layer.update()  # a new object has no world matrix until then
    objects = list(collection.all_objects)
    return (
        model_measure.geometry_hash(world_points(objects)),
        model_measure.signature_hash(fur_signature(objects)),
        model_measure.signature_hash(materials_signature()),
    )


def load_profile(model):
    """The pure numbers and the optional gait of a model: models/<package>/."""
    package = model.replace("-", "_")
    layout = importlib.import_module(f"{package}.layout")
    try:
        gait = importlib.import_module(f"{package}.gait")
    except ModuleNotFoundError:
        gait = None
    return layout, gait


def implied_speed_line(model):
    """For a model without a speed in the rules (the hen) its walk implies one:
    it is recorded, never checked (spec 007b, T16)."""
    try:
        motion = importlib.import_module(f"{model.replace('-', '_')}.motion")
    except ModuleNotFoundError:
        return None
    implied = getattr(motion, "implied_walk_speed", None)
    return None if implied is None else f"INFO walk_implied_speed: {implied():.4g} tiles/s (sin comprobar)"


def main():
    args = arguments()
    config = load_config(TOOL / "export_config.json")
    manifest, report = load_and_validate(TOOL / "models" / f"{args.model}.json", config)
    assert manifest is not None, "; ".join(e.message for e in report.errors)
    layout, gait = load_profile(args.model)
    bpy.ops.wm.open_mainfile(filepath=str(manifest.blend))
    # A manifest without an armature is measured as it is; one that names it needs it.
    rig = bpy.data.objects.get(manifest.armature) if manifest.armature else None
    if rig is not None:
        idle = bpy.data.actions.get("idle")
        assert idle is not None, "Falta la acción idle."
        assign_action(rig, idle)  # the markers are measured at the first frame of the idle
    bpy.context.scene.frame_set(1)
    bpy.context.view_layer.update()
    objects = collection_objects(manifest.source_name)
    points, low, high, markers = measure(objects, layout.MARKERS)
    stored = (
        model_measure.geometry_hash(points),
        model_measure.signature_hash(fur_signature(objects)),
        model_measure.signature_hash(materials_signature()),
    )

    results = model_measure.shape_checks(manifest.model_type, markers, low, high, config)
    results.append(fur_seeds_check(objects, layout))
    if (hue := plumage_check(layout, config)) is not None:
        results.append(hue)
    if rig is None and manifest.armature:
        results.append(
            model_measure.CheckResult("rig", False, 0, 1, (f"Falta el armazón {manifest.armature} en el .blend.",))
        )
    elif rig is None:
        print("CHECK rig: SKIP el manifiesto no declara armazón")
    else:
        rules = TOOL.parents[1] / "assets" / "data" / "controls_rules.json"
        speeds = gait.controls_speeds(rules) if gait is not None else {}
        legs = getattr(gait, "LEGS", DOG_LEGS)  # the feet the gait of the model plants
        results += animation_checks(manifest, config, rig, speeds, layout, legs)
        if gait is None and (line := implied_speed_line(args.model)):
            print(line)
    failures = []
    for r in results:
        print(f"CHECK {r.name}: {'OK' if r.ok else 'FAIL'} {r.value:.4g} / {r.limit:.4g}")
        for text in r.details:
            print(f"  {text}")
        if not r.ok:
            failures.append(r.name)

    build_script = TOOL / "models" / args.model.replace("-", "_") / "build.py"
    again = rebuilt_signatures(build_script)
    for name, before, after in zip(("same_geometry", "same_fur", "same_materials"), stored, again):
        print(f"CHECK {name}: {'OK' if before == after else 'FAIL'} two generations")
        if before != after:
            failures.append(name)
    if failures:
        raise RuntimeError(f"{len(failures)} comprobaciones del modelo fallidas: {', '.join(failures)}")
    print("CHECK all: OK")


main()
