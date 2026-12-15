"""The mesh of the body and of the features of the player (spec 010b2, T1):
solids from layout.py, each with its material. Run inside Blender."""
from common import solids
from player import layout, materials


def build_body(collection, parts=None):
    """The parts of the body, with the grey skin, in ``collection``."""
    return solids.build_parts(collection, parts or layout.BODY_PARTS, lambda part: materials.skin(part.name + "_mat"))


def build_features(collection, parts=None):
    """The eyes and the mouth, in their final colour, in ``collection``."""
    return solids.build_parts(
        collection, parts or layout.FEATURE_PARTS, lambda part: materials.feature(part.name + "_mat", part.color)
    )
