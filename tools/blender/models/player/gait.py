"""The movement of the player of the game as pure numbers (spec 010b2, T2; RF-5,
RF-20). Blender only turns these numbers into keyframes (animations/).

The player walks, runs and walks tired on two legs, one planted while the other
swings. A planted foot slides backwards along the body at the speed the body
advances, so that it does not slide on the ground: the travel of the foot is
solved from the speed of the game (assets/data/controls_rules.json) and the
length of the cycle. The legs are rigid and swing from the hip. The arms swing
against their leg. The idle breathes and the dig is a stroke that starts and
ends at rest.
"""
from __future__ import annotations

import json
import math
from dataclasses import dataclass, replace
from pathlib import Path

# The foot maths is the same as the dog's: the offset of a foot at a phase and
# the speed of the planted foot.
from border_collie.gait import GROUND, SOURCE_FPS, foot_offset, foot_samples, solve_travel  # noqa: F401

LEG_PHASE = {"leg_l": 0.0, "leg_r": 0.5}
ARM_OF_LEG = {"arm_l": "leg_l", "arm_r": "leg_r"}
LEGS = tuple(LEG_PHASE)  # the feet the CI measures
ZERO = (0.0, 0.0, 0.0)
LEG_LENGTH = 1.0  # tiles from the hip to the sole (layout.py checks it)
GAITS = ("walk", "run", "walk-tired")
SPEED_RULES = {
    "walk": "walkTilesPerSecond",
    "run": "runTilesPerSecond",
    "walk-tired": "walkTiredTilesPerSecond",
}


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
    # Tired: slow, flat steps, the trunk bent and the arms hanging.
    "walk-tired": PlayerGait(cycles=1, duty=0.65, lift=0.05, lean=0.10, arm_ratio=0.25),
}


def controls_speeds(rules_path: Path | str) -> dict[str, float]:
    """The speeds the player is animated for, in tiles per second."""
    rules = json.loads(Path(rules_path).read_text(encoding="utf-8"))
    return {name: rules[rule] for name, rule in SPEED_RULES.items()}


def hip_drop(travel: float, length: float = LEG_LENGTH) -> float:
    """How far the hip goes down when a rigid leg of ``length`` has its foot
    ``travel / 2`` from the vertical: the body drops that much at every step."""
    return length * (1.0 - math.cos(math.asin(min(1.0, travel / 2 / length))))


def build_gaits(rules_path: Path | str, frames: dict[str, int]) -> dict[str, PlayerGait]:
    """The gaits for animations of ``frames`` source frames, with the travel
    solved from the speeds of the game."""
    speeds = controls_speeds(rules_path)
    gaits = {}
    for name, shape in _SHAPES.items():
        cycle = frames[name] / SOURCE_FPS / shape.cycles
        travel = solve_travel(speeds[name], shape, cycle)
        gaits[name] = replace(shape, travel=travel, bob=hip_drop(travel))
    return gaits


def leg_targets(animation: str, u: float, gaits: dict) -> dict[str, tuple[float, float, float]]:
    """Per leg: (along the body, height, share of the travel) of the foot at
    ``u`` in 0..1 of the animation. Only the gaits move the legs."""
    if animation not in gaits:
        return {leg: ZERO for leg in LEG_PHASE}
    gait = gaits[animation]
    targets = {}
    for leg, offset in LEG_PHASE.items():
        dy, dz = foot_offset(u * gait.cycles + offset, gait.travel, gait.duty, gait.lift)
        targets[leg] = (dy, dz, dy / (gait.travel / 2))
    return targets


# ---- the dig: a stroke that starts and ends at rest ------------------------------------

DIG_RAISE = 0.35  # share of the animation spent raising the tool
DIG_STRIKE = 0.55  # the tool lands at this share
DIG_HANDS_BACK = 0.30  # tiles the hands go back when the tool is raised
DIG_HANDS_FRONT = 0.38  # tiles the hands go forward at the blow
DIG_HANDS_UP = 0.18  # tiles the hands rise when the tool is raised
DIG_LEAN = 0.55  # radians of the lean at the blow
DIG_BACK_LEAN = -0.08  # the trunk straightens a little when raising


def _ease(t: float) -> float:
    """0 → 1 with a flat start and end."""
    t = max(0.0, min(1.0, t))
    return (1.0 - math.cos(math.pi * t)) / 2.0


def dig_stroke(u: float) -> float:
    """-1 when the tool is raised, +1 at the blow, 0 at rest (u = 0 and u = 1)."""
    if u < DIG_RAISE:
        return -_ease(u / DIG_RAISE)
    if u < DIG_STRIKE:
        return -1.0 + 2.0 * _ease((u - DIG_RAISE) / (DIG_STRIKE - DIG_RAISE))
    return 1.0 - _ease((u - DIG_STRIKE) / (1.0 - DIG_STRIKE))


def arm_targets(animation: str, u: float, gaits: dict) -> dict[str, tuple[float, float]]:
    """Per arm: (along the body, height) of the hand."""
    if animation == "dig":
        s = dig_stroke(u)
        raised = max(0.0, -s)
        dy = DIG_HANDS_BACK * raised - DIG_HANDS_FRONT * max(0.0, s)
        dz = DIG_HANDS_UP * raised
        return {arm: (dy, dz) for arm in ARM_OF_LEG}
    if animation not in gaits:
        return {arm: (0.0, 0.0) for arm in ARM_OF_LEG}
    gait = gaits[animation]
    legs = leg_targets(animation, u, gaits)
    return {arm: (-gait.arm_ratio * legs[leg][0], 0.0) for arm, leg in ARM_OF_LEG.items()}


def pose(animation: str, u: float, gaits: dict) -> dict[str, dict[str, tuple]]:
    """Location and rotation (in the local axes of each bone) of the body and
    the head at ``u`` in 0..1 of the animation; for a loop u = 1 equals u = 0."""
    if animation == "dig":
        s = dig_stroke(u)
        lean = DIG_LEAN * max(0.0, s) + DIG_BACK_LEAN * max(0.0, -s)
        return {
            "body": {"location": (0.0, 0.0, -0.05 * max(0.0, s)), "rotation": (lean, 0.0, 0.0)},
            "head": {"location": ZERO, "rotation": (-0.5 * lean, 0.0, 0.0)},
        }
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
