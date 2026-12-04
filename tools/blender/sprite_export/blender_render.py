"""Renders the frames of a model with Blender (spec 006, RF-7, RF-9, RF-11).
This module needs Blender (``bpy``); it runs in the ``sprites-export`` CI job.

Each frame is rendered in two passes in the same canvas and with the same
pivot: ``body`` (the model without the floor) and ``shadow`` (the floor that
only receives the shadow, with the model invisible to the camera). The fixed
seed and sample counts come from the configuration, so two exports on the same
machine and Blender version give the same result (RNF-1). The shadow is
cleaned (black, only alpha) later, in the pure modules.
"""
from __future__ import annotations

import os
import time
from pathlib import Path

import bpy
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Vector

from .blender_scene import ModelScene
from .config import Config
from .errors import ExitCode, ExportError
from .manifest import Manifest
from .naming import raw_filename, BODY, SHADOW
from .pipeline import FramePlan, RenderedPaths, SceneInfo

GROUND_NAME = "SueloSombra"


class BlenderRenderer:
    """The ``Renderer`` of the pipeline, backed by the open template scene."""

    def __init__(self, config: Config) -> None:
        self.config = config
        self.model = ModelScene(config)
        self.scene = self.model.scene
        self.camera = self.model.camera
        self._ground = None
        self._configure_render()

    def prepare(self, manifest: Manifest) -> SceneInfo:
        info = self.model.prepare(manifest)
        self._ground = bpy.data.objects.get(GROUND_NAME)
        if self._ground is None:
            error = ExportError(
                "scene.no_ground",
                f"La escena plantilla no tiene el suelo receptor de sombra «{GROUND_NAME}».",
                exit_code=ExitCode.VALIDATION,
            )
            return SceneInfo(info.source_fps, info.pivot, info.errors + (error,), info.warnings)
        return info

    def render(self, plan: FramePlan, manifest: Manifest, raw_dir: Path) -> RenderedPaths:
        self.model.set_direction(plan.direction, manifest.front)
        self.model.apply_frame(plan.animation, plan.source_frame)
        body = Path(raw_dir) / raw_filename(plan.name, BODY)
        started = time.monotonic()
        self._render_body(body)
        body_seconds = time.monotonic() - started
        shadow = None
        shadow_seconds = 0.0
        if manifest.shadow:
            shadow = Path(raw_dir) / raw_filename(plan.name, SHADOW)
            started = time.monotonic()
            self._render_shadow(shadow)
            shadow_seconds = time.monotonic() - started
        if os.environ.get("QUERENCIA_RENDER_TIMING"):
            print(f"  tiempos de {plan.name}: cuerpo {body_seconds:.2f} s, sombra {shadow_seconds:.2f} s")
        return RenderedPaths(body, shadow)

    # ---- passes ----------------------------------------------------------------------

    def _render_body(self, path: Path) -> None:
        self._ground.hide_render = True
        for obj in self.model.model_objects():
            obj.visible_camera = True
        self.scene.cycles.samples = self.config.render_samples_body
        self._write(path)

    def _render_shadow(self, path: Path) -> None:
        objects = self.model.model_objects()
        self._ground.hide_render = False
        for obj in objects:
            obj.visible_camera = False  # it still casts the shadow
        self.scene.cycles.samples = self.config.render_samples_shadow
        self._limit_to_shadow_area()
        try:
            self._write(path)
        finally:
            self.scene.render.use_border = False
            for obj in objects:
                obj.visible_camera = True
            self._ground.hide_render = True

    def _limit_to_shadow_area(self) -> None:
        """The shadow floor covers the whole frame, and shading it is almost all
        of the time of a frame. Only the area around the model and its shadow
        can be painted, so only that area is rendered (the canvas, the camera
        and the pixels inside it are the same); the rest stays transparent.
        The area is the model and the landing points of its bounding box along
        the sun, widened by ``shadow_margin_px`` for the soft edge."""
        sun = next((o for o in bpy.data.objects if o.type == "LIGHT" and o.data.type == "SUN"), None)
        depsgraph = bpy.context.evaluated_depsgraph_get()
        points = []
        for obj in self.model.model_objects():
            if obj.type == "MESH":
                evaluated = obj.evaluated_get(depsgraph)
                points.extend(evaluated.matrix_world @ Vector(corner) for corner in evaluated.bound_box)
        if sun is None or not points:
            return
        direction = sun.matrix_world.to_quaternion() @ Vector((0.0, 0.0, -1.0))
        if direction.z >= -1e-6:
            return  # a sun at the horizon: the shadow has no bounds, render it all
        landed = [point + direction * (-point.z / direction.z) for point in points]
        seen = [world_to_camera_view(self.scene, self.camera, p) for p in points + landed]
        margin = self.config.shadow_margin_px / self.model.canvas
        render = self.scene.render
        render.use_border = True
        render.use_crop_to_border = False
        render.border_min_x = max(0.0, min(p.x for p in seen) - margin)
        render.border_max_x = min(1.0, max(p.x for p in seen) + margin)
        render.border_min_y = max(0.0, min(p.y for p in seen) - margin)
        render.border_max_y = min(1.0, max(p.y for p in seen) + margin)

    def _write(self, path: Path) -> None:
        self.scene.render.filepath = str(path)
        bpy.ops.render.render(write_still=True)
        if not path.is_file():
            raise ExportError(
                "render.no_output",
                "Blender no ha escrito el render.",
                exit_code=ExitCode.RENDER,
                file=str(path),
            )

    def _configure_render(self) -> None:
        """Fixed settings, the same in every frame (the camera and the light
        are those of the template and are not touched)."""
        render = self.scene.render
        render.engine = "CYCLES"
        self.scene.cycles.device = "CPU"
        self.scene.cycles.seed = self.config.render_seed
        self.scene.cycles.use_animated_seed = False
        self.scene.cycles.use_denoising = False
        # Keep the scene data between renders: most of the time of a frame is
        # building the scene again, and every frame of an export is the same scene.
        render.use_persistent_data = True
        render.film_transparent = True
        render.image_settings.file_format = "PNG"
        render.image_settings.color_mode = "RGBA"
        render.image_settings.color_depth = "8"
