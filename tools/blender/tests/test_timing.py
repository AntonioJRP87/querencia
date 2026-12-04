import pytest

from sprite_export import timing
from sprite_export.errors import ExportError


# ---- half up --------------------------------------------------------------


@pytest.mark.parametrize(
    "value,expected",
    [(0.0, 0), (0.49, 0), (0.5, 1), (1.5, 2), (2.5, 3), (12.5, 13), (12.499999999999998, 13)],
)
def test_half_up_rounds_ties_upwards_even_with_float_noise(value, expected):
    assert timing.half_up(value) == expected


# ---- number of frames -----------------------------------------------------


def test_one_second_at_24_fps_is_12_frames():
    assert timing.frame_count(1, 24, 24) == 12


def test_two_seconds_at_24_fps_is_24_frames():
    assert timing.frame_count(1, 48, 24) == 24


def test_the_range_is_inclusive_and_the_tie_goes_up():
    # 25 frames at 24 fps are 12.5 output frames.
    assert timing.frame_count(1, 25, 24) == 13
    # 5 frames at 24 fps are 2.5 output frames (banker's rounding would give 2).
    assert timing.frame_count(1, 5, 24) == 3


def test_a_single_frame_range_gives_one_frame():
    assert timing.frame_count(7, 7, 24) == 1
    assert timing.frame_count(7, 7, 12) == 1


def test_the_minimum_is_one_frame():
    assert timing.frame_count(1, 1, 240) == 1


def test_the_output_rate_is_a_parameter():
    assert timing.frame_count(1, 24, 24, fps=24) == 24
    assert timing.frame_count(1, 24, 24, fps=12) == 12


def test_a_source_rate_that_is_not_an_integer():
    # 24 frames at 23.976 fps last 1.001 s.
    assert timing.frame_count(1, 24, 23.976) == 12


@pytest.mark.parametrize(
    "start,end,fps",
    [(5, 4, 24), (1, 24, 0), (1, 24, -24), (1.5, 24, 24), (1, 24.5, 24), (True, 24, 24)],
)
def test_an_invalid_range_or_rate_is_an_error(start, end, fps):
    with pytest.raises(ExportError) as raised:
        timing.frame_count(start, end, fps)
    assert raised.value.code == "timing.invalid_range"


# ---- source frames --------------------------------------------------------


def test_a_loop_of_one_second_at_24_fps_takes_every_other_frame_without_the_next_cycle():
    frames = timing.source_frames(1, 24, 24, loop=True)
    assert frames == [1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23]


def test_a_loop_never_reaches_the_frame_that_would_start_the_next_cycle():
    frames = timing.source_frames(1, 24, 24, loop=True)
    assert frames[-1] < 24 + 1
    assert frames[-1] != frames[0]


def test_a_non_loop_ends_on_the_last_frame_of_the_range():
    frames = timing.source_frames(1, 25, 24, loop=False)
    assert len(frames) == 13
    assert frames[0] == 1
    assert frames[-1] == 25


def test_a_non_loop_spreads_the_instants_from_the_first_to_the_last_frame():
    assert timing.source_frames(1, 24, 24, loop=False) == [
        1, 3, 5, 7, 9, 11, 14, 16, 18, 20, 22, 24,
    ]


def test_a_source_below_12_fps_repeats_frames():
    frames = timing.source_frames(1, 6, 6, loop=False)
    assert len(frames) == 12
    assert frames[0] == 1
    assert frames[-1] == 6
    assert len(set(frames)) == 6
    assert frames == sorted(frames)


def test_a_loop_below_12_fps_repeats_frames_and_stays_in_range():
    frames = timing.source_frames(1, 6, 6, loop=True)
    assert len(frames) == 12
    assert min(frames) == 1
    assert max(frames) <= 6
    assert frames == sorted(frames)


def test_a_single_frame_is_the_start_frame():
    assert timing.source_frames(7, 7, 24, loop=False) == [7]
    assert timing.source_frames(7, 7, 24, loop=True) == [7]


def test_a_range_not_starting_at_one():
    assert timing.source_frames(10, 33, 24, loop=True)[0] == 10
    assert timing.source_frames(10, 34, 24, loop=False)[-1] == 34


@pytest.mark.parametrize("loop", [True, False])
@pytest.mark.parametrize("source_fps", [6, 12, 24, 25, 30, 60])
@pytest.mark.parametrize("length", [1, 2, 5, 24, 25, 48, 101])
def test_frames_are_always_in_range_in_order_and_as_many_as_counted(length, source_fps, loop):
    start, end = 3, 3 + length - 1
    frames = timing.source_frames(start, end, source_fps, loop=loop)
    assert len(frames) == timing.frame_count(start, end, source_fps)
    assert frames[0] == start
    assert all(start <= f <= end for f in frames)
    assert frames == sorted(frames)
    if not loop and len(frames) > 1:
        assert frames[-1] == end


def test_an_invalid_range_is_an_error_here_too():
    with pytest.raises(ExportError) as raised:
        timing.source_frames(5, 4, 24, loop=False)
    assert raised.value.code == "timing.invalid_range"
