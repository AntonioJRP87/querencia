"""Shared fixtures for the sprite export tests (no Blender needed)."""
import copy
import json
from pathlib import Path

import pytest

TOOL_DIR = Path(__file__).resolve().parent.parent
CONFIG_PATH = TOOL_DIR / "export_config.json"


@pytest.fixture
def config_path() -> Path:
    """Path of the real export_config.json."""
    return CONFIG_PATH


@pytest.fixture
def config():
    """The validated real configuration."""
    from sprite_export.config import load_config

    return load_config(CONFIG_PATH)


@pytest.fixture
def config_data() -> dict:
    """A fresh, mutable copy of the real configuration as a dict."""
    return copy.deepcopy(json.loads(CONFIG_PATH.read_text(encoding="utf-8")))
