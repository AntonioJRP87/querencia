"""Puts a model in the template scene and checks it (spec 006, RF-3 scene
part, RF-5, RF-8, RF-10). This module needs Blender (``bpy``); it runs inside
Blender in the ``sprites-export`` CI job.

The template scene (``escena_plantilla.blend``) is already open: its camera,
light and shadow floor are never touched, except for the canvas size. The
model is appended as a copy from the artist's file, which is only read, never
saved. A layer of the player (spec 010) also appends its holdout collections
(the body): they hide the layer without being drawn, and its depth is measured
on the objects of the layer alone. The turn of each direction is applied to an empty parent at the world
origin; the model itself is not modified. The pure rules (table of turns,
sampling of frames, tolerances) live in ``directions``, ``timing`` and
``config``.
"""
from __future__ import annotations

import math

import bpy
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Vector

from . import directions, timing
from .config import Config
from .errors import ExportError
from .manifest import AnimationSpec, Manifest
from .pipeline import SceneInfo
from .render_box import RenderBox, box_from_points

YAW_NAME = "ModelYaw"


class ModelScene:
    """The template scene with one model in it."""

    def __init__(self, config: Config) -> None:
        self.config = config
        self.scene = bpy.context.scene
        self.camera = self.scene.camera
        if self.camera is None:
            raise ExportError("scene.no_camera", "La escena plantilla no tiene cámara.")
        self._template_resolution = self.scene.render.resolution_x
        self._template_ortho = self.camera.data.ortho_scale
        self.canvas = self._template_resolution
        self._object_names: list[str] = []  # the model and its holdout collections
        self._source_names: list[str] = []  # the objects of the model alone
        self._holdout_names: list[str] = []  # the objects of the holdout collections
        self._collection_names: list[str] = []
        self._action_names: list[str] = []
        self._yaw_name: str | None = None
        self._animated_name: str | None = None
        self._manifest: Manifest | None = None

    # ---- preparation ------------------------------------------------------------

    def prepare(self, manifest: Manifest) -> SceneInfo:
        """Load the model and run the scene checks of RF-3 and RF-5."""
        self.close()
        self._manifest = manifest
        self.configure_canvas(manifest.canvas)
        errors: list[ExportError] = []
        warnings: list[str] = []
        try:
            source_fps = self._read_source_fps(manifest)
        except ExportError as error:
            return SceneInfo(float(self.config.fps), self.projected_pivot(), (error,), ())
        if self._load(manifest, errors, warnings):  # every problem is reported, not just the first
            if manifest.origin_check:
                self._check_origin(manifest, errors)
            self._check_in_place(manifest, source_fps, errors)
        return SceneInfo(source_fps, self.projected_pivot(), tuple(errors), tuple(warnings))

    def configure_canvas(self, canvas: int) -> None:
        """Set the canvas size keeping the pixels per tile of the template."""
        self.canvas = canvas
        self.scene.render.resolution_x = self.scene.render.resolution_y = canvas
        self.camera.data.ortho_scale = self._template_ortho * canvas / self._template_resolution

    def projected_pivot(self) -> tuple[float, float]:
        """Where the origin of the world lands in the canvas, in pixels with
        the origin at the top left (edge coordinates)."""
        point = world_to_camera_view(self.scene, self.camera, Vector((0.0, 0.0, 0.0)))
        return (round(point.x * self.canvas, 3), round((1.0 - point.y) * self.canvas, 3))

    # ---- pose of each frame -------------------------------------------------------

    def set_direction(self, direction: str, front: str) -> None:
        """Turn the model so that it faces ``direction``; only the empty parent
        moves, the camera and the light stay."""
        yaw = bpy.data.objects[self._yaw_name]
        yaw.rotation_euler = (0.0, 0.0, math.radians(directions.yaw_degrees(direction, front)))
        bpy.context.view_layer.update()

    def apply_frame(self, animation: AnimationSpec, source_frame: int) -> None:
        """Play ``animation`` at ``source_frame`` of the artist's file."""
        _assign_action(bpy.data.objects[self._animated_name], bpy.data.actions[self._action_for(animation)])
        self.scene.frame_set(int(source_frame))

    def model_objects(self) -> list:
        return [bpy.data.objects[name] for name in self._object_names if name in bpy.data.objects]

    def depth(self) -> float:
        """The distance to the camera of the centre of the box of the objects of
        the model alone (not of its holdout), in tiles, along the view axis of
        the camera. It is what orders the layers of the player: the nearer one is
        drawn last."""
        bpy.context.view_layer.update()
        depsgraph = bpy.context.evaluated_depsgraph_get()
        low = high = None
        for name in self._source_names:
            obj = bpy.data.objects.get(name)
            if obj is None or obj.type != "MESH":
                continue
            evaluated = obj.evaluated_get(depsgraph)
            for corner in evaluated.bound_box:
                point = evaluated.matrix_world @ Vector(corner)
                if low is None:
                    low, high = point.copy(), point.copy()
                else:
                    low = Vector(min(a, b) for a, b in zip(low, point))
                    high = Vector(max(a, b) for a, b in zip(high, point))
        if low is None:
            raise ExportError("scene.no_geometry", "La capa no tiene geometría: no se puede medir su profundidad.")
        centre = (low + high) / 2
        return -(self.camera.matrix_world.inverted() @ centre).z

    def render_box(self, margin: int | None = None) -> RenderBox:
        """The box of the canvas that holds the model of the current frame, with
        ``margin`` pixels around it (default: ``render.box_margin_px``), worked out
        by projecting the corners of the bounding box of every mesh of the model
        (already posed and turned) with the camera. Nothing is rendered. Hair and
        feathers are not counted beyond their mesh: the margin has to cover them."""
        margin = self.config.render_box_margin_px if margin is None else margin
        bpy.context.view_layer.update()
        depsgraph = bpy.context.evaluated_depsgraph_get()
        points = []
        for name in self._source_names:
            obj = bpy.data.objects.get(name)
            if obj is None or obj.type != "MESH":
                continue
            evaluated = obj.evaluated_get(depsgraph)
            for corner in evaluated.bound_box:
                point = world_to_camera_view(self.scene, self.camera, evaluated.matrix_world @ Vector(corner))
                points.append((point.x * self.canvas, (1.0 - point.y) * self.canvas))
        if not points:
            raise ExportError("scene.no_geometry", "El modelo no tiene geometría: no se puede calcular su recuadro.")
        return box_from_points(points, canvas=self.canvas, margin=margin)

    def close(self) -> None:
        """Remove everything this object added to the scene."""
        for name in self._object_names + ([self._yaw_name] if self._yaw_name else []):
            obj = bpy.data.objects.get(name)
            if obj is not None:
                if obj.animation_data is not None:
                    obj.animation_data.action = None
                bpy.data.objects.remove(obj, do_unlink=True)
        for name in self._collection_names:
            if name in bpy.data.collections:
                bpy.data.collections.remove(bpy.data.collections[name])
        for name in self._action_names:
            action = bpy.data.actions.get(name)
            if action is not None:
                bpy.data.actions.remove(action)
        bpy.data.orphans_purge(do_local_ids=True, do_linked_ids=True, do_recursive=True)
        self._object_names, self._action_names = [], []
        self._source_names, self._holdout_names, self._collection_names = [], [], []
        self._yaw_name = self._animated_name = None
        self.scene.frame_set(self.scene.frame_start)

    # ---- reading the artist's file ------------------------------------------------------

    def _read_source_fps(self, manifest: Manifest) -> float:
        """The frame rate of the artist's scene. The scene is appended only to
        read it and removed again."""
        try:
            with bpy.data.libraries.load(str(manifest.blend), link=False) as (source, target):
                names = list(source.scenes)
                if not names:
                    raise ValueError("el archivo no tiene escenas")
                target.scenes = names[:1]
        except Exception as error:  # Blender raises plain OSError/RuntimeError here
            raise ExportError(
                "scene.blend_unreadable",
                f"No se puede abrir el archivo del modelo ({error}).",
                model=manifest.model,
                blend=str(manifest.blend),
            ) from error
        scene = target.scenes[0]
        fps = scene.render.fps / (scene.render.fps_base or 1.0)
        bpy.data.scenes.remove(scene)
        bpy.data.orphans_purge(do_local_ids=True, do_linked_ids=True, do_recursive=True)
        return float(fps)

    def _load(self, manifest: Manifest, errors: list[ExportError], warnings: list[str]) -> bool:
        """Append the model; False when its source is not in the file."""
        wanted_actions = list(dict.fromkeys(a.action for a in manifest.animations))
        with bpy.data.libraries.load(str(manifest.blend), link=False) as (source, target):
            holdout = list(manifest.holdout) if manifest.source_kind == "collection" else []
            if manifest.source_kind == "collection":
                found = manifest.source_name in source.collections
                missing_holdout = [n for n in holdout if n not in source.collections]
                if found:
                    target.collections = [manifest.source_name] + [n for n in holdout if n in source.collections]
            else:
                found = manifest.source_name in source.objects
                if found:
                    # Children are not appended with their parent: take all the
                    # objects and keep the descendants afterwards.
                    target.objects = list(source.objects)
            target.actions = [name for name in wanted_actions if name in source.actions]
            missing = [name for name in wanted_actions if name not in source.actions]
        if manifest.holdout and manifest.source_kind != "collection":
            errors.append(
                ExportError(
                    "scene.holdout_needs_collection",
                    "Un holdout solo se admite si el modelo es una colección.",
                    model=manifest.model,
                    field="holdout",
                )
            )
        for name in missing_holdout if manifest.source_kind == "collection" else []:
            errors.append(
                ExportError(
                    "scene.holdout_missing",
                    f"El archivo no tiene la colección de holdout «{name}».",
                    model=manifest.model,
                    field="holdout",
                )
            )
        self._action_names = [a.name for a in target.actions if a is not None]
        if not found:
            errors.append(
                ExportError(
                    "scene.source_missing",
                    f"El archivo no tiene {'la colección' if manifest.source_kind == 'collection' else 'el objeto'} "
                    f"«{manifest.source_name}».",
                    model=manifest.model,
                    field="source",
                )
            )
            return False
        for name in missing:
            for animation in manifest.animations:
                if animation.action == name:
                    errors.append(
                        ExportError(
                            "scene.action_missing",
                            f"El archivo no tiene la acción «{name}».",
                            model=manifest.model,
                            animation=animation.name,
                            action=name,
                        )
                    )

        objects, holdout_objects = self._link_model(manifest, target)
        objects = self._ignore_cameras_and_lights(objects, warnings)
        holdout_objects = self._ignore_cameras_and_lights(holdout_objects, [])
        self._source_names = [o.name for o in objects]
        self._holdout_names = [o.name for o in holdout_objects]
        objects = objects + holdout_objects
        self._object_names = [o.name for o in objects]
        self._add_yaw_parent(objects)
        animated = self._find_animated(manifest, objects, errors)
        self._animated_name = animated.name if animated is not None else None
        return True

    def _link_model(self, manifest: Manifest, target) -> tuple[list, list]:
        """Link the model and its holdout collections into the scene; returns
        the objects of the model and those of the holdout."""
        if manifest.source_kind == "collection":
            collection, *holdouts = target.collections
            holdout_objects = []
            for item in (collection, *holdouts):
                self._collection_names.append(item.name)
                self.scene.collection.children.link(item)
            for item in holdouts:
                _layer_collection(self.scene.view_layers[0].layer_collection, item.name).holdout = True
                holdout_objects.extend(o for o in item.all_objects if o not in collection.all_objects.values())
            return list(collection.all_objects), holdout_objects
        root = next(o for o in target.objects if o is not None and o.name == manifest.source_name)
        keep = {root.name} | {o.name for o in root.children_recursive}
        objects = []
        for obj in target.objects:
            if obj is None:
                continue
            if obj.name in keep:
                self.scene.collection.objects.link(obj)
                objects.append(obj)
            else:
                bpy.data.objects.remove(obj)
        return objects, []

    def _ignore_cameras_and_lights(self, objects: list, warnings: list[str]) -> list:
        """Remove the cameras and lights of the model; returns the rest."""
        extras = [o for o in objects if o.type in ("CAMERA", "LIGHT")]
        if not extras:
            return objects
        kept = [o for o in objects if o.type not in ("CAMERA", "LIGHT")]
        names = ", ".join(f"«{o.name}»" for o in extras)
        warnings.append(f"Se ignoran las cámaras y luces del modelo: {names}. Se usan las de la escena plantilla.")
        for obj in extras:
            bpy.data.objects.remove(obj, do_unlink=True)
        return kept

    def _add_yaw_parent(self, objects: list) -> None:
        present = {o.name for o in objects}
        yaw = bpy.data.objects.new(YAW_NAME, None)
        self.scene.collection.objects.link(yaw)
        self._yaw_name = yaw.name
        for obj in objects:
            if obj.parent is None or obj.parent.name not in present:
                obj.parent = yaw  # the empty is at the origin: nothing moves

    def _find_animated(self, manifest: Manifest, objects: list, errors: list[ExportError]):
        if manifest.armature is not None:
            found = next((o for o in objects if o.name == manifest.armature), None)
            if found is None:
                errors.append(
                    ExportError(
                        "scene.armature_missing",
                        f"El modelo no tiene el objeto animado «{manifest.armature}».",
                        model=manifest.model,
                        field="armature",
                    )
                )
            return found
        armatures = [o for o in objects if o.type == "ARMATURE"]
        if len(armatures) == 1:
            return armatures[0]
        errors.append(
            ExportError(
                "scene.armature_not_found" if not armatures else "scene.armature_ambiguous",
                "El modelo no tiene ningún armazón; indica el objeto animado en el manifiesto."
                if not armatures
                else "El modelo tiene varios armazones; indica cuál es en el campo «armature».",
                model=manifest.model,
                field="armature",
            )
        )
        return None

    # ---- checks ------------------------------------------------------------------------

    def _check_origin(self, manifest: Manifest, errors: list[ExportError]) -> None:
        """The origin must be the centre of the base: the bounding box at rest
        is centred on X and Y and rests on Z = 0 (RF-3)."""
        low, high = self._rest_bounds(self._holdout_names or None)
        if low is None:
            errors.append(
                ExportError("scene.no_geometry", "El modelo no tiene geometría.", model=manifest.model)
            )
            return
        tolerance = self.config.origin_tolerance_tiles
        centre = ((low.x + high.x) / 2, (low.y + high.y) / 2)
        if abs(low.z) > tolerance or abs(centre[0]) > tolerance or abs(centre[1]) > tolerance:
            errors.append(
                ExportError(
                    "scene.origin_not_on_base",
                    "El origen del modelo no está en el centro de su base: colócalo en el centro de la "
                    "caja envolvente, a la altura del suelo.",
                    model=manifest.model,
                    base_z=round(low.z, 4),
                    centre_x=round(centre[0], 4),
                    centre_y=round(centre[1], 4),
                    tolerance=tolerance,
                )
            )

    def _rest_bounds(self, names=None):
        """The bounding box of the meshes (those of ``names``, by default all
        the model's) in rest pose, in world space. A layer over a holdout is
        centred on the base of the body, not on its own box."""
        armatures = [o for o in self.model_objects() if o.type == "ARMATURE"]
        saved = [(a, a.data.pose_position) for a in armatures]
        for armature, _ in saved:
            armature.data.pose_position = "REST"
        bpy.context.view_layer.update()
        depsgraph = bpy.context.evaluated_depsgraph_get()
        low = high = None
        for obj in self.model_objects():
            if obj.type != "MESH" or (names is not None and obj.name not in names):
                continue
            evaluated = obj.evaluated_get(depsgraph)
            for corner in evaluated.bound_box:
                point = evaluated.matrix_world @ Vector(corner)
                if low is None:
                    low, high = point.copy(), point.copy()
                else:
                    low = Vector(min(a, b) for a, b in zip(low, point))
                    high = Vector(max(a, b) for a, b in zip(high, point))
        for armature, mode in saved:
            armature.data.pose_position = mode
        bpy.context.view_layer.update()
        return low, high

    def _check_in_place(self, manifest: Manifest, source_fps: float, errors: list[ExportError]) -> None:
        """Every animation must stay in place: the origin of the top-level
        objects and the heads of the root bones do not move from the first
        sampled frame (RF-3)."""
        if self._animated_name is None:
            return
        tolerance = self.config.in_place_tolerance_tiles
        for animation in manifest.animations:
            action = bpy.data.actions.get(animation.action)
            if action is None or action.name not in self._action_names:
                continue  # the missing action was already reported
            _assign_action(bpy.data.objects[self._animated_name], action)
            frames = timing.source_frames(
                animation.start, animation.end, source_fps, loop=animation.loop, fps=self.config.fps
            )
            reference = None
            worst = (0.0, frames[0])
            for frame in frames:
                self.scene.frame_set(frame)
                points = self._anchor_points()
                if reference is None:
                    reference = points
                    continue
                for key, point in points.items():
                    distance = (point - reference[key]).length
                    if distance > worst[0]:
                        worst = (distance, frame)
            if worst[0] > tolerance:
                errors.append(
                    ExportError(
                        "scene.animation_moves",
                        "La animación desplaza el modelo: tiene que quedarse en el sitio (el origen y los "
                        "huesos raíz no pueden moverse).",
                        model=manifest.model,
                        animation=animation.name,
                        frame=worst[1],
                        distance=round(worst[0], 4),
                        tolerance=tolerance,
                    )
                )
        animated = bpy.data.objects[self._animated_name]
        animated.animation_data.action = None
        self.scene.frame_set(self.scene.frame_start)

    def _anchor_points(self) -> dict:
        present = set(self._object_names)
        points = {}
        for obj in self.model_objects():
            if obj.parent is None or obj.parent.name == YAW_NAME or obj.parent.name not in present:
                points[("object", obj.name)] = obj.matrix_world.translation.copy()
            if obj.type == "ARMATURE":
                for bone in obj.pose.bones:
                    if bone.parent is None:
                        points[("bone", obj.name, bone.name)] = obj.matrix_world @ bone.head
        return points

    def _action_for(self, animation: AnimationSpec) -> str:
        return animation.action


def _layer_collection(layer, name):
    """The layer collection (the one of the view layer) of the collection ``name``."""
    if layer.name == name:
        return layer
    for child in layer.children:
        found = _layer_collection(child, name)
        if found is not None:
            return found
    return None


def _assign_action(obj, action) -> None:
    """Assign an action to an object, picking its slot when Blender did not."""
    if obj.animation_data is None:
        obj.animation_data_create()
    data = obj.animation_data
    data.action = action
    if getattr(data, "action_slot", None) is None and getattr(action, "slots", None):
        data.action_slot = action.slots[0]
