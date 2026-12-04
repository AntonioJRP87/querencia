import json
import random

import pytest

from sprite_export import atlas_json
from sprite_export.atlas_json import (
    AnimationInfo,
    AtlasInfo,
    FrameRecord,
    ModelInfo,
    PassEntry,
)
from sprite_export.errors import ExitCode, ExportError

PIVOT = (256.0, 256.0)
DIRECTIONS = ("sw", "nw", "ne", "se")


def model(**overrides):
    values = dict(
        model="cow",
        model_type="farm_animal",
        canvas=512,
        directions=DIRECTIONS,
        has_shadow=True,
        pivot_canvas=PIVOT,
    )
    values.update(overrides)
    return ModelInfo(**values)


def body(atlas=0, x=2, y=2, w=100, h=80, ox=10, oy=20):
    return PassEntry(empty=False, atlas=atlas, rect=(x, y, w, h), offset=(ox, oy))


def shadow(atlas=0, x=2, y=2, w=60, h=20, ox=30, oy=90):
    return PassEntry(empty=False, atlas=atlas, rect=(x, y, w, h), offset=(ox, oy))


EMPTY = PassEntry(empty=True, atlas=None, rect=None, offset=None)

ATLASES = {
    "body": [AtlasInfo("cow_body_00", 512, 256), AtlasInfo("cow_body_01", 128, 64)],
    "shadow": [AtlasInfo("cow_shadow_00", 256, 128)],
}

ANIMATIONS = (AnimationInfo("walk", True), AnimationInfo("idle", False))


def records(animations=ANIMATIONS, frames=3, directions=DIRECTIONS, shadow_entry=None):
    result = []
    for animation in animations:
        for direction in directions:
            for index in range(frames):
                result.append(
                    FrameRecord(
                        animation=animation.name,
                        direction=direction,
                        index=index,
                        body=body(x=index * 5, w=40 + index),
                        shadow=shadow() if shadow_entry is None else shadow_entry,
                    )
                )
    return result


def build(config, **kwargs):
    arguments = dict(
        model=model(),
        atlases=ATLASES,
        animations=ANIMATIONS,
        records=records(),
        config=config,
    )
    arguments.update(kwargs)
    return atlas_json.build_model_json(**arguments)


# ---- structure (RF-22) -----------------------------------------------------------


def test_the_header_carries_the_format_units_and_model_facts(config):
    data = build(config)
    assert data["format"] == "1"
    assert data["unit"] == "px"
    assert data["fps"] == 12
    assert data["model"] == "cow"
    assert data["type"] == "farm_animal"
    assert data["canvas"] == {"width": 512, "height": 512}
    assert data["directions"] == list(DIRECTIONS)


def test_the_atlases_of_each_pass_are_listed_with_their_files_and_sizes(config):
    data = build(config)
    assert data["passes"]["body"]["atlases"] == [
        {"name": "cow_body_00", "file": "cow_body_00.png", "width": 512, "height": 256},
        {"name": "cow_body_01", "file": "cow_body_01.png", "width": 128, "height": 64},
    ]
    assert data["passes"]["shadow"]["atlases"] == [
        {"name": "cow_shadow_00", "file": "cow_shadow_00.png", "width": 256, "height": 128},
    ]


def test_animations_keep_the_manifest_order_and_say_if_they_loop(config):
    data = build(config)
    assert [(a["name"], a["loop"]) for a in data["animations"]] == [("walk", True), ("idle", False)]
    assert data["animations"][0]["frames"] == 3


def test_each_animation_lists_its_directions_and_frames_in_order(config):
    walk = build(config)["animations"][0]
    assert list(walk["directions"]) == list(DIRECTIONS)
    for direction in DIRECTIONS:
        frames = walk["directions"][direction]
        assert [f["index"] for f in frames] == [0, 1, 2]
        assert [f["name"] for f in frames] == [f"cow_walk_{direction}_{i:03d}" for i in range(3)]


def test_a_frame_records_atlas_rectangle_offset_and_both_pivots_per_pass(config):
    frame = build(config)["animations"][0]["directions"]["sw"][1]
    assert frame["body"] == {
        "atlas": "cow_body_00",
        "rect": {"x": 5, "y": 2, "w": 41, "h": 80},
        "offset": {"x": 10, "y": 20},
        "pivot_canvas": {"x": 256.0, "y": 256.0},
        "pivot_trimmed": {"x": 246.0, "y": 236.0},
    }
    assert frame["shadow"] == {
        "empty": False,
        "atlas": "cow_shadow_00",
        "rect": {"x": 2, "y": 2, "w": 60, "h": 20},
        "offset": {"x": 30, "y": 90},
        "pivot_canvas": {"x": 256.0, "y": 256.0},
        "pivot_trimmed": {"x": 226.0, "y": 166.0},
    }


def test_a_fractional_pivot_is_kept_exactly(config):
    data = build(config, model=model(pivot_canvas=(255.5, 255.5)))
    body_entry = data["animations"][0]["directions"]["sw"][0]["body"]
    assert body_entry["pivot_canvas"] == {"x": 255.5, "y": 255.5}
    assert body_entry["pivot_trimmed"] == {"x": 245.5, "y": 235.5}


def test_a_frame_can_use_the_second_atlas_of_the_body_pass(config):
    rows = records()
    rows[0] = FrameRecord("walk", "sw", 0, body(atlas=1), shadow())
    first = build(config, records=rows)["animations"][0]["directions"]["sw"][0]
    assert first["body"]["atlas"] == "cow_body_01"


# ---- empty and missing shadows -----------------------------------------------------


def test_an_empty_shadow_is_marked_and_has_no_atlas_or_rectangle(config):
    data = build(config, records=records(shadow_entry=EMPTY))
    entry = data["animations"][0]["directions"]["sw"][0]["shadow"]
    assert entry == {"empty": True}


def test_a_model_without_shadow_has_no_shadow_pass_and_no_shadow_in_frames(config):
    rows = [
        FrameRecord(r.animation, r.direction, r.index, r.body, None) for r in records()
    ]
    data = build(config, model=model(has_shadow=False), records=rows, atlases={"body": ATLASES["body"]})
    assert "shadow" not in data["passes"]
    for animation in data["animations"]:
        for frames in animation["directions"].values():
            assert all("shadow" not in f for f in frames)


# ---- ordering and determinism (RF-23, RNF-1) ----------------------------------------


def test_the_output_does_not_depend_on_the_order_of_the_records(config):
    rows = records()
    shuffled = list(rows)
    random.Random(5).shuffle(shuffled)
    assert atlas_json.dumps(build(config, records=shuffled)) == atlas_json.dumps(build(config, records=rows))


def test_building_twice_gives_identical_text(config):
    assert atlas_json.dumps(build(config)) == atlas_json.dumps(build(config))


def test_the_text_is_valid_json_ending_in_a_newline_and_keeps_the_fixed_order(config):
    text = atlas_json.dumps(build(config))
    assert text.endswith("\n")
    parsed = json.loads(text)
    assert list(parsed)[:7] == ["format", "unit", "fps", "model", "type", "canvas", "directions"]
    assert [a["name"] for a in parsed["animations"]] == ["walk", "idle"]


def test_dumps_does_not_escape_non_ascii_text(config):
    data = build(config)
    data["note"] = "ñ"
    assert "ñ" in atlas_json.dumps(data)


def test_four_directions_only_list_those_four(config):
    data = build(config)
    assert data["directions"] == ["sw", "nw", "ne", "se"]
    assert set(data["animations"][0]["directions"]) == set(DIRECTIONS)


# ---- invalid input -------------------------------------------------------------------


def _error(config, **kwargs):
    with pytest.raises(ExportError) as raised:
        build(config, **kwargs)
    assert raised.value.exit_code == ExitCode.RENDER
    return raised.value


def test_a_missing_direction_is_an_error(config):
    rows = [r for r in records() if not (r.animation == "walk" and r.direction == "ne")]
    error = _error(config, records=rows)
    assert error.code == "json.incomplete"
    assert error.context["animation"] == "walk"
    assert error.context["direction"] == "ne"


def test_a_gap_in_the_frame_indexes_is_an_error(config):
    rows = [r for r in records() if not (r.animation == "walk" and r.direction == "sw" and r.index == 1)]
    assert _error(config, records=rows).code == "json.incomplete"


def test_directions_with_different_numbers_of_frames_are_an_error(config):
    rows = [r for r in records() if not (r.animation == "idle" and r.direction == "se" and r.index == 2)]
    assert _error(config, records=rows).code == "json.incomplete"


def test_a_record_for_an_unknown_animation_is_an_error(config):
    rows = records() + [FrameRecord("run", "sw", 0, body(), shadow())]
    assert _error(config, records=rows).code == "json.unknown_record"


def test_a_record_for_an_unknown_direction_is_an_error(config):
    rows = records() + [FrameRecord("walk", "s", 0, body(), shadow())]
    assert _error(config, records=rows).code == "json.unknown_record"


def test_a_repeated_record_is_an_error(config):
    rows = records()
    rows.append(rows[0])
    assert _error(config, records=rows).code == "json.unknown_record"


def test_an_empty_body_is_an_error(config):
    rows = records()
    rows[0] = FrameRecord("walk", "sw", 0, EMPTY, shadow())
    error = _error(config, records=rows)
    assert error.code == "json.invalid_entry"
    assert error.context["frame"] == "cow_walk_sw_000"


def test_a_missing_shadow_when_the_model_has_one_is_an_error(config):
    rows = records()
    rows[0] = FrameRecord("walk", "sw", 0, body(), None)
    assert _error(config, records=rows).code == "json.invalid_entry"


def test_a_shadow_when_the_model_has_none_is_an_error(config):
    error = _error(config, model=model(has_shadow=False), atlases={"body": ATLASES["body"]})
    assert error.code == "json.invalid_entry"


@pytest.mark.parametrize("atlas_number", [2, -1])
def test_an_atlas_that_does_not_exist_is_an_error(config, atlas_number):
    rows = records()
    rows[0] = FrameRecord("walk", "sw", 0, body(atlas=atlas_number), shadow())
    assert _error(config, records=rows).code == "json.invalid_entry"


def test_a_non_empty_entry_without_a_rectangle_is_an_error(config):
    rows = records()
    broken = PassEntry(empty=False, atlas=0, rect=None, offset=(0, 0))
    rows[0] = FrameRecord("walk", "sw", 0, broken, shadow())
    assert _error(config, records=rows).code == "json.invalid_entry"


def test_a_model_with_a_shadow_needs_the_shadow_atlases_list(config):
    error = _error(config, atlases={"body": ATLASES["body"]})
    assert error.code == "json.incomplete"


def test_an_animation_without_frames_is_an_error(config):
    error = _error(config, animations=ANIMATIONS + (AnimationInfo("run", False),))
    assert error.code == "json.incomplete"
    assert error.context["animation"] == "run"
