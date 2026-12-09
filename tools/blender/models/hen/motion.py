"""The movement of the hen as pure numbers (spec 007b, T16; RF-12, RF-13,
RF-14): the pose of the body, head, tail and wings, and where each foot goes,
at ``u`` in 0..1 of the loop (u = 1 equals u = 0). animations.py turns them
into keyframes. There is no speed of the hen in controls_rules: the speed its
walk implies is only recorded (implied_walk_speed)."""
import math

from hen import layout

ZERO = (0.0, 0.0, 0.0)
WALK_CYCLES = 2  # steps of each foot in the clip
WALK_DUTY = 0.6  # share of the cycle with the foot on the floor
WALK_TRAVEL = 0.07  # tiles the planted foot goes back
WALK_LIFT = 0.035
PECKS = 2
# The pitch (nose down, radians) and the drop (tiles) of the body, and the
# pitch of the head, at the bottom of a peck.
PECK_BODY_PITCH, PECK_BODY_DROP, PECK_HEAD_PITCH = 0.75, 0.09, 0.85
LEAN_BODY_PITCH, LEAN_HEAD_PITCH = 0.12, 0.15

_BODY = next(b for b in layout.BONES if b.name == "body")
_HEAD = next(b for b in layout.BONES if b.name == "head")
_BEAK = layout.MARKERS["Beak"]


def _peck(u: float) -> float:
    """0 with the head up, 1 at the bottom of a peck: PECKS smooth dips."""
    return 0.5 - 0.5 * math.cos(2 * math.pi * PECKS * u)


def pose(animation: str, u: float) -> dict[str, dict[str, tuple]]:
    """Location and rotation (local axes of each bone) of the moving bones."""
    angle = 2 * math.pi * u
    pose_ = {name: {"location": ZERO, "rotation": ZERO} for name in ("body", "head", "tail", "wing_l", "wing_r")}
    if animation == "idle":
        pose_["body"] = {"location": (0.0, 0.0, 0.004 * math.sin(2 * angle)), "rotation": ZERO}
        pose_["head"] = {"location": ZERO, "rotation": (0.06 * math.sin(2 * angle), 0.0, 0.2 * math.sin(angle))}
        pose_["tail"] = {"location": ZERO, "rotation": (0.0, 0.0, 0.05 * math.sin(angle))}
    elif animation == "walk":
        cycle = 2 * math.pi * WALK_CYCLES * u
        pose_["body"] = {"location": (0.0, 0.0, 0.006 * math.cos(2 * cycle)), "rotation": (0.03 * math.sin(2 * cycle), 0.0, 0.0)}
        # the head goes forward and back with each step
        pose_["head"] = {"location": (0.0, -0.015 * math.cos(2 * cycle), 0.0), "rotation": (0.05 * math.sin(2 * cycle), 0.0, 0.0)}
        pose_["tail"] = {"location": ZERO, "rotation": (0.0, 0.0, 0.1 * math.sin(cycle))}
        pose_["wing_l"] = {"location": ZERO, "rotation": (0.0, 0.0, 0.03 * math.sin(2 * cycle))}
        pose_["wing_r"] = {"location": ZERO, "rotation": (0.0, 0.0, -0.03 * math.sin(2 * cycle))}
    elif animation == "eat":
        peck = _peck(u)
        pose_["body"] = {
            "location": (0.0, 0.0, -PECK_BODY_DROP * peck),
            "rotation": (LEAN_BODY_PITCH + (PECK_BODY_PITCH - LEAN_BODY_PITCH) * peck, 0.0, 0.0),
        }
        pose_["head"] = {
            "location": ZERO,
            "rotation": (LEAN_HEAD_PITCH + (PECK_HEAD_PITCH - LEAN_HEAD_PITCH) * peck, 0.0, 0.0),
        }
        pose_["tail"] = {"location": ZERO, "rotation": (-0.15 * peck, 0.0, 0.0)}
    else:
        raise ValueError(f"Animación desconocida: {animation}")
    return pose_


def _foot(u: float):
    """(back travel in 0..1 of WALK_TRAVEL relative offset, lift, planted) of a foot at ``u``."""
    u %= 1.0
    if u < WALK_DUTY:  # planted: goes from the front to the back at constant speed
        return WALK_TRAVEL * (0.5 - u / WALK_DUTY), 0.0, 1.0
    s = (u - WALK_DUTY) / (1.0 - WALK_DUTY)  # swinging: comes forward, lifted
    return WALK_TRAVEL * (-0.5 + s), WALK_LIFT * math.sin(math.pi * s), 0.0


def leg_targets(animation: str, u: float) -> dict[str, tuple[float, float, float]]:
    """(dy, dz, planted) of each foot from where it rests: along the body (+ Y
    is towards the tail), up from the floor, and 1.0 when it is on the floor."""
    if animation != "walk":
        return {"leg_l": (0.0, 0.0, 1.0), "leg_r": (0.0, 0.0, 1.0)}
    phase = WALK_CYCLES * u
    return {"leg_l": _foot(phase), "leg_r": _foot(phase + 0.5)}


def _turn(point, pivot, angle):
    """``point`` turned about ``pivot`` by ``angle`` about X (positive = nose down)."""
    y, z = point[1] - pivot[1], point[2] - pivot[2]
    c, s = math.cos(angle), math.sin(angle)
    return (point[0], pivot[1] + y * c - z * s, pivot[2] + y * s + z * c)


def beak_height(animation: str, u: float) -> float:
    """The height of the tip of the beak above the floor at ``u``."""
    pose_ = pose(animation, u)
    head, body = pose_["head"], pose_["body"]
    point = tuple(c + d for c, d in zip(_BEAK, head["location"]))
    point = _turn(point, tuple(c + d for c, d in zip(_HEAD.head, head["location"])), head["rotation"][0])
    point = _turn(point, _BODY.head, body["rotation"][0])
    return point[2] + body["location"][2]


def implied_walk_speed() -> float:
    """Tiles per second of the planted foot of the walk (recorded, not checked)."""
    stance = WALK_DUTY * layout.DURATION_SECONDS["walk"] / WALK_CYCLES
    return WALK_TRAVEL / stance
