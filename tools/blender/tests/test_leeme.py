"""The README of the tool (LEEME.md) must agree with the configuration and the
CI job: its figures come from export_config.json and its commands are the
ones the job runs."""
import re
from pathlib import Path

import pytest

TOOL = Path(__file__).resolve().parent.parent
REPO = TOOL.parent.parent
LEEME = (TOOL / "LEEME.md").read_text(encoding="utf-8")
WORKFLOW = (REPO / ".github" / "workflows" / "sprites-export.yml").read_text(encoding="utf-8")
CI = (REPO / ".github" / "workflows" / "ci.yml").read_text(encoding="utf-8")

SECTIONS = [
    "Escena plantilla",
    "Qué hace la exportación",
    "Contrato del artista",
    "Manifiesto del modelo",
    "Configuración",
    "Convención de nombres",
    "Direcciones",
    "Fotogramas",
    "Recorte, margen y atlas",
    "Pivote",
    "Formato del JSON",
    "Carpeta de salida",
    "Códigos de salida",
    "Cómo se ejecuta en el CI",
    "El jugador por capas",
    "Tests",
    "Coste de render",
]


@pytest.mark.parametrize("title", SECTIONS)
def test_every_section_is_there(title):
    assert re.search(rf"^#+ .*{re.escape(title)}", LEEME, re.MULTILINE), title


def test_nothing_is_left_as_not_implemented():
    assert "Pendiente (no implementado)" not in LEEME
    assert "Pendiente (no implementado)" not in (TOOL / "querencia_render.py").read_text(encoding="utf-8")


def test_the_figures_are_those_of_the_configuration(config):
    expected = [
        f"{config.atlas_max_size} × {config.atlas_max_size}",
        f"{config.atlas_margin} px",
        str(config.max_atlases_per_pass),
        str(config.max_frames_per_direction),
        str(config.identifier_max_length),
        f"{config.fps} fps",
        "0,01 tiles",
        "512",
        "1024",
    ]
    for text in expected:
        assert text in LEEME, text
    assert config.origin_tolerance_tiles == 0.01 and config.in_place_tolerance_tiles == 0.01
    assert config.canvas_allowed == (512, 1024)


def test_the_directions_per_type_are_those_of_the_configuration(config):
    for model_type, count in config.direction_count_by_type.items():
        assert re.search(rf"`{model_type}`\s*\|\s*{count}\b", LEEME), model_type
    for name in config.directions_eight:
        assert f"`{name}`" in LEEME, name


def test_the_world_angles_are_those_of_the_code():
    from sprite_export.directions import WORLD_ANGLE

    for name, angle in WORLD_ANGLE.items():
        assert re.search(rf"`{name}`\s*\|\s*{angle}°", LEEME), (name, angle)


def test_the_export_command_is_the_one_of_the_job():
    assert "--python-exit-code 1" in WORKFLOW
    for fragment in (
        "blender -b escena_plantilla.blend --python export_sprites.py -- --manifest models/test-quadruped.json",
        "--out <salida> --keep-raw <renders>",
    ):
        assert fragment in LEEME, fragment
    assert "--manifest models/test-quadruped.json" in WORKFLOW
    assert "--keep-raw" in WORKFLOW


def test_the_test_command_is_the_one_of_the_ci():
    command = "pytest --cov=sprite_export --cov-report=term-missing --cov-fail-under=80"
    assert command in CI
    assert command in LEEME
    assert "pip install -r requirements-ci.txt" in LEEME


def test_the_checks_commands_are_the_ones_of_the_job():
    assert "python ci/export_checks.py" in WORKFLOW and "python ci/export_checks.py" in LEEME
    assert "ci/scene_checks.py" in WORKFLOW and "ci/scene_checks.py" in LEEME
    assert "python3 -m sprite_export.verify" in LEEME


def test_the_exit_codes_and_the_front_contract_are_documented():
    for code in ("0", "1", "2", "3", "4"):
        assert re.search(rf"\|\s*{code}\s*\|", LEEME), code
    for front in ("+X", "-X", "+Y", "-Y"):
        assert f"`{front}`" in LEEME, front
    assert "`front`" in LEEME


def test_the_artifacts_of_the_job_are_named():
    for name in ("sprites-export-output", "sprites-export-raw", "sprites-export-logs"):
        assert name in WORKFLOW and name in LEEME, name


def test_the_blender_version_and_checksum_match_the_job():
    assert "Blender 5.3.0" in LEEME
    assert "dacb8264197a3f7fda6001285a5a506fc97ee943881261c2c3bd63c882f22e05" in WORKFLOW


def test_the_noise_settings_are_documented_with_their_figures():
    assert "OpenImageDenoise" in LEEME
    assert "fireflies" in LEEME
    assert "límite de 10" in LEEME


def test_the_body_alpha_floor_is_documented():
    assert "0,05" in LEEME
    assert "alfa del cuerpo" in LEEME


def test_the_player_layers_and_scripts_are_documented():
    import importlib.util
    import json

    catalog = json.loads((REPO / "assets" / "data" / "player_catalog.json").read_text(encoding="utf-8"))
    assert "**52 capas**" in LEEME
    assert 2 + 2 + 12 * 2 + 8 * 2 + 8 == 52
    assert len(catalog["outfits"]) == 12 and len(catalog["hairstyles"]) == 8 and len(catalog["tools"]) == 8
    for script in ("player_plan", "player_manifest", "player_merge", "player_review"):
        assert (TOOL / "ci" / f"{script}.py").is_file() and f"ci/{script}.py" in LEEME, script
    assert "sprite_export.player_index" in LEEME
    manifest = importlib.util.spec_from_file_location("player_manifest", TOOL / "ci" / "player_manifest.py")
    module = importlib.util.module_from_spec(manifest)
    manifest.loader.exec_module(module)
    assert f"{module.CANVAS} px" in LEEME and module.ARMATURE in LEEME and "generated/player-s1.blend" in LEEME
    assert f"{module.SOURCE_FPS} fps de origen" in LEEME


def test_the_render_box_is_documented_with_its_margin():
    import json

    margin = json.loads((TOOL / "export_config.json").read_text(encoding="utf-8"))["render"]["box_margin_px"]
    assert f"{margin} px" in LEEME and "render_box" in LEEME and "ci/box_checks.py" in LEEME
    assert (TOOL / "ci" / "box_checks.py").is_file()


def test_the_second_silhouette_and_the_gestures_are_documented():
    for text in ("player-s2.blend", "models/player/poses.py", "gait.py", "GRIP", "sleep_on_its_back", "DEFAULT_LAYERS",
                 "silhouettes_sheet.png", "player_s2_", "segundos × 12", "--silhouette"):
        assert text in LEEME, text
    assert "segundos × 24 + 1" not in LEEME
    workflow = (TOOL.parents[1] / ".github" / "workflows" / "sprites-export-player.yml").read_text(encoding="utf-8")
    assert "DEFAULT_LAYERS: body-s1,body-s2,features-s1,features-s2" in workflow  # the sample of outfits follows
