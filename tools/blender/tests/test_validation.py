import copy
import json

import pytest

from sprite_export import validation
from sprite_export.errors import ExitCode, ExportError, ValidationReport
from sprite_export.manifest import AnimationSpec, Manifest


def codes(report: ValidationReport) -> list[str]:
    return [e.code for e in report.errors]


def fields(report: ValidationReport) -> list[object]:
    return [e.context.get("field") for e in report.errors]


def check(config, data) -> ValidationReport:
    return validation.validate_manifest_data(data, config)


# ---- a valid manifest ------------------------------------------------------------------


def test_a_valid_manifest_has_no_errors(config, manifest_data):
    report = check(config, manifest_data)
    assert report.ok
    assert report.errors == []


def test_a_manifest_with_every_optional_field_is_valid(config, manifest_data):
    manifest_data.update(
        {"front": "+Y", "canvas": 1024, "shadow": False, "armature": "Rig", "source": {"object": "Cow"}}
    )
    assert check(config, manifest_data).ok


@pytest.mark.parametrize("front", ["+X", "-X", "+Y", "-Y"])
def test_every_admitted_front_is_valid(config, manifest_data, front):
    manifest_data["front"] = front
    assert check(config, manifest_data).ok


def test_wildlife_with_four_directions_is_valid(config, manifest_data):
    manifest_data.update({"type": "wildlife", "directions": 4})
    assert check(config, manifest_data).ok


def test_the_validation_does_not_modify_its_input(config, manifest_data):
    before = copy.deepcopy(manifest_data)
    check(config, manifest_data)
    assert manifest_data == before


# ---- required fields -----------------------------------------------------------------


@pytest.mark.parametrize("field", ["model", "type", "blend", "source", "directions", "animations"])
def test_every_required_field_is_reported_when_missing(config, manifest_data, field):
    del manifest_data[field]
    report = check(config, manifest_data)
    assert "manifest.missing_field" in codes(report)
    assert field in fields(report)


def test_a_manifest_that_is_not_an_object_is_reported(config):
    report = validation.validate_manifest_data([1, 2], config)
    assert codes(report) == ["manifest.malformed"]


# ---- unknown fields -----------------------------------------------------------------


def test_an_unknown_top_level_field_is_reported(config, manifest_data):
    manifest_data["fronte"] = "-Y"
    report = check(config, manifest_data)
    assert codes(report) == ["manifest.unknown_field"]
    assert fields(report) == ["fronte"]


def test_an_unknown_animation_field_is_reported(config, manifest_data):
    manifest_data["animations"][1]["fps"] = 24
    report = check(config, manifest_data)
    assert codes(report) == ["manifest.unknown_field"]
    assert fields(report) == ["animations[1].fps"]


# ---- model and type --------------------------------------------------------------------


def test_an_invalid_model_name_is_reported(config, manifest_data):
    manifest_data["model"] = "Test_Quadruped"
    report = check(config, manifest_data)
    assert codes(report) == ["naming.invalid_identifier"]
    assert fields(report) == ["model"]


def test_an_unknown_type_is_reported_without_a_second_directions_error(config, manifest_data):
    manifest_data["type"] = "dragon"
    report = check(config, manifest_data)
    assert codes(report) == ["manifest.unknown_type"]
    assert report.errors[0].context["type"] == "dragon"


@pytest.mark.parametrize("value", [None, 5, ["dog"]])
def test_a_type_that_is_not_text_is_reported(config, manifest_data, value):
    manifest_data["type"] = value
    assert codes(check(config, manifest_data)) == ["manifest.unknown_type"]


# ---- directions ----------------------------------------------------------------------------


def test_directions_that_do_not_match_the_type_are_reported(config, manifest_data):
    manifest_data["type"] = "dog"
    manifest_data["directions"] = 4
    assert codes(check(config, manifest_data)) == ["directions.mismatch_type"]


def test_wildlife_with_eight_directions_is_reported(config, manifest_data):
    manifest_data["type"] = "wildlife"
    assert codes(check(config, manifest_data)) == ["directions.mismatch_type"]


@pytest.mark.parametrize("value", [6, 0, "8", 8.0, True, None])
def test_a_direction_count_other_than_eight_or_four_is_reported(config, manifest_data, value):
    manifest_data["directions"] = value
    assert codes(check(config, manifest_data)) == ["directions.invalid_count"]


@pytest.mark.parametrize("front", ["-Z", "Y", "", None, 3])
def test_an_unadmitted_front_is_reported(config, manifest_data, front):
    manifest_data["front"] = front
    assert codes(check(config, manifest_data)) == ["directions.unknown_front"]


# ---- canvas, shadow, armature, blend, source ------------------------------------------------


@pytest.mark.parametrize("canvas", [256, 513, 0, -512, "512", 512.0, True, None])
def test_a_canvas_that_is_not_allowed_is_reported(config, manifest_data, canvas):
    manifest_data["canvas"] = canvas
    report = check(config, manifest_data)
    assert codes(report) == ["manifest.invalid_field"]
    assert fields(report) == ["canvas"]


@pytest.mark.parametrize("shadow", ["yes", 1, None])
def test_a_shadow_that_is_not_a_boolean_is_reported(config, manifest_data, shadow):
    manifest_data["shadow"] = shadow
    assert fields(check(config, manifest_data)) == ["shadow"]


@pytest.mark.parametrize("armature", ["", 5, None])
def test_an_armature_that_is_not_a_name_is_reported(config, manifest_data, armature):
    manifest_data["armature"] = armature
    assert fields(check(config, manifest_data)) == ["armature"]


@pytest.mark.parametrize("blend", ["", "cow.obj", 5, None, "cow"])
def test_a_blend_that_is_not_a_blend_file_is_reported(config, manifest_data, blend):
    manifest_data["blend"] = blend
    report = check(config, manifest_data)
    assert codes(report) == ["manifest.invalid_field"]
    assert fields(report) == ["blend"]


@pytest.mark.parametrize(
    "source",
    [
        {},
        {"collection": "A", "object": "B"},
        {"collection": ""},
        {"collection": 5},
        {"mesh": "A"},
        "Quadruped",
        None,
    ],
    ids=["empty", "both", "empty name", "name not text", "unknown kind", "text", "null"],
)
def test_a_source_that_is_not_exactly_one_collection_or_object_is_reported(config, manifest_data, source):
    manifest_data["source"] = source
    report = check(config, manifest_data)
    assert report.errors
    assert all(f == "source" or str(f).startswith("source") for f in fields(report))


# ---- animations -------------------------------------------------------------------------------


@pytest.mark.parametrize("animations", ["walk", {"name": "walk"}, None, 5])
def test_animations_that_are_not_a_list_are_reported(config, manifest_data, animations):
    manifest_data["animations"] = animations
    assert codes(check(config, manifest_data)) == ["manifest.invalid_field"]


def test_no_animations_is_reported(config, manifest_data):
    manifest_data["animations"] = []
    assert codes(check(config, manifest_data)) == ["manifest.no_animations"]


def test_an_animation_that_is_not_an_object_is_reported(config, manifest_data):
    manifest_data["animations"][0] = "idle"
    report = check(config, manifest_data)
    assert codes(report) == ["manifest.invalid_field"]
    assert fields(report) == ["animations[0]"]


@pytest.mark.parametrize("field", ["name", "action", "start", "end"])
def test_a_missing_animation_field_is_reported(config, manifest_data, field):
    del manifest_data["animations"][1][field]
    report = check(config, manifest_data)
    assert "manifest.missing_field" in codes(report)
    assert f"animations[1].{field}" in fields(report)


def test_an_invalid_animation_name_is_reported_with_its_position(config, manifest_data):
    manifest_data["animations"][1]["name"] = "Walk_Fast"
    report = check(config, manifest_data)
    assert codes(report) == ["naming.invalid_identifier"]
    assert fields(report) == ["animations[1].name"]


@pytest.mark.parametrize("action", ["", 5, None])
def test_an_action_that_is_not_a_name_is_reported(config, manifest_data, action):
    manifest_data["animations"][0]["action"] = action
    assert fields(check(config, manifest_data)) == ["animations[0].action"]


@pytest.mark.parametrize("field,value", [("start", 1.5), ("start", "1"), ("end", True), ("end", None)])
def test_a_range_that_is_not_made_of_integers_is_reported(config, manifest_data, field, value):
    manifest_data["animations"][0][field] = value
    assert fields(check(config, manifest_data)) == [f"animations[0].{field}"]


def test_a_reversed_range_is_reported(config, manifest_data):
    manifest_data["animations"][1].update({"start": 24, "end": 1})
    report = check(config, manifest_data)
    assert codes(report) == ["manifest.invalid_range"]
    assert report.errors[0].context["animation"] == "walk"


def test_a_range_of_a_single_frame_is_valid(config, manifest_data):
    manifest_data["animations"][1].update({"start": 5, "end": 5})
    assert check(config, manifest_data).ok


def test_a_repeated_animation_name_is_reported(config, manifest_data):
    manifest_data["animations"][1]["name"] = "idle"
    report = check(config, manifest_data)
    assert codes(report) == ["manifest.duplicate_animation"]
    assert report.errors[0].context["animation"] == "idle"


@pytest.mark.parametrize("loop", ["yes", 1, None])
def test_a_loop_that_is_not_a_boolean_is_reported(config, manifest_data, loop):
    manifest_data["animations"][0]["loop"] = loop
    assert fields(check(config, manifest_data)) == ["animations[0].loop"]


# ---- every error at once (RF-4) ------------------------------------------------------------------


def test_all_the_errors_are_reported_together_each_with_its_model_and_field(config, manifest_data):
    manifest_data["canvas"] = 300
    manifest_data["front"] = "up"
    manifest_data["animations"][0]["start"] = 99
    manifest_data["animations"][1]["name"] = "BAD"
    manifest_data["extra"] = 1
    report = check(config, manifest_data)
    assert sorted(codes(report)) == sorted(
        [
            "manifest.invalid_field",
            "directions.unknown_front",
            "manifest.invalid_range",
            "naming.invalid_identifier",
            "manifest.unknown_field",
        ]
    )
    assert all(e.context.get("model") == "test-quadruped" for e in report.errors)
    assert all(e.exit_code == ExitCode.VALIDATION for e in report.errors)


def test_errors_keep_a_stable_order(config, manifest_data):
    manifest_data["canvas"] = 300
    manifest_data["extra"] = 1
    manifest_data["animations"][0]["start"] = 99
    first = [e.format() for e in check(config, manifest_data).errors]
    second = [e.format() for e in check(config, manifest_data).errors]
    assert first == second


def test_an_empty_manifest_reports_every_required_field(config):
    report = check(config, {})
    assert sorted(fields(report)) == sorted(
        ["model", "type", "blend", "source", "directions", "animations"]
    )


# ---- loading a file and validating it ----------------------------------------------------------


def test_load_and_validate_returns_the_manifest_of_a_valid_file(config, manifest_data, tmp_path):
    path = tmp_path / "cow.json"
    path.write_text(json.dumps(manifest_data), encoding="utf-8")
    manifest, report = validation.load_and_validate(path, config)
    assert report.ok
    assert isinstance(manifest, Manifest)
    assert manifest.path == path
    assert manifest.blend == tmp_path.parent / "test_assets" / "quadruped.blend"


def test_load_and_validate_returns_no_manifest_and_every_error_for_an_invalid_one(
    config, manifest_data, tmp_path
):
    manifest_data["canvas"] = 300
    manifest_data["extra"] = 1
    path = tmp_path / "cow.json"
    path.write_text(json.dumps(manifest_data), encoding="utf-8")
    manifest, report = validation.load_and_validate(path, config)
    assert manifest is None
    assert len(report.errors) == 2


@pytest.mark.parametrize("content,code", [(None, "manifest.unreadable"), ("{ nope", "manifest.malformed")])
def test_load_and_validate_reports_an_unreadable_or_malformed_file(config, tmp_path, content, code):
    path = tmp_path / "cow.json"
    if content is not None:
        path.write_text(content, encoding="utf-8")
    manifest, report = validation.load_and_validate(path, config)
    assert manifest is None
    assert codes(report) == [code]


# ---- the blend file --------------------------------------------------------------------------------


def make_manifest(config, manifest_data, tmp_path, name="cow.blend"):
    manifest_data["blend"] = name
    from sprite_export.manifest import build_manifest

    return build_manifest(manifest_data, tmp_path, config)


def test_an_existing_blend_file_is_fine(config, manifest_data, tmp_path):
    (tmp_path / "cow.blend").write_bytes(b"BLENDER")
    manifest = make_manifest(config, manifest_data, tmp_path)
    assert validation.check_blend_exists(manifest) is None


def test_a_missing_blend_file_is_reported_with_its_path(config, manifest_data, tmp_path):
    manifest = make_manifest(config, manifest_data, tmp_path)
    error = validation.check_blend_exists(manifest)
    assert isinstance(error, ExportError)
    assert error.code == "manifest.blend_missing"
    assert error.context["model"] == "test-quadruped"
    assert "cow.blend" in str(error.context["blend"])


def test_a_directory_named_like_a_blend_is_reported(config, manifest_data, tmp_path):
    (tmp_path / "cow.blend").mkdir()
    manifest = make_manifest(config, manifest_data, tmp_path)
    assert validation.check_blend_exists(manifest).code == "manifest.blend_missing"


# ---- frame counts (RF-3, 999 per direction) ------------------------------------------------------


def manifest_with(config, manifest_data, tmp_path, start, end, name="walk"):
    manifest_data["animations"] = [
        {"name": name, "action": name, "start": start, "end": end, "loop": False}
    ]
    from sprite_export.manifest import build_manifest

    return build_manifest(manifest_data, tmp_path, config)


def test_an_animation_of_999_frames_per_direction_is_fine(config, manifest_data, tmp_path):
    manifest = manifest_with(config, manifest_data, tmp_path, 1, 999)  # 999 frames at 12 fps
    assert validation.check_frame_counts(manifest, 12, config).ok


def test_an_animation_of_1000_frames_per_direction_is_reported(config, manifest_data, tmp_path):
    manifest = manifest_with(config, manifest_data, tmp_path, 1, 1000)
    report = validation.check_frame_counts(manifest, 12, config)
    assert codes(report) == ["naming.too_many_frames"]
    assert report.errors[0].context["animation"] == "walk"
    assert report.errors[0].context["model"] == "test-quadruped"


def test_the_count_uses_the_source_rate(config, manifest_data, tmp_path):
    ok = manifest_with(config, manifest_data, tmp_path, 1, 1998)  # 1998 frames at 24 fps = 999
    assert validation.check_frame_counts(ok, 24, config).ok
    too_many = manifest_with(config, manifest_data, tmp_path, 1, 2000)
    assert not validation.check_frame_counts(too_many, 24, config).ok


def test_every_animation_over_the_limit_is_reported(config, manifest_data, tmp_path):
    manifest_data["animations"] = [
        {"name": "a", "action": "a", "start": 1, "end": 2000, "loop": False},
        {"name": "b", "action": "b", "start": 1, "end": 10, "loop": False},
        {"name": "c", "action": "c", "start": 1, "end": 3000, "loop": False},
    ]
    from sprite_export.manifest import build_manifest

    manifest = build_manifest(manifest_data, tmp_path, config)
    report = validation.check_frame_counts(manifest, 12, config)
    assert [e.context["animation"] for e in report.errors] == ["a", "c"]


@pytest.mark.parametrize("fps", [0, -24, None, "24"])
def test_an_invalid_source_rate_is_reported(config, manifest_data, tmp_path, fps):
    manifest = manifest_with(config, manifest_data, tmp_path, 1, 24)
    report = validation.check_frame_counts(manifest, fps, config)
    assert codes(report) == ["timing.invalid_range"]


def test_the_frame_count_check_works_on_any_object_with_the_animation_fields(config):
    manifest = Manifest(
        model="cow",
        model_type="farm_animal",
        blend=__import__("pathlib").Path("cow.blend"),
        source_kind="object",
        source_name="Cow",
        armature=None,
        front="-Y",
        directions=8,
        canvas=512,
        shadow=True,
        animations=(AnimationSpec("walk", "walk", 1, 24, True),),
        path=None,
    )
    assert validation.check_frame_counts(manifest, 24, config).ok
