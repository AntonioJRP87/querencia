"""Measuring points of a model: empties with fixed names (spec 007b, T11).

The CI reads them to measure heights and proportions (ci/model_checks.py), so
the names never change. Run inside Blender.
"""
import bpy

MARKER_SIZE = 0.03


def make_markers(collection, markers):
    """Create one plain-axes empty per marker at its position and link it to
    ``collection``. Returns the objects by name."""
    created = {}
    for name, location in markers.items():
        empty = bpy.data.objects.new(name, None)
        empty.empty_display_type = "PLAIN_AXES"
        empty.empty_display_size = MARKER_SIZE
        empty.location = location
        collection.objects.link(empty)
        created[name] = empty
    return created
