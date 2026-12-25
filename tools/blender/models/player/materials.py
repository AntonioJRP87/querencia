"""The materials of the player layers (spec 010b2, T1; RF-6): the skin in
greys that cover the range of luminances, and the features in their final
colour. Both use the material of the vertical slice (common/materials.py)
with sharp patches, because the denoiser flattens a fine grain (spec 008b,
T8). Run inside Blender."""
from common import materials
from player import layout

GRAIN_SCALE = 24.0  # per tile
GRAIN_STRENGTH = 1.0
PATCH_CONTRAST = 0.3
# The grain of the cloth of the outfits is coarser: the denoiser removes a grain of 6 px and a
# large dark surface came out flat in blocks of 16 px (CI of the spec 010f, T6).
CLOTH_GRAIN_SCALE = 10.0  # per tile: features of about 16 px
RELIEF = 0.5


def skin(name):
    """The material of a part of the body: the light grey mixed with the dark
    one by a large noise, so that the tint ramp has the whole range."""
    return materials.make_fur_material(
        name,
        layout.SKIN_LIGHT,
        layout.SKIN_DARK,
        grain_scale=GRAIN_SCALE,
        grain_strength=GRAIN_STRENGTH,
        patch_contrast=PATCH_CONTRAST,
        bump=RELIEF,
    )


def feature(name, color):
    """The material of a feature, in its final colour and its alternative."""
    return materials.make_fur_material(
        name,
        color,
        layout.FEATURE_ALT[color],
        grain_scale=GRAIN_SCALE,
        grain_strength=GRAIN_STRENGTH,
        patch_contrast=PATCH_CONTRAST,
        bump=RELIEF,
    )


def cloth(name, color, patch_contrast=PATCH_CONTRAST, grain_scale=GRAIN_SCALE):
    """The material of an outfit or a tool, in its final colour and its alternative. The outfits
    pass the contrast of the grain that their colour needs (``outfits/cloth.grain_contrast``)."""
    return materials.make_fur_material(
        name,
        color,
        layout.CLOTH_ALT[color],
        grain_scale=grain_scale,
        grain_strength=GRAIN_STRENGTH,
        patch_contrast=patch_contrast,
        bump=RELIEF,
    )


def hair(name):
    """The material of the scalp and of the strands: greys, tinted in the game."""
    return materials.make_fur_material(
        name,
        layout.HAIR_LIGHT,
        layout.HAIR_DARK,
        grain_scale=GRAIN_SCALE,
        grain_strength=GRAIN_STRENGTH,
        patch_contrast=PATCH_CONTRAST,
        bump=RELIEF,
    )
