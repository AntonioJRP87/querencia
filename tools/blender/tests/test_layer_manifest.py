"""The manifest of a layer of the player (spec 010, plan 3.1 and 3.2): the
fields ``layer``, ``holdout``, ``depth`` and ``atlas_group``."""
import pytest

from sprite_export import validation
from sprite_export.manifest import LayerSpec, build_manifest


def codes(report):
    return [e.code for e in report.errors]


def fields(report):
    return [e.context.get("field") for e in report.errors]


@pytest.fixture
def layer_data(manifest_data):
    """A valid manifest of the outfit workwear on the silhouette s1."""
    manifest_data.update(
        {
            "model": "player-outfit-workwear-s1",
            "type": "player",
            "canvas": 1024,
            "shadow": False,
            "source": {"collection": "Outfit_workwear"},
            "layer": {"kind": "outfit", "variant": "workwear", "silhouette": "s1"},
            "holdout": ["Body"],
            "depth": True,
            "render_box": True,
            "atlas_group": "clip",
        }
    )
    return manifest_data


def check(config, data):
    return validation.validate_manifest_data(data, config)


# ---- valid layers ----------------------------------------------------------------------------


def test_a_layer_with_every_field_is_valid(config, layer_data):
    assert check(config, layer_data).ok


def test_the_layer_fields_reach_the_manifest(config, layer_data, tmp_path):
    manifest = build_manifest(layer_data, tmp_path, config)

    assert manifest.layer == LayerSpec(kind="outfit", variant="workwear", silhouette="s1")
    assert manifest.holdout == ("Body",)
    assert manifest.depth is True
    assert manifest.atlas_group == "clip"
    assert manifest.render_box is True


def test_without_the_layer_fields_a_manifest_is_as_before(config, manifest_data, tmp_path):
    manifest = build_manifest(manifest_data, tmp_path, config)

    assert manifest.layer is None
    assert manifest.holdout == ()
    assert manifest.depth is False
    assert manifest.atlas_group == "model"
    assert manifest.render_box is False


@pytest.mark.parametrize(
    ("layer", "holdout"),
    [
        ({"kind": "body", "silhouette": "s2"}, None),
        ({"kind": "features", "silhouette": "s1"}, ["Body"]),
        ({"kind": "hair", "variant": "short", "silhouette": "s1"}, ["Body"]),
        ({"kind": "tool", "variant": "hoe"}, ["Body"]),
    ],
)
def test_every_kind_of_layer_is_valid(config, layer_data, layer, holdout):
    layer_data["layer"] = layer
    if holdout is None:
        del layer_data["holdout"]
    else:
        layer_data["holdout"] = holdout
    assert check(config, layer_data).ok


def test_a_tool_has_no_silhouette_in_its_spec(config, layer_data, tmp_path):
    layer_data["layer"] = {"kind": "tool", "variant": "hoe"}
    manifest = build_manifest(layer_data, tmp_path, config)
    assert manifest.layer == LayerSpec(kind="tool", variant="hoe", silhouette=None)


def test_holdout_depth_and_atlas_group_can_be_used_without_a_layer(config, manifest_data):
    manifest_data.update({"holdout": ["Ground"], "depth": True, "atlas_group": "clip"})
    assert check(config, manifest_data).ok


# ---- the field layer ---------------------------------------------------------------------------


def test_a_layer_must_be_an_object(config, layer_data):
    layer_data["layer"] = "outfit"
    report = check(config, layer_data)
    assert codes(report) == ["manifest.invalid_field"]
    assert fields(report) == ["layer"]


def test_an_unknown_kind_of_layer_is_reported(config, layer_data):
    layer_data["layer"]["kind"] = "hat"
    report = check(config, layer_data)
    assert codes(report) == ["manifest.unknown_layer_kind"]
    assert fields(report) == ["layer.kind"]


def test_an_unknown_field_of_the_layer_is_reported(config, layer_data):
    layer_data["layer"]["colour"] = "red"
    report = check(config, layer_data)
    assert codes(report) == ["manifest.unknown_field"]
    assert fields(report) == ["layer.colour"]


@pytest.mark.parametrize(
    ("layer", "field"),
    [
        ({"kind": "outfit", "silhouette": "s1"}, "layer.variant"),
        ({"kind": "hair", "variant": "short"}, "layer.silhouette"),
        ({"kind": "tool"}, "layer.variant"),
        ({"silhouette": "s1"}, "layer.kind"),
    ],
)
def test_a_missing_field_of_the_layer_is_reported(config, layer_data, layer, field):
    layer_data["layer"] = layer
    report = check(config, layer_data)
    assert "manifest.missing_field" in codes(report)
    assert field in fields(report)


@pytest.mark.parametrize(
    ("layer", "field"),
    [
        ({"kind": "body", "variant": "x", "silhouette": "s1"}, "layer.variant"),
        ({"kind": "features", "variant": "x", "silhouette": "s1"}, "layer.variant"),
        ({"kind": "tool", "variant": "hoe", "silhouette": "s1"}, "layer.silhouette"),
    ],
)
def test_a_field_that_the_kind_does_not_have_is_reported(config, layer_data, layer, field):
    layer_data["layer"] = layer
    if layer["kind"] == "body":
        del layer_data["holdout"]
    report = check(config, layer_data)
    assert codes(report) == ["manifest.invalid_field"]
    assert fields(report) == [field]


@pytest.mark.parametrize("value", ["", 3, None])
def test_the_variant_and_the_silhouette_must_be_names(config, layer_data, value):
    layer_data["layer"]["variant"] = value
    layer_data["layer"]["silhouette"] = value
    report = check(config, layer_data)
    assert codes(report) == ["manifest.invalid_field", "manifest.invalid_field"]
    assert fields(report) == ["layer.variant", "layer.silhouette"]


def test_a_layer_is_only_for_the_player(config, layer_data):
    layer_data["type"] = "dog"
    report = check(config, layer_data)
    assert codes(report) == ["manifest.layer_not_player"]
    assert fields(report) == ["layer"]


@pytest.mark.parametrize("shadow", [True, None])
def test_a_layer_of_the_player_has_no_shadow(config, layer_data, shadow):
    if shadow is None:
        del layer_data["shadow"]  # the default is true
    else:
        layer_data["shadow"] = shadow
    report = check(config, layer_data)
    assert codes(report) == ["manifest.layer_shadow"]
    assert fields(report) == ["shadow"]


# ---- holdout ---------------------------------------------------------------------------------


def test_the_body_is_not_held_out_by_anything(config, layer_data):
    layer_data["layer"] = {"kind": "body", "silhouette": "s1"}
    report = check(config, layer_data)
    assert codes(report) == ["manifest.holdout_on_body"]
    assert fields(report) == ["holdout"]


@pytest.mark.parametrize("value", ["Body", [], ["Body", ""], ["Body", 3]])
def test_the_holdout_must_be_a_list_of_collection_names(config, layer_data, value):
    layer_data["holdout"] = value
    report = check(config, layer_data)
    assert codes(report) == ["manifest.invalid_field"]
    assert fields(report) == ["holdout"]


def test_a_collection_held_out_twice_is_reported(config, layer_data):
    layer_data["holdout"] = ["Body", "Body"]
    report = check(config, layer_data)
    assert codes(report) == ["manifest.invalid_field"]
    assert fields(report) == ["holdout"]


def test_the_source_cannot_be_held_out(config, layer_data):
    layer_data["holdout"] = ["Body", "Outfit_workwear"]
    report = check(config, layer_data)
    assert codes(report) == ["manifest.invalid_field"]
    assert fields(report) == ["holdout"]


def test_render_box_must_be_true_or_false(config, layer_data):
    layer_data["render_box"] = "yes"
    report = check(config, layer_data)
    assert codes(report) == ["manifest.invalid_field"]
    assert fields(report) == ["render_box"]


def test_the_origin_check_is_on_by_default_and_can_be_turned_off(config, manifest_data, tmp_path):
    assert build_manifest(manifest_data, tmp_path, config).origin_check is True
    manifest_data["origin_check"] = False
    assert build_manifest(manifest_data, tmp_path, config).origin_check is False


def test_origin_check_must_be_true_or_false(config, layer_data):
    layer_data["origin_check"] = "no"
    report = check(config, layer_data)
    assert codes(report) == ["manifest.invalid_field"]
    assert fields(report) == ["origin_check"]


def test_a_layer_cannot_turn_off_the_origin_check(config, layer_data):
    layer_data["origin_check"] = False
    report = check(config, layer_data)
    assert codes(report) == ["manifest.layer_origin_check"]
    assert fields(report) == ["origin_check"]


# ---- depth and atlas_group -------------------------------------------------------------------


def test_depth_must_be_true_or_false(config, layer_data):
    layer_data["depth"] = "yes"
    report = check(config, layer_data)
    assert codes(report) == ["manifest.invalid_field"]
    assert fields(report) == ["depth"]


@pytest.mark.parametrize("value", ["animation", 1, None])
def test_an_unknown_atlas_group_is_reported(config, layer_data, value):
    layer_data["atlas_group"] = value
    report = check(config, layer_data)
    assert codes(report) == ["manifest.unknown_atlas_group"]
    assert fields(report) == ["atlas_group"]


def test_every_error_of_a_layer_comes_together(config, layer_data):
    layer_data.update(
        {
            "type": "dog",
            "shadow": True,
            "depth": 1,
            "atlas_group": "x",
            "holdout": "Body",
        }
    )
    layer_data["layer"]["kind"] = "hat"
    report = check(config, layer_data)
    assert sorted(codes(report)) == sorted(
        [
            "manifest.unknown_layer_kind",
            "manifest.layer_not_player",
            "manifest.layer_shadow",
            "manifest.invalid_field",
            "manifest.invalid_field",
            "manifest.unknown_atlas_group",
        ]
    )
    assert all(e.context.get("model") == "player-outfit-workwear-s1" for e in report.errors)

