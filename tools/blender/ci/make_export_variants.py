"""Builds the broken copies of the test model that the export checks need.

    blender -b --python-exit-code 1 --python ci/make_export_variants.py -- <folder>

- hidden.blend: the model does not render (its body would be empty);
- huge.blend: the model is three times bigger, so the canvas cuts it.
Both keep the origin on the base, so they pass the checks of the scene and fail
only when the frame is trimmed.
"""
import importlib.util
import sys
from pathlib import Path

import bpy

TOOL = Path(__file__).resolve().parents[1]


def load_quadruped():
    path = TOOL / "test_assets" / "make_test_quadruped.py"
    spec = importlib.util.spec_from_file_location("make_test_quadruped", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def main():
    folder = Path(sys.argv[sys.argv.index("--") + 1])
    folder.mkdir(parents=True, exist_ok=True)
    quadruped = load_quadruped()

    bpy.ops.wm.read_factory_settings(use_empty=True)
    collection, _ = quadruped.build_model(bpy.context.scene)
    for obj in collection.objects:
        obj.hide_render = True
    bpy.ops.wm.save_as_mainfile(filepath=str(folder / "hidden.blend"), copy=True)

    bpy.ops.wm.read_factory_settings(use_empty=True)
    _, rig = quadruped.build_model(bpy.context.scene)
    rig.scale = (3.0, 3.0, 3.0)
    bpy.ops.wm.save_as_mainfile(filepath=str(folder / "huge.blend"), copy=True)
    print(f"Variantes guardadas en {folder}")


main()
