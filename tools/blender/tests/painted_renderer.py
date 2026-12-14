"""A renderer that paints textured bodies, for the tests of the vertical slice
checks: unlike FakeRenderer's plain rectangles they pass the quality checks."""
from pathlib import Path

import numpy as np

from sprite_export.pipeline import FramePlan, RenderedPaths, SceneInfo
from sprite_export.png_io import write_png


class PaintedRenderer:
    """Draws a textured body with a soft edge of its own colour. ``loop`` is
    "smooth" (the base colour follows a sine, so the end joins the start),
    "jerk" (a ramp: the end is far from the start) or "still" (no change)."""

    def __init__(self, loop="smooth", source_fps=24.0, size=(120, 80), flat=False,
                 outline=None, flat_after_first=False, empty=None, depth=None):
        """``flat``: a plain body; ``outline``: grey level of the edge ring
        (None = the colour of the body); ``flat_after_first``: only the first
        frame of each animation is textured; ``empty``: a function of the plan,
        true for the frames that are not seen (spec 010); ``depth``: a function
        of the plan that gives the depth of each frame."""
        self.empty = empty
        self.depth = depth
        self.flat = flat
        self.outline = outline
        self.flat_after_first = flat_after_first
        self.loop = loop
        self.source_fps = source_fps
        self.size = size

    def prepare(self, manifest):
        half = manifest.canvas / 2
        return SceneInfo(self.source_fps, (half, half))

    def render(self, plan: FramePlan, manifest, raw_dir: Path) -> RenderedPaths:
        canvas = manifest.canvas
        spec = plan.animation
        phase = (plan.source_frame - spec.start) / (spec.end - spec.start + 1)
        if self.loop == "smooth":
            base = 110 + 12 * np.sin(2 * np.pi * phase)
        elif self.loop == "jerk":
            base = 90 + 60 * phase
        else:
            base = 110.0
        width, height = self.size
        x0, y0 = (canvas - width) // 2, (canvas - height) // 2
        rng = np.random.default_rng(sum(map(ord, plan.direction)))  # same texture in every frame
        texture = rng.integers(-12, 13, size=(height, width, 3))
        if self.flat or (self.flat_after_first and plan.index > 0):
            texture = np.zeros_like(texture)
        rgb = np.clip(base + texture + np.array([8, 0, -8]), 5, 250).astype(np.uint8)
        body = np.zeros((canvas, canvas, 4), dtype=np.uint8)
        body[y0 : y0 + height, x0 : x0 + width, :3] = rgb
        body[y0 : y0 + height, x0 : x0 + width, 3] = 255
        # a soft edge of one pixel painted like the body itself
        ring = np.zeros((canvas, canvas), dtype=bool)
        ring[y0 - 1 : y0 + height + 1, x0 - 1 : x0 + width + 1] = True
        ring[y0 : y0 + height, x0 : x0 + width] = False
        body[ring, :3] = int(base) + 8 if self.outline is None else self.outline
        body[ring, 3] = 128
        if self.empty is not None and self.empty(plan):
            body[...] = 0
        path = Path(raw_dir) / f"{plan.name}_body.png"
        write_png(path, body)
        depth = self.depth(plan) if self.depth is not None else None
        return RenderedPaths(path, None, depth)
