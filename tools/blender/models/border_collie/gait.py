"""The movement of the border collie as pure numbers (spec 007b, T12; RF-12,
RF-13, RF-15). Blender only turns these numbers into keyframes
(animations.py).

The dog trots: each diagonal pair of legs moves together. A planted foot slides
backwards along the body at the speed the body advances, so that it does not
slide on the ground; the travel of the foot is solved from the speed of the
game (assets/data/controls_rules.json) and the length of the cycle. The legs
are rigid and swing from the hip (animations.py), so the travel of the foot must
stay well under the length of a leg.
"""
from __future__ import annotations

import json
import math
from dataclasses import dataclass, replace
from pathlib import Path

from sprite_export import model_measure

SOURCE_FPS = 24
SAMPLES_PER_FRAME = 8  # the Blender check samples each source frame this many times
GROUND = 0.02  # tiles; the same as quality.stance_height_tiles
LEG_PHASE = {"leg_fl": 0.0, "leg_br": 0.0, "leg_fr": 0.5, "leg_bl": 0.5}
ZERO = (0.0, 0.0, 0.0)


@dataclass(frozen=True)
class Gait:
    cycles: int  # trot cycles in one loop of the animation
    duty: float  # fraction of the cycle a foot is planted
    lift: float  # tiles the foot rises while swinging
    bob: float  # tiles the body goes up and down
    pitch: float  # radians the body rocks
    head: float  # radians the head nods against the body
    tail: float  # radians the tail sways
    travel: float = 0.0  # tiles a planted foot slides along the body


_SHAPES = {
    "walk": Gait(cycles=2, duty=0.45, lift=0.09, bob=0.008, pitch=0.03, head=0.05, tail=0.20),
    "run": Gait(cycles=2, duty=0.35, lift=0.12, bob=0.020, pitch=0.06, head=0.06, tail=0.30),
}


def controls_speeds(rules_path: Path | str) -> dict[str, float]:
    """The speeds the dog is animated for, in tiles per second.

    It walks like the player (``walkTilesPerSecond``) and its run is the speed at
    which it goes back to the player (``dogTilesPerSecond``): the dog does not
    run at the running speed of the player, it is a little faster (spec 008,
    RF-14).
    """
    rules = json.loads(Path(rules_path).read_text(encoding="utf-8"))
    return {"walk": rules["walkTilesPerSecond"], "run": rules["dogTilesPerSecond"]}


def foot_offset(phase: float, travel: float, duty: float, lift: float) -> tuple[float, float]:
    """Where the foot is, from its resting place: (along the body, height).

    The phase 0 is the moment the foot lands. Along the body, + is backwards.
    """
    phase %= 1.0
    if phase < duty:
        return (-travel / 2 + travel * phase / duty, 0.0)
    u = (phase - duty) / (1.0 - duty)
    return (travel / 2 - travel * (1.0 - math.cos(math.pi * u)) / 2, lift * math.sin(math.pi * u))


def foot_samples(gait: Gait, cycle_seconds: float, leg_phase: float, cycles: int = 2):
    """(seconds, along the body, height) of one foot, sampled like the check."""
    step = 1.0 / (SOURCE_FPS * SAMPLES_PER_FRAME)
    total = cycles * cycle_seconds
    count = round(total / step)
    samples = []
    for i in range(count + 1):
        t = i * step
        dy, dz = foot_offset(t / cycle_seconds + leg_phase, gait.travel, gait.duty, gait.lift)
        samples.append((t, dy, dz))
    return samples


def solve_travel(speed: float, shape: Gait, cycle_seconds: float) -> float:
    """The travel that makes the measured speed of the planted foot ``speed``."""
    unit = model_measure.stance_speed(
        foot_samples(replace(shape, travel=1.0), cycle_seconds, 0.0), GROUND
    )
    return speed / unit


def build_gaits(rules_path: Path | str, frames: dict[str, int]) -> dict[str, Gait]:
    """The gaits of walking and running for animations of ``frames`` source
    frames, with the travel solved from the speeds of the game."""
    speeds = controls_speeds(rules_path)
    gaits = {}
    for name, shape in _SHAPES.items():
        cycle = frames[name] / SOURCE_FPS / shape.cycles
        gaits[name] = replace(shape, travel=solve_travel(speeds[name], shape, cycle))
    return gaits


def leg_targets(animation: str, u: float, gaits: dict[str, Gait]) -> dict[str, tuple[float, float, float]]:
    """Per leg: (along the body, height, share of the travel) of the foot at
    ``u`` in 0..1 of the loop. The leg swings from the hip to put the foot there."""
    if animation == "idle":
        return {leg: ZERO for leg in LEG_PHASE}
    gait = gaits[animation]
    targets = {}
    for leg, offset in LEG_PHASE.items():
        dy, dz = foot_offset(u * gait.cycles + offset, gait.travel, gait.duty, gait.lift)
        targets[leg] = (dy, dz, dy / (gait.travel / 2))
    return targets


def pose(animation: str, u: float, gaits: dict[str, Gait]) -> dict[str, dict[str, tuple]]:
    """Location and rotation (in the local axes of each bone) of the body, the
    head and the tail at ``u`` in 0..1 of the loop; u = 1 equals u = 0."""
    if animation == "idle":
        angle = 2 * math.pi * u
        return {
            "body": {"location": (0.0, 0.0, 0.006 * math.sin(2 * angle)), "rotation": ZERO},
            "head": {"location": ZERO, "rotation": (0.05 * math.sin(angle), 0.0, 0.08 * math.sin(angle))},
            "tail": {"location": ZERO, "rotation": (0.0, 0.0, 0.25 * math.sin(angle))},
        }
    g = gaits[animation]
    cycle = 2 * math.pi * g.cycles * u
    return {
        "body": {
            "location": (0.0, 0.0, g.bob * math.cos(2 * cycle)),
            "rotation": (g.pitch * math.sin(2 * cycle), 0.0, 0.0),
        },
        "head": {"location": ZERO, "rotation": (-0.8 * g.head * math.sin(2 * cycle), 0.0, 0.0)},
        "tail": {"location": ZERO, "rotation": (0.0, 0.0, g.tail * math.sin(cycle))},
    }
