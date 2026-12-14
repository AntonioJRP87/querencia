"""Scene checks of the sprites-export CI job (spec 006, RF-3, RF-5, RF-8, RF-10).

Run it with Blender, opening the template scene:

    blender -b escena_plantilla.blend --python-exit-code 1 --python ci/scene_checks.py

It prints one line per check ("CHECK <name>: OK|FAIL ...") and raises at the
end if any of them failed, so that the job fails.
"""
import dataclasses
import hashlib
import importlib.util
import json
import math
import sys
import tempfile
import traceback
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL))

import bmesh  # noqa: E402
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

from sprite_export import directions  # noqa: E402
from sprite_export.blender_scene import ModelScene  # noqa: E402
from sprite_export.config import load_config  # noqa: E402
from sprite_export.validation import load_and_validate  # noqa: E402

TEMPLATE = TOOL / "escena_plantilla.blend"
BASE_MANIFEST = TOOL / "models" / "test-quadruped.json"
BASE_BLEND = TOOL / "test_assets" / "test-quadruped.blend"
INSIDE = (0.0, 0.0, 0.45)  # inside the body of the test quadruped
OUTSIDE = (0.9, 0.0, 0.45)  # well away from it

failures = []


def run(name, function):
    try:
        detail = function() or ""
        print(f"CHECK {name}: OK {detail}".rstrip())
    except Exception as error:  # noqa: BLE001 - any failure is a failed check
        failures.append(name)
        print(f"CHECK {name}: FAIL {error}")
        traceback.print_exc()


def sha256(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def load_module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def build_variants(folder):
    """Two broken copies of the test model, made with the same builder."""
    quadruped = load_module("make_test_quadruped", TOOL / "test_assets" / "make_test_quadruped.py")

    # Own camera and light, and an action that slides the root bone.
    bpy.ops.wm.read_factory_settings(use_empty=True)
    collection, rig = quadruped.build_model(bpy.context.scene)
    camera = bpy.data.objects.new("OwnCamera", bpy.data.cameras.new("OwnCamera"))
    light = bpy.data.objects.new("OwnLight", bpy.data.lights.new("OwnLight", "POINT"))
    collection.objects.link(camera)
    collection.objects.link(light)
    quadruped.new_action(rig, "slide")
    quadruped.key(rig, "root", "location", 1, 1, 0.0)
    quadruped.key(rig, "root", "location", 24, 1, 1.0)
    bpy.ops.wm.save_as_mainfile(filepath=str(folder / "extras.blend"), copy=True)

    # Origin moved away from the base.
    bpy.ops.wm.read_factory_settings(use_empty=True)
    _, rig = quadruped.build_model(bpy.context.scene)
    rig.location = (0.5, 0.0, 0.0)
    bpy.ops.wm.save_as_mainfile(filepath=str(folder / "moved.blend"), copy=True)

    # A layer over a holdout (spec 010): the quadruped is the body that hides the layer, and
    # the layer is a small cube inside the quadruped.
    bpy.ops.wm.read_factory_settings(use_empty=True)
    collection, rig = quadruped.build_model(bpy.context.scene)
    mesh = bpy.data.meshes.new("TagCube")
    box = bmesh.new()
    bmesh.ops.create_cube(box, size=0.2)
    box.to_mesh(mesh)
    box.free()
    tag = bpy.data.objects.new("TagCube", mesh)
    layer = bpy.data.collections.new("Tag")
    bpy.context.scene.collection.children.link(layer)
    layer.objects.link(tag)
    tag.location = INSIDE
    bpy.ops.wm.save_as_mainfile(filepath=str(folder / "layered.blend"), copy=True)

    bpy.ops.wm.open_mainfile(filepath=str(TEMPLATE))


def write_manifest(folder, name, blend, animations, **extra):
    data = json.loads(BASE_MANIFEST.read_text(encoding="utf-8"))
    data["blend"] = str(blend)
    data["animations"] = animations
    data.update(extra)
    path = folder / name
    path.write_text(json.dumps(data), encoding="utf-8")
    manifest, report = load_and_validate(path, CONFIG)
    assert report.ok, [e.format() for e in report.errors]
    return manifest


def centre_of(obj):
    """Centre of the bounding box of an object, in world space (the origin of
    the parts of the test model is the origin of the model, so their own
    translation says nothing about where they are)."""
    corners = [obj.matrix_world @ Vector(corner) for corner in obj.bound_box]
    return sum(corners, Vector((0.0, 0.0, 0.0))) / len(corners)


def codes(info):
    return [error.code for error in info.errors]


def main():
    global CONFIG
    CONFIG = load_config()
    folder = Path(tempfile.mkdtemp(prefix="querencia_scene_checks_"))
    hashes_before = {BASE_BLEND: sha256(BASE_BLEND)}
    build_variants(folder)
    for variant in ("extras.blend", "moved.blend", "layered.blend"):
        hashes_before[folder / variant] = sha256(folder / variant)

    base, report = load_and_validate(BASE_MANIFEST, CONFIG)
    assert report.ok, [e.format() for e in report.errors]
    extras = write_manifest(
        folder,
        "extras.json",
        folder / "extras.blend",
        [
            {"name": "idle", "action": "idle", "start": 1, "end": 2, "loop": True},
            {"name": "slide", "action": "slide", "start": 1, "end": 24},
            {"name": "gallop", "action": "gallop", "start": 1, "end": 12},
        ],
    )
    moved = write_manifest(
        folder,
        "moved.json",
        folder / "moved.blend",
        [{"name": "idle", "action": "idle", "start": 1, "end": 2, "loop": True}],
    )
    layered = write_manifest(
        folder,
        "layered.json",
        folder / "layered.blend",
        [{"name": "idle", "action": "idle", "start": 1, "end": 2, "loop": True}],
        source={"collection": "Tag"},
        holdout=["Quadruped"],
        depth=True,
    )
    scene = ModelScene(CONFIG)
    template_ortho = scene.camera.data.ortho_scale
    template_camera = scene.camera.name

    def prepare_test_model():
        info = scene.prepare(base)
        assert not info.errors, [e.format() for e in info.errors]
        assert not info.warnings, info.warnings
        assert info.source_fps == 24.0, info.source_fps
        return f"fps={info.source_fps}"

    def pivot():
        for canvas in (512, 1024):
            info = scene.prepare(dataclasses.replace(base, canvas=canvas))
            assert not info.errors, [e.format() for e in info.errors]
            x, y = info.pivot
            assert abs(x - canvas / 2) < 0.01 and abs(y - canvas / 2) < 0.01, (canvas, info.pivot)
            ratio = scene.camera.data.ortho_scale / template_ortho
            assert abs(ratio - canvas / 512) < 1e-6, (canvas, ratio)
        return "canvas/2 at 512 and 1024, constant pixels per tile"

    def directions_table():
        scene.prepare(base)
        snout = bpy.data.objects["Snout"]
        for name, expected in directions.WORLD_ANGLE.items():
            scene.set_direction(name, base.front)
            point = centre_of(snout)
            angle = math.degrees(math.atan2(point.y, point.x))
            difference = (angle - expected + 180.0) % 360.0 - 180.0
            assert abs(difference) < 0.5, (name, angle, expected)
        return f"{len(directions.WORLD_ANGLE)} directions follow the table"

    def faces_the_camera():
        scene.prepare(base)
        scene.set_direction("s", base.front)
        forward = scene.camera.matrix_world.to_quaternion() @ Vector((0.0, 0.0, -1.0))
        towards = Vector((-forward.x, -forward.y, 0.0)).normalized()
        snout = centre_of(bpy.data.objects["Snout"])
        look = Vector((snout.x, snout.y, 0.0)).normalized()
        assert look.dot(towards) > 0.999, look.dot(towards)
        return f"dot={look.dot(towards):.4f}"

    extras_info = {}

    def own_camera_and_light():
        info = scene.prepare(extras)
        extras_info["info"] = info
        text = " ".join(info.warnings)
        assert "OwnCamera" in text and "OwnLight" in text, info.warnings
        assert "OwnCamera" not in bpy.data.objects and "OwnLight" not in bpy.data.objects
        assert scene.camera.name == template_camera
        return "warned and removed"

    def check_error(code, **context):
        found = [e for e in extras_info["info"].errors if e.code == code]
        assert found, (code, codes(extras_info["info"]))
        for key, value in context.items():
            assert found[0].context.get(key) == value, (key, found[0].context)
        return found[0]

    def missing_action():
        error = check_error("scene.action_missing", animation="gallop", action="gallop")
        return error.format()

    def action_moves():
        error = check_error("scene.animation_moves", animation="slide")
        assert abs(error.context["distance"] - 1.0) < 0.05, error.context
        others = [e for e in extras_info["info"].errors if e.code == "scene.animation_moves"]
        assert [e.context["animation"] for e in others] == ["slide"], others
        return error.format()

    def origin_moved():
        info = scene.prepare(moved)
        assert codes(info) == ["scene.origin_not_on_base"], [e.format() for e in info.errors]
        assert info.errors[0].context["model"] == "test-quadruped"
        return info.errors[0].format()

    def view_collection(layer, name):
        if layer.name == name:
            return layer
        for child in layer.children:
            found = view_collection(child, name)
            if found is not None:
                return found
        return None

    def prepare_layer():
        info = scene.prepare(dataclasses.replace(layered, canvas=128))
        assert not info.errors, [e.format() for e in info.errors]
        scene.set_direction("s", layered.front)
        scene.apply_frame(layered.animations[0], 1)
        return info

    def alpha_pixels():
        """Render the layer in a small canvas and count the pixels that are not transparent."""
        render = scene.scene
        render.render.engine = "CYCLES"
        render.cycles.device = "CPU"
        render.cycles.samples = 4
        render.cycles.use_denoising = False
        render.render.film_transparent = True
        ground = bpy.data.objects.get("SueloSombra")
        if ground is not None:
            ground.hide_render = True
        path = folder / "layer.png"
        render.render.filepath = str(path)
        bpy.ops.render.render(write_still=True)
        image = bpy.data.images.load(str(path))
        try:
            return sum(1 for a in image.pixels[3::4] if a > 0.01)
        finally:
            bpy.data.images.remove(image)

    def holdout_flags():
        prepare_layer()
        root = scene.scene.view_layers[0].layer_collection
        assert view_collection(root, "Quadruped").holdout, "el cuerpo no es holdout"
        assert not view_collection(root, "Tag").holdout, "la capa es holdout"
        assert bpy.data.objects["QuadrupedRig"] in scene.model_objects()
        return "Quadruped holdout, Tag drawn"

    def holdout_hides_the_layer():
        prepare_layer()
        tag = bpy.data.objects["TagCube"]
        tag.location = INSIDE
        hidden = alpha_pixels()
        assert hidden == 0, f"{hidden} píxeles de una capa tapada por el cuerpo"
        tag.location = OUTSIDE
        shown = alpha_pixels()
        assert shown > 0, "la capa fuera del cuerpo no se dibuja"
        root = scene.scene.view_layers[0].layer_collection
        view_collection(root, "Quadruped").holdout = False
        with_body = alpha_pixels()
        assert with_body > shown, (with_body, shown)
        return f"inside 0 px, outside {shown} px, without holdout {with_body} px"

    def layer_origin_is_the_body_base():
        info = prepare_layer()
        scene.scene.frame_set(1)
        assert not info.errors
        tag = bpy.data.objects["TagCube"]
        tag.location = (3.0, 3.0, 3.0)  # a layer that is nowhere near the base must not fail the origin
        info = scene.prepare(dataclasses.replace(layered, canvas=128))
        assert not info.errors, [e.format() for e in info.errors]
        return "the origin is measured on the holdout"

    def depth_along_the_camera():
        prepare_layer()
        tag = bpy.data.objects["TagCube"]
        tag.location = OUTSIDE
        far = scene.depth()
        forward = scene.camera.matrix_world.to_quaternion() @ Vector((0.0, 0.0, -1.0))
        yaw = bpy.data.objects["ModelYaw"]
        bpy.context.view_layer.update()
        world = yaw.matrix_world @ Vector(OUTSIDE)
        tag.location = yaw.matrix_world.inverted() @ (world - forward)  # one tile towards the camera
        near = scene.depth()
        assert far > 0, far
        assert abs((far - near) - 1.0) < 1e-4, (far, near)
        scene.set_direction("e", layered.front)
        assert scene.depth() > 0
        return f"{far:.3f} tiles, one tile nearer: {near:.3f}"

    def holdout_missing():
        broken = dataclasses.replace(layered, holdout=("Nothing",))
        info = scene.prepare(broken)
        assert "scene.holdout_missing" in codes(info), codes(info)
        return "reported"

    run("prepare-test-model", prepare_test_model)
    run("pivot", pivot)
    run("directions-table", directions_table)
    run("faces-the-camera", faces_the_camera)
    run("own-camera-and-light", own_camera_and_light)
    run("missing-action", missing_action)
    run("action-moves", action_moves)
    run("origin-moved", origin_moved)
    run("holdout-flags", holdout_flags)
    run("holdout-hides-the-layer", holdout_hides_the_layer)
    run("layer-origin-is-the-body-base", layer_origin_is_the_body_base)
    run("depth-along-the-camera", depth_along_the_camera)
    run("holdout-missing", holdout_missing)

    scene.close()

    def file_unchanged():
        for path, before in hashes_before.items():
            assert sha256(path) == before, f"{path} cambió"
        return f"{len(hashes_before)} files with the same SHA-256"

    run("file-unchanged", file_unchanged)

    if failures:
        raise RuntimeError(f"{len(failures)} comprobaciones de escena fallidas: {', '.join(failures)}")
    print("CHECK all: OK")


main()
