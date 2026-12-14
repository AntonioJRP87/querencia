"""The scene of a reference render of the player (spec 010b2, T6). Run it with Blender:

    blender -b --factory-startup --python-exit-code 1 --python ci/player_reference_scene.py -- \
        --blend models/generated/player-s1.blend --out models/generated/player-reference-0.blend \
        --collections Body,Features,Outfit_workwear,Hair_short \
        [--tool-collection Tool_hoe --tool-animations dig]

It opens the scene of the layers and saves a copy with the collection ``Reference``,
which holds the given collections (as children: the layers stay as they are) so
that the exporter renders the player in one piece. The tool shows only in the
animations listed: the armature gets a property ``tool_visible`` that each action
keys (1 in those, 0 in the rest) and the objects of the tool hide from the render
with a driver that reads it (a simple expression, no Python). The layers file is
never changed.
"""
import argparse
import sys
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL / "models"))

import bpy  # noqa: E402

from common import posing  # noqa: E402
from player import layout  # noqa: E402

# The same names as ci/player_reference.py, which needs Pillow and cannot run in Blender
# (a test keeps both in step).
COLLECTION = "Reference"
TOOL_VISIBLE = "tool_visible"


def arguments():
    parser = argparse.ArgumentParser()
    parser.add_argument("--blend", required=True)
    parser.add_argument("--out", required=True)
    parser.add_argument("--collections", required=True)
    parser.add_argument("--tool-collection")
    parser.add_argument("--tool-animations", default="")
    return parser.parse_args(sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else [])


def main():
    args = arguments()
    bpy.ops.wm.open_mainfile(filepath=args.blend)
    scene = bpy.context.scene
    reference = bpy.data.collections.new(COLLECTION)
    scene.collection.children.link(reference)
    for name in args.collections.split(","):
        reference.children.link(bpy.data.collections[name])
    rig = bpy.data.objects[layout.RIG_NAME]
    if args.tool_collection:
        tool = bpy.data.collections[args.tool_collection]
        reference.children.link(tool)
        shown = {item for item in args.tool_animations.split(",") if item}
        rig[TOOL_VISIBLE] = 0.0
        for action in list(bpy.data.actions):
            posing.assign_action(rig, action)
            rig[TOOL_VISIBLE] = 1.0 if action.name in shown else 0.0
            rig.keyframe_insert(f'["{TOOL_VISIBLE}"]', frame=1)
        for obj in tool.all_objects:
            driver = obj.driver_add("hide_render").driver
            driver.type = "SCRIPTED"
            variable = driver.variables.new()
            variable.name = "visible"
            variable.type = "SINGLE_PROP"
            variable.targets[0].id = rig
            variable.targets[0].data_path = f'["{TOOL_VISIBLE}"]'
            driver.expression = "1 - visible"
    Path(args.out).parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=args.out)
    print(f"Escena de referencia guardada en {args.out}")


main()
