import pytest

from sprite_export.progress import Progress, format_duration


class Clock:
    def __init__(self):
        self.now = 100.0

    def __call__(self):
        return self.now


def make():
    lines, clock = [], Clock()
    return Progress(lines.append, clock), lines, clock


@pytest.mark.parametrize(
    "seconds, text",
    [(0, "0 s"), (0.4, "0 s"), (44.6, "45 s"), (59.4, "59 s"), (60, "1 min 0 s"), (185, "3 min 5 s"),
     (3599, "59 min 59 s"), (3720, "1 h 2 min"), (-5, "0 s")],
)
def test_durations_are_short_for_people(seconds, text):
    assert format_duration(seconds) == text


def test_the_estimate_comes_after_the_first_frame_only():
    progress, lines, clock = make()
    progress.start(100)
    clock.now += 2
    progress.frame_done()
    assert lines == ["Tiempo total estimado: 3 min 20 s"]
    clock.now += 2
    progress.frame_done()
    assert len(lines) == 1


def test_a_direction_line_names_animation_direction_and_count():
    progress, lines, clock = make()
    progress.start(10)
    clock.now += 1
    progress.frame_done()
    lines.clear()
    clock.now += 4  # 5 s for 1 frame so far... remaining uses the average
    progress.direction_done("walk", "sw", 12, 12)
    assert lines == ["walk · sw: 12/12 · quedan ~45 s"]


def test_without_frames_done_there_is_no_remaining_estimate():
    progress, lines, _ = make()
    progress.start(10)
    progress.direction_done("walk", "sw", 1, 1)
    assert lines == ["walk · sw: 1/1"]


def test_the_remaining_time_never_goes_negative():
    progress, lines, clock = make()
    progress.start(1)
    progress.frame_done()
    progress.frame_done()
    lines.clear()
    progress.direction_done("a", "s", 1, 1)
    assert lines == ["a · s: 1/1 · quedan ~0 s"]


def test_info_and_warning_lines():
    progress, lines, _ = make()
    progress.info("hola")
    progress.warning("cuidado")
    assert lines == ["hola", "Aviso: cuidado"]


def test_no_estimate_when_there_are_no_frames():
    progress, lines, _ = make()
    progress.start(0)
    progress.frame_done()
    assert lines == []


def test_the_default_emitter_and_clock_work(capsys):
    progress = Progress()
    progress.info("x")
    progress.start(2)
    progress.frame_done()
    assert "x" in capsys.readouterr().out


def test_without_start_the_elapsed_time_is_zero():
    progress, lines, _ = make()
    progress.frame_done()
    progress.direction_done("a", "s", 1, 1)
    assert lines == ["a · s: 1/1"]
