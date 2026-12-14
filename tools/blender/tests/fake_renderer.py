"""A renderer that draws coloured rectangles, for the pipeline tests."""
from pathlib import Path

import numpy as np

from sprite_export.pipeline import FramePlan, RenderedPaths, SceneInfo
from sprite_export.png_io import write_png


class FakeRenderer:
    """Draws a different rectangle per frame. ``modes`` maps a frame name to a
    problem: "empty_body", "border_body", "wide_body", "noisy_body", "empty_shadow",
    "border_shadow". ``interrupt_at`` raises KeyboardInterrupt on that render
    number (1-based). ``depth``, a function of the plan, gives the depth of
    each frame (none by default)."""

    def __init__(
        self, source_fps=24.0, modes=None, interrupt_at=None, errors=(), warnings=(), body_size=40,
        depth=None,
    ):
        self.source_fps = source_fps
        self.modes = modes or {}
        self.interrupt_at = interrupt_at
        self.errors = tuple(errors)
        self.warnings = tuple(warnings)
        self.body_size = body_size
        self.depth = depth
        self.rendered = []
        self.prepared = 0

    def prepare(self, manifest):
        self.prepared += 1
        half = manifest.canvas / 2
        return SceneInfo(self.source_fps, (half, half), self.errors, self.warnings)

    def render(self, plan: FramePlan, manifest, raw_dir: Path) -> RenderedPaths:
        self.rendered.append(plan.name)
        if self.interrupt_at is not None and len(self.rendered) == self.interrupt_at:
            raise KeyboardInterrupt()
        canvas = manifest.canvas
        mode = self.modes.get(plan.name)
        seed = (sum(map(ord, plan.name)) * 7919) % 251
        width = self.body_size + plan.index * 3 + seed % 9
        height = self.body_size + 10 + seed % 7
        body = np.zeros((canvas, canvas, 4), dtype=np.uint8)
        x0, y0 = (canvas - width) // 2, (canvas - height) // 2
        if mode == "wide_body":
            width = 509
            x0 = (canvas - width) // 2
        if mode == "border_body":
            x0, y0 = 0, 0
        if mode != "empty_body":
            body[y0 : y0 + height, x0 : x0 + width] = (seed, 200 - seed % 100, 90, 255)
            body[y0, x0] = (10, 20, 30, 128)  # semi-transparent corner
        body[3, 3] = (9, 9, 9, 0)  # colour under alpha 0 is not preserved
        if mode == "noisy_body":  # faint alpha noise all over the canvas, borders included
            noise = np.arange(canvas * canvas).reshape(canvas, canvas) % 13  # 0 to 12
            empty = body[..., 3] == 0
            body[..., 3] = np.where(empty, noise, body[..., 3]).astype(np.uint8)
        body_path = raw_dir / f"{plan.name}_body.png"
        write_png(body_path, body)

        shadow_path = None
        if manifest.shadow:
            shadow = np.zeros((canvas, canvas, 4), dtype=np.uint8)
            if mode != "empty_shadow":
                sx0, sy0 = (canvas - width) // 2 - 4, y0 + height - 6
                shadow[sy0 : sy0 + 10, sx0 : sx0 + width + 8] = (50, 60, 70, 90)
                shadow[sy0 - 3, sx0] = (50, 60, 70, 3)  # render noise, below 3 %
                if mode == "border_shadow":
                    shadow[canvas - 1, 5] = (0, 0, 0, 200)
            shadow_path = raw_dir / f"{plan.name}_shadow.png"
            write_png(shadow_path, shadow)
        depth = self.depth(plan) if self.depth is not None else None
        return RenderedPaths(body_path, shadow_path, depth)
