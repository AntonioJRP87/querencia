"""The fur of the border collie (spec 007b, T13): hair strands grown on the
parts of layout.FUR. The work is shared with the feathers of the hen
(common/fur.py). Run inside Blender."""
from common import fur as shared


def add_fur(objects, specs):
    """Add the fur of the dog; it must run after the armature modifier."""
    shared.add_hair(objects, specs)
