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

import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

from sprite_export import directions  # noqa: E402
from sprite_export.blender_scene import ModelScene  # noqa: E402
from sprite_export.config import load_config  # noqa: E402
from sprite_export.validation import load_and_validate  # noqa: E402

TEMPLATE = TOOL / "escena_plantilla.blend"
BASE_MANIFEST = TOOL / "models" / "test-quadruped.json"
BASE_BLEND = TOOL / "test_assets" / "test-quadruped.blend"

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

    bpy.ops.wm.open_mainfile(filepath=str(TEMPLATE))


def write_manifest(folder, name, blend, animations):
    data = json.loads(BASE_MANIFEST.read_text(encoding="utf-8"))
    data["blend"] = str(blend)
    data["animations"] = animations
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
    for variant in ("extras.blend", "moved.blend"):
        hashes_before[folder / variant] = sha256(folder / variant)

    base, report = load_and_validate(BASE_MANIFEST, CONFIG)
    assert report.ok, [e.format() for e in report.errors]
    extras = write_manifest(
        folder,
        "extras.json",
        folder / "extras.blend",
        [
            {"name": "idle", "action": "idle", "start": 1, "end": 48, "loop": True},
            {"name": "slide", "action": "slide", "start": 1, "end": 24},
            {"name": "gallop", "action": "gallop", "start": 1, "end": 12},
        ],
    )
    moved = write_manifest(
        folder,
        "moved.json",
        folder / "moved.blend",
        [{"name": "idle", "action": "idle", "start": 1, "end": 48, "loop": True}],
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

    run("prepare-test-model", prepare_test_model)
    run("pivot", pivot)
    run("directions-table", directions_table)
    run("faces-the-camera", faces_the_camera)
    run("own-camera-and-light", own_camera_and_light)
    run("missing-action", missing_action)
    run("action-moves", action_moves)
    run("origin-moved", origin_moved)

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
