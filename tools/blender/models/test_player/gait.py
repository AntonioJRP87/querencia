"""The movement of the test player as pure numbers (spec 008b, T8; RF-30).
Blender only turns these numbers into keyframes (animations.py).

The player walks and runs on two legs, one planted while the other swings. A
planted foot slides backwards along the body at the speed the body advances,
so that it does not slide on the ground: the travel of the foot is solved from
the speed of the game (assets/data/controls_rules.json) and the length of the
cycle. The legs are rigid and swing from the hip, so the travel stays well under
the length of a leg. The arms swing against their leg.
"""
from __future__ import annotations

import json
import math
from dataclasses import dataclass, replace
from pathlib import Path

# The foot maths is the same as the dog's: the offset of a foot at a phase and
# the speed of the planted foot.
from border_collie.gait import GROUND, foot_offset, foot_samples, solve_travel  # noqa: F401

LEG_PHASE = {"leg_l": 0.0, "leg_r": 0.5}
ARM_OF_LEG = {"arm_l": "leg_l", "arm_r": "leg_r"}
LEGS = tuple(LEG_PHASE)  # the feet the CI measures
ZERO = (0.0, 0.0, 0.0)
LEG_LENGTH = 1.0  # tiles from the hip to the sole (layout.py checks it)


@dataclass(frozen=True)
class PlayerGait:
    cycles: int  # cycles (two steps each) in one loop of the animation
    duty: float  # fraction of the cycle a foot is planted
    lift: float  # tiles the foot rises while swinging
    lean: float  # radians the trunk leans forward
    arm_ratio: float  # swing of the hand, as a share of the travel of the foot
    travel: float = 0.0  # tiles a planted foot slides along the body (solved)
    bob: float = 0.0  # tiles the body drops when both feet are planted (solved)


_SHAPES = {
    "walk": PlayerGait(cycles=1, duty=0.6, lift=0.10, lean=0.04, arm_ratio=0.45),
    "run": PlayerGait(cycles=1, duty=0.4, lift=0.22, lean=0.14, arm_ratio=0.60),
}


def controls_speeds(rules_path: Path | str) -> dict[str, float]:
    """The speeds the player is animated for, in tiles per second."""
    rules = json.loads(Path(rules_path).read_text(encoding="utf-8"))
    return {"walk": rules["walkTilesPerSecond"], "run": rules["runTilesPerSecond"]}


def hip_drop(travel: float, length: float = LEG_LENGTH) -> float:
    """How far the hip goes down when a rigid leg of ``length`` has its foot
    ``travel / 2`` from the vertical: the body drops that much at every step."""
    return length * (1.0 - math.cos(math.asin(min(1.0, travel / 2 / length))))


def build_gaits(rules_path: Path | str, frames: dict[str, int]) -> dict[str, PlayerGait]:
    """The gaits of walking and running for animations of ``frames`` source
    frames, with the travel solved from the speeds of the game."""
    from border_collie.gait import SOURCE_FPS

    speeds = controls_speeds(rules_path)
    gaits = {}
    for name, shape in _SHAPES.items():
        cycle = frames[name] / SOURCE_FPS / shape.cycles
        travel = solve_travel(speeds[name], shape, cycle)
        gaits[name] = replace(shape, travel=travel, bob=hip_drop(travel))
    return gaits


def leg_targets(animation: str, u: float, gaits: dict) -> dict[str, tuple[float, float, float]]:
    """Per leg: (along the body, height, share of the travel) of the foot at
    ``u`` in 0..1 of the loop."""
    if animation == "idle":
        return {leg: ZERO for leg in LEG_PHASE}
    gait = gaits[animation]
    targets = {}
    for leg, offset in LEG_PHASE.items():
        dy, dz = foot_offset(u * gait.cycles + offset, gait.travel, gait.duty, gait.lift)
        targets[leg] = (dy, dz, dy / (gait.travel / 2))
    return targets


def arm_targets(animation: str, u: float, gaits: dict) -> dict[str, tuple[float, float]]:
    """Per arm: (along the body, height) of the hand: it goes against its leg."""
    if animation == "idle":
        return {arm: (0.0, 0.0) for arm in ARM_OF_LEG}
    gait = gaits[animation]
    legs = leg_targets(animation, u, gaits)
    return {arm: (-gait.arm_ratio * legs[leg][0], 0.0) for arm, leg in ARM_OF_LEG.items()}


def pose(animation: str, u: float, gaits: dict) -> dict[str, dict[str, tuple]]:
    """Location and rotation (in the local axes of each bone) of the body and
    the head at ``u`` in 0..1 of the loop; u = 1 equals u = 0."""
    if animation == "idle":
        angle = 2 * math.pi * u
        return {
            "body": {"location": (0.0, 0.0, 0.004 * math.sin(angle)), "rotation": (0.01 * math.sin(angle), 0.0, 0.0)},
            "head": {"location": ZERO, "rotation": (0.03 * math.sin(angle), 0.0, 0.05 * math.sin(angle))},
        }
    g = gaits[animation]
    step = 2 * math.pi * g.cycles * u * 2  # two steps per cycle; the feet land at step = 0
    # + about X puts the front of a bone that points to +Y down: a forward lean.
    return {
        "body": {"location": (0.0, 0.0, -g.bob * (1.0 + math.cos(step)) / 2), "rotation": (g.lean, 0.0, 0.0)},
        "head": {"location": ZERO, "rotation": (-0.6 * g.lean, 0.0, 0.0)},
    }
