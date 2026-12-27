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
import json
import sys
from types import SimpleNamespace
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL))

import bpy  # noqa: E402

sys.path.insert(0, str(TOOL / "models"))

from common import posing  # noqa: E402
from player import gait, layers, layout, poses  # noqa: E402
from player.hair import hairstyle  # noqa: E402
from player.outfits import cloth  # noqa: E402
from player.tools import tool  # noqa: E402
from sprite_export import model_measure  # noqa: E402
from sprite_export.config import load_config  # noqa: E402


def arguments():
    parser = argparse.ArgumentParser()
    parser.add_argument("--silhouette", default=layout.SILHOUETTE, choices=sorted(layout.SILHOUETTES))
    parser.add_argument("--blend", help="default: the generated .blend of the silhouette")
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else [])
    if args.blend is None:
        args.blend = str(TOOL / "models" / "generated" / layout.blend_name(args.silhouette))
    return args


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


SILHOUETTE = layout.SILHOUETTE  # the one this run checks (main sets it)


def layer_collections():
    """The layers of the silhouette: the outfits, the hairstyles and the tools (the tools of the second silhouette are only for its references)."""
    names = [layout.BODY_COLLECTION, layout.FEATURES_COLLECTION]
    names += [cloth.collection_name(outfit_id) for outfit_id in layout.OUTFIT_MODULES]
    names += [hairstyle.collection_name(hair_id) for hair_id in layout.HAIR_MODULES]
    names += [tool.collection_name(tool_id) for tool_id in layout.TOOL_MODULES]
    return tuple(names)


def layer_points():
    """The geometry of every layer, in world space, by object name."""
    found = {}
    for name in layer_collections():
        found.update(world_points(collection_objects(name)))
    return found


def fur_signature():
    """The hair of every part: seed, strands, children and length."""
    found = {}
    for obj in bpy.data.objects:
        for system in getattr(obj, "particle_systems", []):
            settings = system.settings
            found[obj.name] = [
                system.seed, settings.count, settings.rendered_child_count, settings.hair_length,
                *settings.object_align_factor,
            ]
    return found


def fingerprints():
    """The fingerprints (geometry, hair and materials) of the open scene."""
    return (
        model_measure.geometry_hash(layer_points()),
        model_measure.signature_hash(fur_signature()),
        model_measure.signature_hash(materials_signature()),
    )


def rebuilt_hashes():
    """The fingerprints of a fresh generation."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    spec = importlib.util.spec_from_file_location("player_build", TOOL / "models" / "player" / "build.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    module.build_model(bpy.context.scene, SILHOUETTE)
    return fingerprints()


def layers_check():
    """Every layer of the pilot has its collection with objects, and the hair
    has its strands."""
    names = layer_collections()
    missing = [n for n in names if bpy.data.collections.get(n) is None or not bpy.data.collections[n].all_objects]
    strands = sum(system.settings.count for obj in bpy.data.objects for system in obj.particle_systems)
    expected = sum(spec.count for hair_id in layout.HAIR_MODULES for spec in layout.hair_of(hair_id, SILHOUETTE).fur)
    ok = not missing and strands == expected
    details = ()
    if not ok:
        details = (f"Faltan o están vacías las colecciones {missing}; hebras {strands} de {expected}.",)
    return model_measure.CheckResult("layers", ok, len(names) - len(missing), len(names), details)


def outfits_check():
    """Every outfit has its collection with exactly the pieces that ``layout``
    gives for this silhouette (the same names in both silhouettes)."""
    wrong = []
    for outfit_id in layout.OUTFIT_MODULES:
        outfit = layout.outfit_of(outfit_id, SILHOUETTE).in_scene()
        found = sorted(obj.name for obj in collection_objects(outfit.collection))
        expected = sorted(part.name for part in outfit.parts)
        if found != expected:
            wrong.append(f"{outfit.collection}: {found} y se esperaba {expected}.")
    total = len(layout.OUTFIT_MODULES)
    return model_measure.CheckResult("outfits", not wrong, total - len(wrong), total, tuple(wrong))


def pose_points(rig):
    """The head and the tail of every bone, in armature space."""
    return [tuple(point) for bone in rig.pose.bones for point in (bone.head, bone.tail)]


def stride_result(spec, quality, rig, target):
    """The speed of each planted foot, sampled eight times per source frame
    over two loops: with one step cycle per loop a foot is planted from the
    start and no planting is whole in a single loop."""
    scene = bpy.context.scene
    legs = {name: [] for name in gait.LEGS}
    steps = 8
    length = spec.end + 1 - spec.start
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


def animation_checks(config, rig):
    """Duration, closed loop (the loops) and the speed of the planted foot (the
    gaits of the game) of every animation of the layout (RF-5, RF-20)."""
    quality = config.quality
    scene = bpy.context.scene
    rules = json.loads((TOOL.parents[1] / "assets" / "data" / "controls_rules.json").read_text(encoding="utf-8"))
    speeds = model_measure.player_stride_targets(rules)
    results = []
    for name, (start, end) in layout.ANIMATION_FRAMES.items():
        spec = SimpleNamespace(name=name, start=start, end=end)
        action = bpy.data.actions.get(name)
        if action is None:
            results.append(model_measure.CheckResult(f"{name}_action", False, 0, 1, (f"Falta la acción {name}.",)))
            continue
        posing.assign_action(rig, action)
        results.append(
            model_measure.duration_check(
                name, end + 1 - start, layout.DURATION_SECONDS[name], 24,
                quality.duration_tolerance_frames,
            )
        )
        if layout.LOOPS[name]:
            scene.frame_set(start)
            first = pose_points(rig)
            scene.frame_set(end + 1)
            results.append(
                model_measure.loop_closed_check(name, first, pose_points(rig), config.in_place_tolerance_tiles)
            )
        else:  # it plays once: it ends where it started, at rest
            scene.frame_set(start)
            first = pose_points(rig)
            scene.frame_set(end)
            results.append(
                model_measure.loop_closed_check(name, first, pose_points(rig), config.in_place_tolerance_tiles)
            )
        if name in speeds:
            results.append(stride_result(spec, quality, rig, speeds[name]))
    return results


FLOOR_TOLERANCE = 0.02  # tiles a bone may go under the ground
LIMB_BONES = ("leg_l", "leg_r", "arm_l", "arm_r", "hand_l", "hand_r")
LYING_BACK_DOWN = 0.9  # the back of the body bone points down this much when lying (cosine)


def floor_checks(rig):
    """No leg or arm goes through the ground in any animation but the sleep
    (RF-5): the lowest point of every bone, sampled over the whole animation,
    is not under the ground. The sleep must lie on its back."""
    scene = bpy.context.scene
    results = []
    for name in layout.ANIMATION_FRAMES:
        action = bpy.data.actions.get(name)
        if action is None:
            continue  # animation_checks reports it
        posing.assign_action(rig, action)
        start, end = layout.ANIMATION_FRAMES[name]
        lowest, back, limbs, root = 1e9, 0.0, 1e9, 1e9
        for frame in range(start, end + 1):
            scene.frame_set(frame)
            lowest = min(lowest, *(point[2] for point in pose_points(rig)))
            back = min(back, rig.pose.bones["body"].matrix.to_3x3().col[1][2])
            root = min(root, rig.pose.bones["root"].head[2])
            limbs = min(limbs, *(point[2] for bone in LIMB_BONES for point in (rig.pose.bones[bone].head, rig.pose.bones[bone].tail)))
        if name == "sleep":
            ok = -back >= LYING_BACK_DOWN
            results.append(
                model_measure.CheckResult(
                    "sleep_on_its_back", ok, -back, LYING_BACK_DOWN,
                    () if ok else ("El cuerpo no queda tumbado boca arriba (revisar el signo de LIE).",),
                )
            )
            # Lying down the root rises so that the body rests on the ground, and no limb goes under it.
            ok = root >= poses.LYING_LIFT - FLOOR_TOLERANCE and limbs >= -FLOOR_TOLERANCE
            results.append(
                model_measure.CheckResult(
                    "sleep_above_ground", ok, min(root - poses.LYING_LIFT, limbs), -FLOOR_TOLERANCE,
                    () if ok else (f"Tumbado, la raíz está a {root:.3f} tiles (se esperaba {poses.LYING_LIFT}) y el punto más bajo de los miembros a {limbs:.3f}.",),
                )
            )
        else:
            ok = lowest >= -FLOOR_TOLERANCE
            results.append(
                model_measure.CheckResult(
                    f"{name}_above_ground", ok, lowest, -FLOOR_TOLERANCE,
                    () if ok else (f"Un hueso de {name} baja a {lowest:.3f} tiles bajo el suelo.",),
                )
            )
    return results


HAIR_SLEEP_TOLERANCE = 0.10  # tiles the hair may hang under the body when lying: the head rests on its own hair (measured up to 0,079 with the AABB of the pieces)
FLOOR_SAMPLE_STEP = 4  # frames between two samples of the cloth over the floor


def outfit_checks(config, rig):
    """For every outfit: it covers the torso and the hips, the figure keeps its
    height with it on, and no piece goes under the ground in any animation but
    the sleep (spec 010f, T5)."""
    from mathutils import Vector

    scene = bpy.context.scene
    scene.frame_set(1)
    bpy.context.view_layer.update()
    body = world_points(collection_objects(layout.BODY_COLLECTION))
    meshes = [p for obj in collection_objects(layout.BODY_COLLECTION) if obj.type == "MESH" for p in body[obj.name]]
    body_box = model_measure.box_of(meshes)
    torso, pelvis = model_measure.box_of(body["Torso"]), model_measure.box_of(body["Pelvis"])
    results, objects = [], {}
    for outfit_id in layout.OUTFIT_MODULES:
        collection = cloth.collection_name(outfit_id)
        objects[outfit_id] = [obj for obj in collection_objects(collection) if obj.type == "MESH"]
        boxes = [model_measure.box_of(p) for p in world_points(objects[outfit_id]).values()]
        results.append(model_measure.outfit_coverage_check(f"outfit_{outfit_id}", torso, pelvis, boxes))
        results.append(model_measure.outfit_height_check(f"outfit_{outfit_id}", body_box, boxes, config))
    lowest = {outfit_id: 1e9 for outfit_id in objects}
    body_meshes = [obj for obj in collection_objects(layout.BODY_COLLECTION) if obj.type == "MESH"]
    body_lowest = 1e9
    for name, (start, end) in layout.ANIMATION_FRAMES.items():
        action = bpy.data.actions.get(name)
        if action is None or name == "sleep":
            continue  # animation_checks reports a missing one; the sleep lies down
        posing.assign_action(rig, action)
        for frame in sorted({*range(start, end + 1, FLOOR_SAMPLE_STEP), end}):
            scene.frame_set(frame)
            graph = bpy.context.evaluated_depsgraph_get()
            def lowest_of(obj):
                evaluated = obj.evaluated_get(graph)
                return min((evaluated.matrix_world @ Vector(c)).z for c in evaluated.bound_box)

            body_lowest = min([body_lowest] + [lowest_of(obj) for obj in body_meshes])
            for outfit_id, meshes_of in objects.items():
                lowest[outfit_id] = min([lowest[outfit_id]] + [lowest_of(obj) for obj in meshes_of])
    for outfit_id, value in lowest.items():
        results.append(model_measure.outfit_floor_check(f"outfit_{outfit_id}", value, FLOOR_TOLERANCE, body_lowest))
    return results


GRIP_TOLERANCE = 0.03  # tiles the centre of a tool may move in the frame of the right hand


def tool_checks(rig):
    """Every tool stays in the right hand in the animations that use it (spec 010g, T4): the
    centre of the box of its pieces, in the frame of the bone ``hand_r``, does not move more than
    ``GRIP_TOLERANCE`` over the animation."""
    from mathutils import Vector

    catalog = layers.load()
    scene = bpy.context.scene
    results = []
    for tool_id in layout.TOOL_MODULES:
        objects = [obj for obj in collection_objects(tool.collection_name(tool_id)) if obj.type == "MESH"]
        worst, sampled = 0.0, 0
        for animation in catalog.animations:
            action = bpy.data.actions.get(animation.name)
            if tool_id not in animation.tools or action is None or animation.name not in layout.ANIMATION_FRAMES:
                continue  # animation_checks reports a missing action
            posing.assign_action(rig, action)
            start, end = layout.ANIMATION_FRAMES[animation.name]
            first = None
            for frame in sorted({*range(start, end + 1, FLOOR_SAMPLE_STEP), end}):
                scene.frame_set(frame)
                graph = bpy.context.evaluated_depsgraph_get()
                inverse = (rig.matrix_world @ rig.pose.bones["hand_r"].matrix).inverted()
                points = []
                for obj in objects:
                    evaluated = obj.evaluated_get(graph)
                    points += [inverse @ (evaluated.matrix_world @ Vector(c)) for c in evaluated.bound_box]
                centre = sum(points, Vector()) / len(points)
                first = centre if first is None else first
                worst = max(worst, (centre - first).length)
                sampled += 1
        ok = sampled > 0 and worst <= GRIP_TOLERANCE
        details = () if ok else (f"La herramienta {tool_id} se mueve {worst:.3f} tiles respecto a la mano ({sampled} fotogramas medidos).",)
        results.append(model_measure.CheckResult(f"tool_{tool_id.replace('-', '_')}_grip", ok, worst, GRIP_TOLERANCE, details))
    return results


HAIR_ANIMATIONS = ("idle", "walk", "sleep", "celebrate")  # the ones that lean, turn and lay the head


def hair_checks(config, rig):
    """The hairstyles of the silhouette (spec 010g, T5): each one fits the skull (crown, nape and
    face free), keeps the figure under 2,25 tiles, its head pieces do not sink into the shoulders
    when the head leans, and nothing goes through the floor when lying down."""
    from mathutils import Matrix, Vector

    scene = bpy.context.scene
    scene.frame_set(1)
    bpy.context.view_layer.update()
    skull = model_measure.box_of(world_points([bpy.data.objects["Head"]])["Head"])
    results, placed = [], {}
    for hair_id in layout.HAIR_MODULES:
        hair = layout.hair_of(hair_id, SILHOUETTE).in_scene()
        placed[hair_id] = hair
        objects = [bpy.data.objects[part.name] for part in hair.parts]
        boxes = [model_measure.box_of(points) for points in world_points(objects).values()]
        results.append(model_measure.hair_fit_check(f"hair_{hair_id}", skull, boxes))
        results.append(model_measure.hair_height_check(f"hair_{hair_id}", boxes, max(spec.length for spec in hair.fur)))
    dips = {hair_id: 0.0 for hair_id in placed}
    lowest = {hair_id: 1e9 for hair_id in placed}
    body_lowest, torso = 1e9, bpy.data.objects["Torso"]
    body_meshes = [obj for obj in collection_objects(layout.BODY_COLLECTION) if obj.type == "MESH"]
    for name in HAIR_ANIMATIONS:
        action = bpy.data.actions.get(name)
        if action is None or name not in layout.ANIMATION_FRAMES:
            continue  # animation_checks reports a missing one
        posing.assign_action(rig, action)
        start, end = layout.ANIMATION_FRAMES[name]
        for frame in sorted({*range(start, end + 1, FLOOR_SAMPLE_STEP), end}):
            scene.frame_set(frame)
            graph = bpy.context.evaluated_depsgraph_get()
            inverse = (rig.matrix_world @ rig.pose.bones["body"].matrix).inverted()

            def corners(obj, matrix):
                evaluated = obj.evaluated_get(graph)
                return [matrix @ (evaluated.matrix_world @ Vector(c)) for c in evaluated.bound_box]

            top = max(point.z for point in corners(torso, inverse))
            if name == "sleep":
                body_lowest = min([body_lowest] + [p.z for obj in body_meshes for p in corners(obj, Matrix.Identity(4))])
            for hair_id, hair in placed.items():
                for part_name in hair.bones.get("head", ()):
                    dips[hair_id] = max(dips[hair_id], top - min(p.z for p in corners(bpy.data.objects[part_name], inverse)))
                if name == "sleep":
                    for part in hair.parts:
                        lowest[hair_id] = min(lowest[hair_id], min(p.z for p in corners(bpy.data.objects[part.name], Matrix.Identity(4))))
    for hair_id in placed:
        results.append(model_measure.hair_neck_check(f"hair_{hair_id}", dips[hair_id]))
        results.append(model_measure.outfit_floor_check(f"hair_{hair_id}", lowest[hair_id], HAIR_SLEEP_TOLERANCE, body_lowest))
    return results


def main():
    global SILHOUETTE
    args = arguments()
    SILHOUETTE = args.silhouette
    shape = layout.body_of(SILHOUETTE)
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
    for name in shape.markers:
        assert name in points, f"Falta el marcador {name}."
        markers[name.lower()] = points[name][0]

    measures = model_measure.player_layer_measures(markers, low[2])
    results = model_measure.player_layer_checks(measures, model_measure.origin_offset(low, high), {}, {}, config)
    results.append(model_measure.grey_check(skin_tones(body), layout.GREY_RANGE_MIN))
    features = [obj.name for obj in collection_objects(layout.FEATURES_COLLECTION)]
    expected = sorted(part.name for part in shape.feature_parts)
    results.append(
        model_measure.CheckResult(
            "features", sorted(features) == expected, len(features), len(expected),
            () if sorted(features) == expected else (f"Los rasgos son {sorted(features)} y se esperaba {expected}.",),
        )
    )
    results.append(layers_check())
    results.append(outfits_check())
    stored = fingerprints()

    rig = bpy.data.objects.get(layout.RIG_NAME)
    if rig is None:
        results.append(model_measure.CheckResult("rig", False, 0, 1, (f"Falta el armazón {layout.RIG_NAME}.",)))
    else:
        results.extend(animation_checks(config, rig))
        results.extend(floor_checks(rig))
        results.extend(outfit_checks(config, rig))
        results.extend(tool_checks(rig))
        results.extend(hair_checks(config, rig))

    failures = []
    for r in results:
        print(f"CHECK {r.name}: {'OK' if r.ok else 'FAIL'} {r.value:.4g} / {r.limit:.4g}")
        for text in r.details:
            print(f"  {text}")
        if not r.ok:
            failures.append(r.name)
    again = rebuilt_hashes()
    for name, before, after in zip(("same_geometry", "same_fur", "same_materials"), stored, again):
        print(f"CHECK {name}: {'OK' if before == after else 'FAIL'} two generations")
        if before != after:
            failures.append(name)
    if failures:
        raise RuntimeError(f"{len(failures)} comprobaciones del jugador fallidas: {', '.join(failures)}")
    print("CHECK all: OK")


main()
