"""Measurements of a generated model from the points the Blender script reads
(spec 007b, T11; RF-1, RF-3, RF-8, RF-9). Pure arithmetic: the script in
ci/model_checks.py only collects the points."""
from __future__ import annotations

import hashlib
import json
import math
from typing import Mapping, Sequence

from .config import Config
from .quality import CheckResult, ratio_in_range

Point = tuple[float, float, float]
_HASH_DIGITS = 6  # a micro-tile: below it Blender and the platform may differ


def dog_measures(points: Mapping[str, Point], floor_z: float) -> dict[str, float]:
    """Height at the withers, head over trunk and elbow over withers height.

    ``points`` has ``withers``, ``chest``, ``rump``, ``nape``, ``nose`` and
    ``elbow``. The trunk is the distance from the chest to the rump and the
    head the one from the nape to the nose, both in three dimensions.
    """
    height = points["withers"][2] - floor_z
    if height <= 0:
        raise ValueError("La altura a la cruz debe ser positiva.")
    trunk = math.dist(points["chest"], points["rump"])
    if trunk <= 0:
        raise ValueError("El tronco debe tener longitud (pecho y grupa coinciden).")
    return {
        "height": height,
        "head_ratio": math.dist(points["nape"], points["nose"]) / trunk,
        "leg_ratio": (points["elbow"][2] - floor_z) / height,
    }


def origin_offset(low: Point, high: Point) -> float:
    """How far the origin is from the centre of the base on the floor: the
    worst of the centre of the bounding box in X and Y and its lowest Z."""
    return max(abs(low[0] + high[0]) / 2, abs(low[1] + high[1]) / 2, abs(low[2]))


def _origin_check(offset: float, config: Config) -> CheckResult:
    tolerance = config.origin_tolerance_tiles
    ok = offset <= tolerance
    details = (
        ()
        if ok
        else (f"El origen está a {offset:.3g} tiles del centro de la base; el máximo es {tolerance}.",)
    )
    return CheckResult("origin_offset", ok, offset, tolerance, details)


def dog_checks(measures: Mapping[str, float], offset: float, config: Config) -> list[CheckResult]:
    """The checks of the dog against the ranges of the configuration."""
    quality = config.quality
    return [
        ratio_in_range("dog_height", measures["height"], quality.dog_height_tiles),
        ratio_in_range("dog_head_ratio", measures["head_ratio"], quality.dog_head_ratio),
        ratio_in_range("dog_leg_ratio", measures["leg_ratio"], quality.dog_leg_ratio),
        _origin_check(offset, config),
    ]


def hen_measures(points: Mapping[str, Point], floor_z: float) -> dict[str, float]:
    """The height of the hen standing, crest included: the marker ``crest`` is
    the highest point of the model."""
    height = points["crest"][2] - floor_z
    if height <= 0:
        raise ValueError("La altura de la gallina debe ser positiva.")
    return {"height": height}


def hen_checks(measures: Mapping[str, float], offset: float, config: Config) -> list[CheckResult]:
    """The checks of the hen against the ranges of the configuration."""
    return [
        ratio_in_range("hen_height", measures["height"], config.quality.hen_height_tiles),
        _origin_check(offset, config),
    ]


def player_measures(points: Mapping[str, Point], floor_z: float) -> dict[str, float]:
    """The height of the player standing: the marker ``crown`` is the highest
    point of the model (the top of the hair)."""
    height = points["crown"][2] - floor_z
    if height <= 0:
        raise ValueError("La altura del jugador debe ser positiva.")
    return {"height": height}


def player_checks(measures: Mapping[str, float], offset: float, config: Config) -> list[CheckResult]:
    """The checks of the test player: 2 tiles high and the origin at the centre
    of its base. Only the shape; the rest are the generic checks of the images."""
    return [
        ratio_in_range("player_height", measures["height"], config.quality.player_height_tiles),
        _origin_check(offset, config),
    ]


# The speeds of the game that each animation of movement of the player follows
# (spec 010, RF-20), by the name of the rule in controls_rules.json.
PLAYER_STRIDE_RULES = {
    "walk": "walkTilesPerSecond",
    "run": "runTilesPerSecond",
    "walk-tired": "walkTiredTilesPerSecond",
}


def player_stride_targets(controls_rules: Mapping[str, object]) -> dict[str, float]:
    """The speed of each animation of movement, from controls_rules.json."""
    targets = {}
    for animation, rule in PLAYER_STRIDE_RULES.items():
        value = controls_rules.get(rule)
        if isinstance(value, bool) or not isinstance(value, (int, float)) or value <= 0:
            raise ValueError(f"controls_rules.json no tiene una velocidad válida en {rule}.")
        targets[animation] = float(value)
    return targets


def player_layer_measures(points: Mapping[str, Point], floor_z: float) -> dict[str, float]:
    """The measures of the body layer standing (spec 010, RF-7): its height,
    from the marker ``crown`` (the top of the head, without hair) to the
    floor, and that height in heads (from ``crown`` to ``chin``)."""
    crown, chin = points["crown"][2], points["chin"][2]
    height = crown - floor_z
    head = crown - chin
    if height <= 0 or head <= 0:
        raise ValueError("La coronilla debe estar por encima del suelo y de la barbilla.")
    return {"height": height, "heads": height / head}


def player_layer_checks(
    measures: Mapping[str, float],
    offset: float,
    leg_speeds: Mapping[str, Mapping[str, float]],
    targets: Mapping[str, float],
    config: Config,
) -> list[CheckResult]:
    """The checks of the body of the player (spec 010):
    - height of 2 tiles ± 5 % (RF-7, blocks);
    - proportion of 7 heads (RF-7, only informs: it is always OK);
    - the origin at the centre of its base;
    - the stride of each animation of movement within ± 10 % of the speed of
      the game (RF-20, blocks); a missing one fails."""
    quality = config.quality
    heads = measures["heads"]
    results = [
        ratio_in_range("player_height", measures["height"], quality.player_height_tiles),
        CheckResult(
            "player_heads",
            True,
            heads,
            quality.player_heads,
            (f"Mide {heads:.2f} cabezas y la guía pide {quality.player_heads:g}: solo se informa.",),
        ),
        _origin_check(offset, config),
    ]
    for animation, target in targets.items():
        speeds = leg_speeds.get(animation)
        if not speeds:
            results.append(
                CheckResult(
                    f"{animation}_stride", False, 0, target,
                    (f"No se ha medido la zancada de {animation}.",),
                )
            )
            continue
        results.append(stride_check(animation, speeds, target, quality.stride_speed_tolerance))
    return results


def hue_degrees(color: Sequence[float]) -> float:
    """The hue of an RGB colour in degrees (0 to 360). A grey has none."""
    r, g, b = color
    high, low = max(color), min(color)
    if high - low < 1e-9:
        raise ValueError("Un gris no tiene tono.")
    if high == r:
        hue = ((g - b) / (high - low)) % 6
    elif high == g:
        hue = (b - r) / (high - low) + 2
    else:
        hue = (r - g) / (high - low) + 4
    return hue * 60.0


def hue_distance(a: float, b: float) -> float:
    """The distance between two hues, going round the circle."""
    gap = abs(a - b) % 360.0
    return min(gap, 360.0 - gap)


def plumage_hue_check(
    colors: Sequence[Sequence[float]], base: Sequence[float], config: Config
) -> CheckResult:
    """Every colour of the plumage keeps the hue of ``base`` within the
    tolerance (RF-7: one natural colour, only the brightness changes). The
    value is the largest distance found."""
    if not colors:
        raise ValueError("No hay colores del plumaje que comprobar.")
    base_hue = hue_degrees(base)
    worst = max(hue_distance(base_hue, hue_degrees(color)) for color in colors)
    limit = config.quality.plumage_hue_degrees
    details = () if worst <= limit else (f"Un color del plumaje se aparta {worst:.1f}° del tono base.",)
    return CheckResult("plumage_hue", worst <= limit, worst, limit, details)


def shape_checks(
    model_type: str, markers: Mapping[str, Point], low: Point, high: Point, config: Config
) -> list[CheckResult]:
    """The checks of the shape of a model, chosen by its type: ``dog`` or
    ``farm_animal`` (the hen) or ``player`` (the test player). ``low`` and ``high`` are the corners of the
    bounding box of its meshes."""
    offset = origin_offset(low, high)
    if model_type == "dog":
        return dog_checks(dog_measures(markers, low[2]), offset, config)
    if model_type == "farm_animal":
        return hen_checks(hen_measures(markers, low[2]), offset, config)
    if model_type == "player":
        return player_checks(player_measures(markers, low[2]), offset, config)
    raise ValueError(f"No hay comprobaciones de forma para el tipo {model_type!r}.")


def geometry_hash(objects: Mapping[str, Sequence[Point]]) -> str:
    """A fingerprint of the geometry: object names and point positions rounded
    to a micro-tile, independent of the order of the objects."""
    digest = hashlib.sha256()
    for name in sorted(objects):
        digest.update(name.encode("utf-8") + b"\0")
        for point in objects[name]:
            digest.update(
                ",".join(f"{round(c, _HASH_DIGITS) + 0.0:.{_HASH_DIGITS}f}" for c in point).encode()
                + b";"
            )
    return digest.hexdigest()


# ---- animation measurements (spec 007b, T12; RF-12, RF-13, RF-15) ----------------


def stance_speed(samples: Sequence[tuple[float, float, float]], ground: float) -> float:
    """The speed of a planted foot in the space of the body.

    ``samples`` are (time in seconds, position along the body, height above the
    floor) in time order. The foot is planted while its height is at most
    ``ground``. The speed is the travel of the first planted run that does not
    touch either end of the samples (so it is complete) over its duration: the
    speed at which the body must move for the foot not to slide.
    """
    count = len(samples)
    index = 0
    while index < count:
        if samples[index][2] > ground:
            index += 1
            continue
        end = index
        while end + 1 < count and samples[end + 1][2] <= ground:
            end += 1
        if index > 0 and end < count - 1 and end > index:
            seconds = samples[end][0] - samples[index][0]
            return abs(samples[end][1] - samples[index][1]) / seconds
        index = end + 1
    raise ValueError("No hay ningún apoyo completo del pie: el pie no llega a posarse en el suelo.")


def stride_check(
    animation: str, leg_speeds: Mapping[str, float], target: float, tolerance: float
) -> CheckResult:
    """Every leg moves at the speed of the game, within ``tolerance`` (a
    fraction), so that the feet do not slide."""
    low, high = target * (1 - tolerance), target * (1 + tolerance)
    worst = max(leg_speeds, key=lambda leg: abs(leg_speeds[leg] - target))
    value = leg_speeds[worst]
    bad = sorted(leg for leg, speed in leg_speeds.items() if not low <= speed <= high)
    details = tuple(
        f"{leg} avanza a {leg_speeds[leg]:.3g} tiles/s y se esperan entre {low:.3g} y {high:.3g}."
        for leg in bad
    )
    return CheckResult(f"{animation}_stride", not bad, value, low if value < target else high, details)


def duration_check(
    animation: str, frames: int, seconds: float, fps: int, tolerance: float
) -> CheckResult:
    """The animation lasts ``seconds`` within ``tolerance`` source frames."""
    nominal = seconds * fps
    ok = abs(frames - nominal) <= tolerance + 1e-9
    details = (
        ()
        if ok
        else (f"Tiene {frames} fotogramas de origen y se esperan {nominal:.3g} ± {tolerance:g}.",)
    )
    return CheckResult(f"{animation}_duration", ok, frames, nominal, details)


def loop_closed_check(
    animation: str,
    first: Sequence[Point],
    last: Sequence[Point],
    tolerance: float,
) -> CheckResult:
    """The pose after the last frame equals the first one: no point of the
    skeleton differs by more than ``tolerance`` tiles."""
    if len(first) != len(last):
        raise ValueError("Las dos poses deben tener los mismos puntos.")
    worst = max(
        (abs(a - b) for p, q in zip(first, last) for a, b in zip(p, q)), default=0.0
    )
    ok = worst <= tolerance
    details = () if ok else (f"El bucle no cierra: un punto difiere {worst:.3g} tiles (máximo {tolerance:g}).",)
    return CheckResult(f"{animation}_loop_closed", ok, worst, tolerance, details)


def signature_hash(items: Mapping[str, object]) -> str:
    """A fingerprint of any nested data (materials, fur settings): names and
    numbers, with the numbers rounded to a micro-unit."""

    def clean(value):
        if isinstance(value, float):
            return round(value, _HASH_DIGITS) + 0.0
        if isinstance(value, (list, tuple)):
            return [clean(v) for v in value]
        if isinstance(value, dict):
            return {str(k): clean(v) for k, v in value.items()}
        return value

    return hashlib.sha256(json.dumps(clean(dict(items)), sort_keys=True).encode()).hexdigest()


def grey_check(tones: Sequence[Sequence[float]], minimum_range: float) -> CheckResult:
    """The skin and the hair of the player go in greys (spec 010, RF-6): every
    tone has the same red, green and blue, and the darkest and the lightest
    are at least ``minimum_range`` apart (the tint ramp goes from black to
    white). The value is the range of the tones."""
    if not tones:
        return CheckResult("skin_grey", False, 0, minimum_range, ("No hay ningún tono que medir.",))
    coloured = [tone for tone in tones if max(tone[:3]) - min(tone[:3]) > 1e-6]
    values = [tone[0] for tone in tones]
    spread = max(values) - min(values)
    details = []
    if coloured:
        details.append(f"{len(coloured)} tono(s) no son grises; el primero es {tuple(coloured[0][:3])}.")
    if spread < minimum_range:
        details.append(f"Los tonos cubren {spread:.2f} de luminancia y se piden {minimum_range}.")
    return CheckResult("skin_grey", not details, spread, minimum_range, tuple(details))


# ---- the outfits over the body (spec 010f, T5) ----------------------------------------------

Box = tuple[Point, Point]
COVER_Z_MIN = 0.8  # share of the height of a part of the body that a piece must cover


def box_of(points: Sequence[Point]) -> Box:
    """The axis-aligned box (low, high) of some points."""
    low = tuple(min(p[axis] for p in points) for axis in range(3))
    high = tuple(max(p[axis] for p in points) for axis in range(3))
    return low, high


def _covers(piece: Box, part: Box, tolerance: float = 1e-6) -> bool:
    """The piece wraps the part on X and Y and covers most of its height."""
    wraps = all(piece[0][a] <= part[0][a] + tolerance and piece[1][a] >= part[1][a] - tolerance for a in (0, 1))
    height = part[1][2] - part[0][2]
    shared = min(piece[1][2], part[1][2]) - max(piece[0][2], part[0][2])
    return wraps and height > 0 and shared / height >= COVER_Z_MIN - 1e-9


def outfit_coverage_check(name: str, torso: Box, pelvis: Box, pieces: Sequence[Box]) -> CheckResult:
    """The outfit leaves no skin on the trunk or the hips: some piece wraps the
    torso and some piece wraps the pelvis (RF-5)."""
    missing = [label for label, part in (("el torso", torso), ("la cadera", pelvis)) if not any(_covers(p, part) for p in pieces)]
    details = () if not missing else (f"{name} deja al descubierto {' y '.join(missing)}.",)
    return CheckResult(f"{name}_coverage", not missing, 2 - len(missing), 2, details)


def outfit_height_check(name: str, body: Box, pieces: Sequence[Box], config: Config) -> CheckResult:
    """With the outfit on, the figure (body and cloth, without hair) still
    measures 2 tiles ± 5 % from the sole to its highest point (RF-7)."""
    low = min([body[0][2]] + [p[0][2] for p in pieces])
    high = max([body[1][2]] + [p[1][2] for p in pieces])
    return ratio_in_range(f"{name}_height", high - low, config.quality.player_height_tiles)


def outfit_floor_check(name: str, lowest: float, tolerance: float, body_lowest: float = 0.0) -> CheckResult:
    """No piece of the outfit goes lower than the body under it in any
    animation but the sleep (``lowest`` is the lowest point of the outfit and
    ``body_lowest`` that of the body over the same frames, in tiles): the rigid
    foot of the body dips under the floor by itself when the leg swings, and the
    cloth over it must not dip more than that plus the tolerance."""
    below = lowest - body_lowest
    ok = math.isfinite(below) and below >= -tolerance
    details = () if ok else (f"Una pieza de {name} baja a {lowest:.3f} tiles, {-below:.3f} más que el cuerpo ({body_lowest:.3f}).",)
    return CheckResult(f"{name}_above_ground", ok, below, -tolerance, details)


HAIR_FRONT_TOLERANCE = 0.002  # tiles a hair piece may go in front of the plane of the face
HAIR_MAX_HEIGHT = 2.25  # tiles: the figure with its hair, from the sole to the highest strand


def hair_fit_check(name: str, skull: Box, pieces: Sequence[Box]) -> CheckResult:
    """The hair fits the skull (spec 010g): some piece reaches the crown, some piece reaches the
    back of the head (+Y is behind the figure) and no piece goes in front of the plane of the
    face (-Y), so that the features stay visible."""
    problems = []
    if not any(p[1][2] >= skull[1][2] - 0.01 for p in pieces):
        problems.append(f"{name} no llega a la coronilla.")
    if not any(p[1][1] >= skull[1][1] for p in pieces):
        problems.append(f"{name} no llega a la nuca.")
    if any(p[0][1] < skull[0][1] - HAIR_FRONT_TOLERANCE for p in pieces):
        problems.append(f"{name} tapa la cara: una pieza sale por delante de ella.")
    return CheckResult(f"{name}_fit", not problems, 3 - len(problems), 3, tuple(problems))


def hair_height_check(name: str, pieces: Sequence[Box], strand_length: float, limit: float = HAIR_MAX_HEIGHT) -> CheckResult:
    """With the hair on, the highest point (the top of the pieces plus the longest strand) stays
    under ``limit`` tiles."""
    top = max(p[1][2] for p in pieces) + strand_length
    ok = math.isfinite(top) and top <= limit
    details = () if ok else (f"{name} llega a {top:.3f} tiles y el límite es {limit}.",)
    return CheckResult(f"{name}_height", ok, top, limit, details)


HAIR_NECK_MAX = 0.12  # tiles a piece that follows the head may dip below the top of the torso


def hair_neck_check(name: str, dip: float, limit: float = HAIR_NECK_MAX) -> CheckResult:
    """The pieces of hair that follow the head do not sink into the shoulders when the head
    leans (``dip`` is how far the lowest of them goes below the top of the torso, the worst of
    the sampled frames)."""
    ok = math.isfinite(dip) and dip <= limit
    details = () if ok else (f"El pelo {name} se hunde {dip:.3f} tiles en los hombros (límite {limit}).",)
    return CheckResult(f"{name}_neck", ok, dip, limit, details)
