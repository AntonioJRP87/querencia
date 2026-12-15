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

from .blender_scene import ModelScene
from .config import Config
from .errors import ExitCode, ExportError
from .manifest import Manifest
from .naming import raw_filename, BODY, SHADOW
from .pipeline import FramePlan, RenderedPaths, SceneInfo
from . import png_io
from .render_box import RenderBox, clipped_sides

GROUND_NAME = "SueloSombra"


class BlenderRenderer:
    """The ``Renderer`` of the pipeline, backed by the open template scene."""

    def __init__(self, config: Config) -> None:
        self.config = config
        self.model = ModelScene(config)
        self.scene = self.model.scene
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
        box = self.model.render_box() if manifest.render_box else None
        started = time.monotonic()
        self._render_body(body, box)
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
        depth = self.model.depth() if manifest.depth else None
        return RenderedPaths(body, shadow, depth)

    # ---- passes ----------------------------------------------------------------------

    def _render_body(self, path: Path, box: RenderBox | None = None) -> None:
        self._ground.hide_render = True
        for obj in self.model.model_objects():
            obj.visible_camera = True
        self.scene.cycles.samples = self.config.render_samples_body
        if box is None or box.empty:
            self._write(path)
            return
        # A border render without cropping: the file keeps the size of the canvas
        # and what is outside the box stays transparent, so the pivot and the
        # trimming are the same as for a full render (spec 010d, RNF-3).
        render = self.scene.render
        render.use_border = True
        render.use_crop_to_border = False
        render.border_min_x, render.border_min_y, render.border_max_x, render.border_max_y = box.border_fractions()
        try:
            self._write(path)
        finally:
            render.use_border = False
        # Nothing in the pipeline would notice a drawing cut by the box (the hair
        # and the feathers are only covered by the margin): fail instead of
        # exporting a frame with a straight edge.
        sides = clipped_sides(png_io.read_png(path), box, self.config.body_alpha_floor)
        if sides:
            raise ExportError(
                "render.box_clipped",
                f"El dibujo llega al borde ({', '.join(sides)}) del recuadro de render de {path.name}: "
                f"sube render.box_margin_px (hoy {self.config.render_box_margin_px}).",
                exit_code=ExitCode.RENDER,
                file=str(path),
            )

    def _render_shadow(self, path: Path) -> None:
        objects = self.model.model_objects()
        self._ground.hide_render = False
        for obj in objects:
            obj.visible_camera = False  # it still casts the shadow
        self.scene.cycles.samples = self.config.render_samples_shadow
        try:
            self._write(path)
        finally:
            for obj in objects:
                obj.visible_camera = True
            self._ground.hide_render = True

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
        # Hair and feathers leave noise in the alpha and fireflies in the colour:
        # OpenImageDenoise cleans the colour and the clamp limits the strongest
        # indirect samples (0 leaves them unlimited). The noise of the alpha is
        # not denoised by Cycles; the samples of the pass keep it down.
        self.scene.cycles.use_denoising = self.config.render_denoise
        if self.config.render_denoise:
            self.scene.cycles.denoiser = "OPENIMAGEDENOISE"
        self.scene.cycles.sample_clamp_indirect = self.config.render_sample_clamp
        # Keep the scene data between renders: most of the time of a frame is
        # building the scene again, and every frame of an export is the same scene.
        render.use_persistent_data = True
        render.film_transparent = True
        render.image_settings.file_format = "PNG"
        render.image_settings.color_mode = "RGBA"
        render.image_settings.color_depth = "8"
