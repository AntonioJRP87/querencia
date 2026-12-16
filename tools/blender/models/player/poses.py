"""The 13 gestures of the player as pure numbers (spec 010e, T3; RF-5). Blender
only turns these key poses into keyframes (animations/, T4), as it does with
gait.py for the movements.

Each gesture is a table of key poses (u in 0..1 of the animation, a Pose) and
``pose_at`` blends them with a flat start and end between keys. The rig has
rigid legs that swing from the hip, so the player cannot kneel: a gesture that
reaches low bends the trunk and drops the body a little. The numbers use the
conventions of gait.py: a positive turn about X leans forward / puts the head
down, a hand moves ``dy`` along the body (negative = in front) and ``dz`` up
from where it hangs.

Loops (``sleep``) end on the pose they start from. The gestures that play once
start and end on REST, the pose the idle breathes around, so that they link to
the idle in both directions.

The grip: a gesture that uses a tool holds it with the right hand at GRIP. The
tool (010g) is glued to ``hand_r`` for that grip; the second key of each tool
gesture is exactly the grip, and the work happens from there.
"""
from __future__ import annotations

import math
from dataclasses import dataclass, replace

ZERO = (0.0, 0.0)
GRIP = (-0.28, 0.25)  # (dy, dz) of the right hand holding a tool, in front of the chest
ARM_REACH = 0.585  # tiles of the arm bone (layout.BONES): the hands stay within it
HAND_DZ_MIN, HAND_DZ_MAX = -0.30, 0.50
LEAN_MAX = 0.65  # radians of the trunk
HEAD_MAX = 0.6  # radians of the head
DROP_MAX = 0.12  # tiles the body drops
LIE = math.pi / 2  # radians the whole body turns about the root to lie down on its back
LYING_LIFT = 0.10  # tiles the root rises so that the lying body rests on the ground

LOOPS = {"sleep": True}
GESTURES = (
    "sleep", "sow", "water", "harvest", "gather", "milk", "shear", "brush", "pet", "cook", "eat",
    "talk", "celebrate",
)
TOOL_GESTURES = ("water", "harvest", "gather", "milk", "shear", "brush")
# The only gestures in which a foot leaves the ground.
FEET_OFF_GROUND = ("sleep", "celebrate")


@dataclass(frozen=True)
class Pose:
    lean: float = 0.0  # trunk, about X (+ forward)
    drop: float = 0.0  # tiles the body goes down (negative = up)
    head: float = 0.0  # head, about X (+ down)
    yaw: float = 0.0  # head, about Z
    left: tuple[float, float] = ZERO  # (dy, dz) of the left hand
    right: tuple[float, float] = ZERO
    lie: float = 0.0  # turn of the whole body about the root
    lift: float = 0.0  # tiles the root rises (jumps, and lying down)


REST = Pose()


def _wave(u0: float, u1: float, count: int, make) -> list[tuple[float, Pose]]:
    """``count`` full back-and-forth strokes between u0 and u1: make(phase) with
    phase 0..1 inside a stroke, keyed at every quarter. The key at u0 is the
    caller's (the grip); the strokes start from the next one."""
    keys = []
    for i in range(1, count * 4):
        keys.append((u0 + (u1 - u0) * i / (count * 4), make((i % 4) / 4)))
    keys.append((u1, make(0.0)))
    return keys


def _swing(phase: float) -> float:
    """0 → 1 → 0 over a stroke."""
    return (1.0 - math.cos(2 * math.pi * phase)) / 2.0


_GRIPPED = Pose(right=GRIP)

KEYS: dict[str, tuple[tuple[float, Pose], ...]] = {
    # Lies on its back and breathes: the hands rest on the chest.
    "sleep": (
        (0.0, Pose(lie=LIE, lift=LYING_LIFT, head=0.02, left=(-0.12, 0.30), right=(-0.12, 0.30))),
        (0.5, Pose(lie=LIE, lift=LYING_LIFT, lean=0.02, head=-0.02, left=(-0.12, 0.33), right=(-0.12, 0.33))),
        (1.0, Pose(lie=LIE, lift=LYING_LIFT, head=0.02, left=(-0.12, 0.30), right=(-0.12, 0.30))),
    ),
    # Bends down, throws the seed with the right hand and straightens.
    "sow": (
        (0.0, REST),
        (0.25, Pose(lean=0.40, drop=0.04, head=0.20, right=(0.05, 0.05))),
        (0.55, Pose(lean=0.45, drop=0.05, head=0.25, right=(-0.45, -0.10))),
        (0.75, Pose(lean=0.30, drop=0.03, head=0.20, right=(-0.30, -0.10))),
        (1.0, REST),
    ),
    # Lifts the can in front, tips it and puts it down.
    "water": (
        (0.0, REST),
        (0.2, _GRIPPED),
        (0.45, Pose(lean=0.12, head=0.2, right=(-0.40, 0.42))),
        (0.75, Pose(lean=0.12, head=0.2, right=(-0.40, 0.38))),
        (0.9, _GRIPPED),
        (1.0, REST),
    ),
    # Reaches out with the sickle, cuts towards the body and straightens.
    "harvest": (
        (0.0, REST),
        (0.2, _GRIPPED),
        (0.4, Pose(lean=0.30, head=0.15, right=(-0.45, 0.22))),
        (0.65, Pose(lean=0.35, drop=0.03, head=0.15, right=(-0.12, 0.38))),
        (0.85, _GRIPPED),
        (1.0, REST),
    ),
    # Bends over, picks up with both hands and brings the basket to the chest.
    "gather": (
        (0.0, REST),
        (0.2, Pose(lean=0.15, right=GRIP, left=(-0.20, 0.15))),
        (0.45, Pose(lean=0.55, drop=0.08, head=0.25, right=(-0.35, -0.20), left=(-0.35, -0.20))),
        (0.75, Pose(lean=0.15, head=0.1, right=(-0.25, 0.25), left=(-0.25, 0.25))),
        (1.0, REST),
    ),
    # Sits forward and alternates the hands, two squeezes each.
    "milk": (
        (0.0, REST),
        (0.15, Pose(lean=0.30, drop=0.08, head=0.20, right=GRIP, left=(-0.30, 0.0))),
        *_wave(0.15, 0.85, 2, lambda p: Pose(
            lean=0.30, drop=0.08, head=0.20,
            right=(GRIP[0], GRIP[1] - 0.14 * _swing(p)), left=(-0.30, 0.14 * _swing(p)),
        )),
        (1.0, REST),
    ),
    # Holds the shears out and snips three times.
    "shear": (
        (0.0, REST),
        (0.15, Pose(lean=0.30, head=0.2, right=GRIP)),
        *_wave(0.15, 0.85, 3, lambda p: Pose(
            lean=0.30, head=0.2, right=(-0.35 - 0.04 * _swing(p), 0.10 + 0.06 * _swing(p)),
        )),
        (1.0, REST),
    ),
    # Brushes with two long strokes.
    "brush": (
        (0.0, REST),
        (0.15, Pose(lean=0.25, head=0.15, right=GRIP)),
        *_wave(0.15, 0.85, 2, lambda p: Pose(
            lean=0.25, head=0.15, right=(-0.20 - 0.25 * _swing(p), 0.05),
        )),
        (1.0, REST),
    ),
    # Bends towards the animal and strokes it twice.
    "pet": (
        (0.0, REST),
        (0.2, Pose(lean=0.40, drop=0.04, head=0.20, right=(-0.35, -0.05))),
        *_wave(0.2, 0.8, 2, lambda p: Pose(
            lean=0.40, drop=0.04, head=0.20, right=(-0.35 - 0.06 * _swing(p), -0.05 + 0.05 * _swing(p)),
        )),
        (1.0, REST),
    ),
    # Stirs with the right hand, two turns, looking at the pot.
    "cook": (
        (0.0, REST),
        (0.15, Pose(lean=0.10, head=0.20, right=(-0.32, 0.18))),
        (0.325, Pose(lean=0.10, head=0.22, right=(-0.24, 0.24))),
        (0.5, Pose(lean=0.10, head=0.20, right=(-0.32, 0.30))),
        (0.675, Pose(lean=0.10, head=0.22, right=(-0.40, 0.24))),
        (0.85, Pose(lean=0.10, head=0.20, right=(-0.32, 0.18))),
        (1.0, REST),
    ),
    # Two bites: the hand goes to the mouth and the head dips.
    "eat": (
        (0.0, REST),
        (0.15, Pose(head=0.05, right=(-0.18, 0.50))),
        (0.30, Pose(head=0.18, right=(-0.12, 0.50))),
        (0.45, Pose(head=0.05, right=(-0.18, 0.40))),
        (0.60, Pose(head=0.18, right=(-0.12, 0.50))),
        (0.80, Pose(head=0.05, right=(-0.18, 0.45))),
        (1.0, REST),
    ),
    # Nods and gestures with the hands, one at a time.
    "talk": (
        (0.0, REST),
        (0.25, Pose(head=0.10, yaw=0.12, right=(-0.25, 0.30))),
        (0.5, Pose(head=-0.05, yaw=-0.10, left=(-0.25, 0.28), right=(-0.10, 0.10))),
        (0.75, Pose(head=0.10, yaw=0.06, right=(-0.22, 0.26))),
        (1.0, REST),
    ),
    # Crouches a little, jumps with both arms up and lands.
    "celebrate": (
        (0.0, REST),
        (0.2, Pose(lean=0.12, drop=0.06, left=(0.05, 0.05), right=(0.05, 0.05))),
        (0.45, Pose(lean=-0.10, head=-0.10, lift=0.14, left=(-0.05, 0.50), right=(-0.05, 0.50))),
        (0.7, Pose(lean=-0.05, head=-0.05, lift=0.04, left=(-0.05, 0.46), right=(-0.05, 0.46))),
        (0.85, Pose(lean=0.10, drop=0.05, left=(0.0, 0.10), right=(0.0, 0.10))),
        (1.0, REST),
    ),
}


def _ease(t: float) -> float:
    return (1.0 - math.cos(math.pi * max(0.0, min(1.0, t)))) / 2.0


def _mix(a: Pose, b: Pose, t: float) -> Pose:
    def num(x, y):
        return x + (y - x) * t

    def pair(x, y):
        return (num(x[0], y[0]), num(x[1], y[1]))

    return Pose(
        num(a.lean, b.lean), num(a.drop, b.drop), num(a.head, b.head), num(a.yaw, b.yaw),
        pair(a.left, b.left), pair(a.right, b.right), num(a.lie, b.lie), num(a.lift, b.lift),
    )


def pose_at(name: str, u: float) -> Pose:
    """The pose of gesture ``name`` at ``u`` in 0..1 of the animation. For a
    loop, u = 1 equals u = 0."""
    keys = KEYS[name]
    u = max(0.0, min(1.0, u))
    for (u0, a), (u1, b) in zip(keys, keys[1:]):
        if u <= u1:
            return _mix(a, b, _ease((u - u0) / (u1 - u0)))
    return keys[-1][1]


def trunk_pose(name: str, u: float) -> dict[str, dict[str, tuple]]:
    """The body, the head and the root at ``u`` as location and rotation in the
    local axes of the bones (the same layout as gait.pose, plus the root; the body and the head
    point to +Y, the root to +Z).
    The root never travels in a jump (an animation stays in place): a jump
    lifts the body and the legs (see ``leg_targets``); lying down lifts the root."""
    p = pose_at(name, u)
    lying = p.lie > 0
    jump = 0.0 if lying else p.lift
    return {
        # a turn about X of -90 degrees lays the player on its back (the front looks up)
        # The root bone points up (+Z), so its local Y is the world Z: the lift goes along Y.
        "root": {"location": (0.0, p.lift if lying else 0.0, 0.0), "rotation": (-p.lie, 0.0, 0.0)},
        "body": {"location": (0.0, 0.0, jump - p.drop), "rotation": (p.lean, 0.0, 0.0)},
        "head": {"location": (0.0, 0.0, 0.0), "rotation": (p.head, 0.0, p.yaw)},
    }


def leg_targets(name: str, u: float) -> dict[str, tuple[float, float, float]]:
    """Per leg: (along the body, height, 0) of the foot, as gait.leg_targets:
    the feet go up with the body in a jump and stay still otherwise."""
    p = pose_at(name, u)
    height = 0.0 if p.lie > 0 else p.lift
    return {"leg_l": (0.0, height, 0.0), "leg_r": (0.0, height, 0.0)}


def arm_targets(name: str, u: float) -> dict[str, tuple[float, float]]:
    """Per arm: (along the body, height) of the hand, as gait.arm_targets."""
    p = pose_at(name, u)
    return {"arm_l": p.left, "arm_r": p.right}
