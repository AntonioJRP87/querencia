"""The layers of the player and the filter of the pilot (spec 010b2, T1).

The list of layers comes from the catalog (``assets/data/player_catalog.json``,
the only source of ids, durations and tools), through the tool of the export:
this module adds the pilot, a part of the catalog that is produced first to
measure it before the 52 layers (plan, section 9). Pure Python.
"""
from pathlib import Path

from sprite_export import player_index

CATALOG = Path(__file__).resolve().parents[4] / "assets" / "data" / "player_catalog.json"

# Silhouette 1: body, features, one outfit, one hairstyle and one tool; the body and the
# features of silhouette 2; idle, walk, run, tired walk (a resident, its stride is checked)
# and dig.
PILOT_LAYERS = (
    "body-s1", "features-s1", "outfit-workwear-s1", "hair-short-s1", "tool-hoe",
    # Spec 010e: the body and the features of the second silhouette, with the same animations.
    "body-s2", "features-s2",
)
PILOT_ANIMATIONS = ("idle", "walk", "run", "walk-tired", "dig")

# What the workflow exports by default while the catalog is produced. Spec 010e: the body and the
# features of both silhouettes with every animation of the catalog (the workflow said "all").
# Spec 010f, T8: the same four layers and the 24 layers of the 12 outfits with every animation.
# Spec 010g, T7: the whole catalog (52 layers: the hair and the tool layers join the 28 of the body, the
# features and the outfits), every animation.
DEFAULT_LAYERS = (
    "body-s1", "body-s2", "features-s1", "features-s2",
    "outfit-*-s1", "outfit-*-s2", "hair-*-s1", "hair-*-s2", "tool-*",
)
DEFAULT_ANIMATIONS = ()  # () = all of them


def load(path=CATALOG):
    """The catalog of the player, checked."""
    return player_index.load_catalog(path)


def all_layers(catalog):
    """Every layer of the catalog."""
    return player_index.required_layers(catalog)


def pilot_layers(catalog, layers=PILOT_LAYERS, animations=PILOT_ANIMATIONS):
    """The layers of the pilot, each with only the animations of the pilot (a
    tool with none of them is left out)."""
    found = []
    for layer in player_index.required_layers(catalog):
        if player_index.layer_id(layer.model) not in layers:
            continue
        chosen = tuple(a for a in layer.animations if a.name in animations)
        if chosen:
            found.append(player_index.RequiredLayer(layer.kind, layer.model, chosen))
    return found
