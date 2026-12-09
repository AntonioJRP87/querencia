"""The review package of the vertical slice (spec 007b, T18; RF-25, RF-26): the
size of each animal against the player, the durations of the jobs and the
Markdown summary for the art review."""
import json

import numpy as np
import pytest

from conftest import CONFIG_PATH
from painted_renderer import PaintedRenderer
from sprite_export import review, sheet
from sprite_export.config import load_config
from sprite_export.exported import ExportedModel
from sprite_export.pipeline import run
from sprite_export.progress import Progress


@pytest.fixture(scope="module")
def config():
    return load_config(CONFIG_PATH)


@pytest.fixture()
def model(tmp_path, config):
    """A dog in the 8 directions, so that the south one exists."""
    (tmp_path / "model.blend").write_bytes(b"b")
    manifest = {
        "model": "critter",
        "type": "dog",
        "directions": 8,
        "blend": "model.blend",
        "source": {"collection": "C"},
        "shadow": False,
        "canvas": 512,
        "animations": [{"name": "idle", "action": "idle", "start": 1, "end": 24, "loop": True}],
    }
    path = tmp_path / "m.json"
    path.write_text(json.dumps(manifest))
    run(path, config, PaintedRenderer(), tmp_path / "out", progress=Progress(lambda s: None))
    return ExportedModel(tmp_path / "out")


def test_the_silhouette_height_is_from_the_ground_to_the_highest_pixel_drawn(model):
    frame = model.frame("idle", "w", 0)
    top = np.flatnonzero(frame[:, :, 3].max(axis=1) > 0)[0]
    ground = int(round(model.pivot("idle", "w", 0)[1]))
    assert review.silhouette_height_px(model, "idle", "w") == ground - top


def test_the_notice_gives_the_share_of_the_player_and_whether_it_is_inside_the_range(model):
    height = review.silhouette_height_px(model, "idle", "w")
    share = height / sheet.PLAYER_HEIGHT_PX
    inside = review.height_notice(model, share, 0.05)
    assert inside.ok and inside.share == pytest.approx(share)
    assert inside.height_px == height and inside.player_px == sheet.PLAYER_HEIGHT_PX
    outside = review.height_notice(model, share + 0.2, 0.05)
    assert not outside.ok
    assert "%" in outside.text() and model.name in outside.text()


def test_a_direction_the_model_lacks_is_refused(model):
    with pytest.raises(ValueError, match="zz"):
        review.silhouette_height_px(model, "idle", "zz")


def test_the_jobs_durations_come_from_the_start_and_end_of_each_job():
    jobs = {
        "jobs": [
            {"name": "hen / export-model", "startedAt": "2026-12-09T09:00:00Z", "completedAt": "2026-12-09T09:09:24Z"},
            {"name": "joint-review", "startedAt": "2026-12-09T09:10:00Z", "completedAt": None},
            {"name": "border-collie / export-model", "startedAt": "2026-12-09T09:00:05Z", "completedAt": "2026-12-09T09:22:45Z"},
        ]
    }
    assert review.job_durations(jobs) == [("border-collie / export-model", 1360), ("hen / export-model", 564)]


def test_the_summary_lists_sheets_gifs_sizes_notices_and_times(model, tmp_path):
    notice = review.height_notice(model, 0.5, 0.05)
    text = review.summary(
        [model],
        [notice],
        [("hen / export-model", 564)],
        run_url="https://example.test/run/1",
        files=["joint_sheet.png", "critter_sheet.png", "critter_idle_s.gif"],
    )
    assert "https://example.test/run/1" in text
    assert "joint_sheet.png" in text and "critter_idle_s.gif" in text
    assert "9 min 24 s" in text
    assert "MiB" in text and "px" in text
    assert model.name in text
    assert "«s»" in text  # where to look at the face of each animal


def test_the_summary_works_without_jobs_or_a_link(model):
    text = review.summary([model], [], [], run_url=None, files=[])
    assert model.name in text


def test_a_job_that_is_still_running_is_not_listed():
    running = {"jobs": [{"name": "joint", "startedAt": "2026-12-09T09:10:00Z", "completedAt": "0001-01-01T00:00:00Z"}]}
    assert review.job_durations(running) == []


def test_the_duration_is_written_in_minutes_and_seconds():
    assert review.duration_text(564) == "9 min 24 s"
    assert review.duration_text(59) == "59 s"
    assert review.duration_text(3600) == "60 min 0 s"


def test_an_empty_first_frame_is_refused(model, monkeypatch):
    monkeypatch.setattr(model, "frame", lambda *args, **kwargs: np.zeros((8, 8, 4), dtype=np.uint8))
    with pytest.raises(ValueError, match="vacío"):
        review.silhouette_height_px(model, "idle", "w")
