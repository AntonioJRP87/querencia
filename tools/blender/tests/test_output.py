import json
import os
import signal

import pytest

from sprite_export.errors import ExitCode, ExportError
from sprite_export.output import (
    COMMIT_JOURNAL,
    LOCK_NAME,
    REGISTRY_NAME,
    STAGING_NAME,
    OutputSession,
    read_registry,
)


class Crash(BaseException):
    """Simulates the process dying in the middle of the commit."""


def export(out, files, **kwargs):
    with OutputSession(out, **kwargs) as session:
        for name, data in files.items():
            session.write_bytes(name, data)
        session.commit()


def listing(out):
    return sorted(
        str(p.relative_to(out)).replace(os.sep, "/") for p in out.rglob("*") if p.is_file()
    )


def mover_failing_at(n, error):
    calls = {"count": 0}

    def mover(src, dst):
        calls["count"] += 1
        if calls["count"] == n:
            raise error
        os.replace(src, dst)

    return mover


# ---- correct writing ---------------------------------------------------------------


def test_a_first_export_writes_files_and_the_registry(tmp_path):
    out = tmp_path / "cow"
    export(out, {"a.png": b"A", "cow.json": b"{}"})
    assert (out / "a.png").read_bytes() == b"A"
    assert listing(out) == [REGISTRY_NAME, "a.png", "cow.json"]
    assert read_registry(out) == ["a.png", "cow.json"]


def test_the_output_folder_is_created_with_its_parents(tmp_path):
    out = tmp_path / "build" / "sprites" / "cow"
    export(out, {"a.png": b"A"})
    assert (out / "a.png").is_file()


def test_the_output_path_being_a_file_is_an_error(tmp_path):
    (tmp_path / "cow").write_text("x")
    with pytest.raises(ExportError) as raised:
        OutputSession(tmp_path / "cow").__enter__()
    assert raised.value.code == "output.not_a_folder"


def test_nothing_is_left_behind_after_a_good_export(tmp_path):
    export(tmp_path, {"a.png": b"A"})
    assert not (tmp_path / LOCK_NAME).exists()
    assert not (tmp_path / STAGING_NAME).exists()
    assert not (tmp_path / COMMIT_JOURNAL).exists()
    assert not (tmp_path / ".querencia_backup").exists()


def test_files_in_subfolders_are_written_and_registered(tmp_path):
    export(tmp_path, {"raw/walk/f001.png": b"R", "a.png": b"A"})
    assert (tmp_path / "raw" / "walk" / "f001.png").read_bytes() == b"R"
    assert read_registry(tmp_path) == ["a.png", "raw/walk/f001.png"]


@pytest.mark.parametrize(
    "name", ["../x.png", "/abs.png", "a/../../x", "", ".querencia_export", ".querencia_tmp/x", "a\\b"]
)
def test_unsafe_or_reserved_names_are_refused(tmp_path, name):
    with OutputSession(tmp_path) as session:
        with pytest.raises(ExportError) as raised:
            session.write_bytes(name, b"x")
    assert raised.value.code == "output.invalid_name"


def test_committing_twice_is_an_error(tmp_path):
    with OutputSession(tmp_path) as session:
        session.write_bytes("a.png", b"A")
        session.commit()
        with pytest.raises(ExportError) as raised:
            session.commit()
    assert raised.value.code == "output.already_committed"


# ---- foreign files and replacement ----------------------------------------------------


def test_foreign_files_are_untouched(tmp_path):
    (tmp_path / "notes.txt").write_text("mine")
    (tmp_path / "sub").mkdir()
    (tmp_path / "sub" / "keep.bin").write_bytes(b"k")
    export(tmp_path, {"a.png": b"A"})
    export(tmp_path, {"b.png": b"B"})
    assert (tmp_path / "notes.txt").read_text() == "mine"
    assert (tmp_path / "sub" / "keep.bin").read_bytes() == b"k"


def test_a_new_export_replaces_only_what_the_old_registry_lists(tmp_path):
    export(tmp_path, {"a.png": b"A1", "old.png": b"O"})
    (tmp_path / "foreign.txt").write_text("f")
    export(tmp_path, {"a.png": b"A2", "new.png": b"N"})
    assert listing(tmp_path) == [REGISTRY_NAME, "a.png", "foreign.txt", "new.png"]
    assert (tmp_path / "a.png").read_bytes() == b"A2"
    assert read_registry(tmp_path) == ["a.png", "new.png"]


def test_a_foreign_file_with_a_new_name_is_an_error_before_touching_anything(tmp_path):
    (tmp_path / "a.png").write_bytes(b"foreign")
    with OutputSession(tmp_path) as session:
        session.write_bytes("a.png", b"A")
        with pytest.raises(ExportError) as raised:
            session.commit()
    assert raised.value.code == "output.foreign_file"
    assert (tmp_path / "a.png").read_bytes() == b"foreign"
    assert listing(tmp_path) == ["a.png"]


def test_folders_emptied_by_the_replacement_are_removed(tmp_path):
    export(tmp_path, {"raw/f.png": b"R", "a.png": b"A"})
    export(tmp_path, {"a.png": b"A"})
    assert not (tmp_path / "raw").exists()


def test_the_registry_only_lists_what_was_written(tmp_path):
    export(tmp_path, {"a.png": b"A"})
    data = json.loads((tmp_path / REGISTRY_NAME).read_text())
    assert data == {"format": "1", "files": ["a.png"]}


@pytest.mark.parametrize(
    "content",
    ["not json", "[]", '{"files": "x"}', '{"files": ["../evil"]}', '{"files": ["/abs"]}', '{"files": [3]}'],
)
def test_a_broken_registry_is_an_error_and_nothing_is_touched(tmp_path, content):
    (tmp_path / "a.png").write_bytes(b"keep")
    (tmp_path / REGISTRY_NAME).write_text(content)
    with pytest.raises(ExportError) as raised:
        export(tmp_path, {"b.png": b"B"})
    assert raised.value.code == "output.registry_invalid"
    assert (tmp_path / "a.png").read_bytes() == b"keep"
    assert not (tmp_path / LOCK_NAME).exists()


def test_reading_a_missing_registry_gives_an_empty_list(tmp_path):
    assert read_registry(tmp_path) == []


# ---- lock -------------------------------------------------------------------------------


def test_an_existing_lock_is_an_error_with_instructions(tmp_path):
    (tmp_path / LOCK_NAME).write_text("pid=1234 host=other")
    with pytest.raises(ExportError) as raised:
        OutputSession(tmp_path).__enter__()
    error = raised.value
    assert error.code == "output.locked"
    assert error.exit_code == ExitCode.LOCKED
    assert "pid=1234 host=other" in error.message
    assert LOCK_NAME in error.message
    assert "borra" in error.message.lower()
    assert (tmp_path / LOCK_NAME).exists()  # not ours: left alone


def test_a_second_session_cannot_start_while_one_is_open(tmp_path):
    with OutputSession(tmp_path):
        with pytest.raises(ExportError) as raised:
            OutputSession(tmp_path).__enter__()
        assert raised.value.code == "output.locked"
    OutputSession(tmp_path).__enter__().close()


def test_the_lock_names_who_holds_it(tmp_path):
    with OutputSession(tmp_path):
        assert f"pid={os.getpid()}" in (tmp_path / LOCK_NAME).read_text()


def test_the_lock_is_released_after_an_error(tmp_path):
    with pytest.raises(RuntimeError):
        with OutputSession(tmp_path):
            raise RuntimeError("boom")
    assert not (tmp_path / LOCK_NAME).exists()


# ---- interruption before the commit -------------------------------------------------------


@pytest.mark.parametrize("error", [RuntimeError("fail"), KeyboardInterrupt()])
def test_an_interruption_before_the_commit_leaves_the_previous_output_intact(tmp_path, error):
    export(tmp_path, {"a.png": b"OLD"})
    before = {name: (tmp_path / name).read_bytes() for name in listing(tmp_path)}
    with pytest.raises(type(error)):
        with OutputSession(tmp_path) as session:
            session.write_bytes("a.png", b"NEW")
            session.write_bytes("b.png", b"B")
            raise error
    after = {name: (tmp_path / name).read_bytes() for name in listing(tmp_path)}
    assert after == before
    assert not (tmp_path / STAGING_NAME).exists()
    assert not (tmp_path / LOCK_NAME).exists()


def test_leaving_without_committing_discards_the_staging(tmp_path):
    with OutputSession(tmp_path) as session:
        session.write_bytes("a.png", b"A")
    assert listing(tmp_path) == []


def test_a_stale_staging_folder_is_emptied_at_start(tmp_path):
    (tmp_path / STAGING_NAME).mkdir()
    (tmp_path / STAGING_NAME / "junk.png").write_bytes(b"J")
    export(tmp_path, {"a.png": b"A"})
    assert listing(tmp_path) == [REGISTRY_NAME, "a.png"]


# ---- failure in the middle of the commit -----------------------------------------------------


def test_a_failure_during_the_commit_is_undone_at_once(tmp_path):
    export(tmp_path, {"a.png": b"OLD", "old.png": b"O"})
    with pytest.raises(ExportError) as raised:
        export(
            tmp_path,
            {"a.png": b"NEW", "b.png": b"B"},
            mover=mover_failing_at(4, OSError("disco lleno")),
        )
    assert raised.value.code == "output.commit_failed"
    assert raised.value.exit_code == ExitCode.RENDER
    assert (tmp_path / "a.png").read_bytes() == b"OLD"
    assert (tmp_path / "old.png").read_bytes() == b"O"
    assert read_registry(tmp_path) == ["a.png", "old.png"]
    assert listing(tmp_path) == [REGISTRY_NAME, "a.png", "old.png"]
    assert not (tmp_path / LOCK_NAME).exists()


@pytest.mark.parametrize("crash_at", [1, 2, 3, 4, 5, 6])
def test_a_crash_during_the_commit_is_repaired_by_the_next_start(tmp_path, crash_at):
    export(tmp_path, {"a.png": b"OLD", "old.png": b"O"})
    (tmp_path / "foreign.txt").write_text("f")
    with pytest.raises(Crash):
        export(
            tmp_path,
            {"a.png": b"NEW", "b.png": b"B"},
            mover=mover_failing_at(crash_at, Crash()),
        )
    assert (tmp_path / COMMIT_JOURNAL).exists()  # waiting for the next start
    with OutputSession(tmp_path):
        assert not (tmp_path / COMMIT_JOURNAL).exists()
    assert (tmp_path / "a.png").read_bytes() == b"OLD"
    assert (tmp_path / "old.png").read_bytes() == b"O"
    assert (tmp_path / "foreign.txt").read_text() == "f"
    assert listing(tmp_path) == [REGISTRY_NAME, "a.png", "foreign.txt", "old.png"]
    assert read_registry(tmp_path) == ["a.png", "old.png"]
    assert not (tmp_path / ".querencia_backup").exists()
    assert not (tmp_path / STAGING_NAME).exists()


def test_a_crash_on_a_first_export_leaves_the_folder_clean_after_recovery(tmp_path):
    with pytest.raises(Crash):
        export(tmp_path, {"a.png": b"A", "b.png": b"B"}, mover=mover_failing_at(2, Crash()))
    with OutputSession(tmp_path):
        pass
    assert listing(tmp_path) == []


def test_the_recovery_runs_before_the_export_that_follows(tmp_path):
    export(tmp_path, {"a.png": b"OLD"})
    with pytest.raises(Crash):
        export(tmp_path, {"a.png": b"NEW"}, mover=mover_failing_at(2, Crash()))
    export(tmp_path, {"c.png": b"C"})
    assert listing(tmp_path) == [REGISTRY_NAME, "c.png"]


def test_a_broken_journal_is_an_error(tmp_path):
    (tmp_path / COMMIT_JOURNAL).write_text("garbage")
    with pytest.raises(ExportError) as raised:
        OutputSession(tmp_path).__enter__()
    assert raised.value.code == "output.journal_invalid"
    assert not (tmp_path / LOCK_NAME).exists()


# ---- signals ---------------------------------------------------------------------------------


def test_signals_are_ignored_during_the_commit_and_restored_after(tmp_path):
    seen = {}

    def mover(src, dst):
        seen["int"] = signal.getsignal(signal.SIGINT)
        seen["term"] = signal.getsignal(signal.SIGTERM)
        os.replace(src, dst)

    before = (signal.getsignal(signal.SIGINT), signal.getsignal(signal.SIGTERM))
    export(tmp_path, {"a.png": b"A"}, mover=mover)
    assert seen == {"int": signal.SIG_IGN, "term": signal.SIG_IGN}
    assert (signal.getsignal(signal.SIGINT), signal.getsignal(signal.SIGTERM)) == before


def test_signals_are_restored_after_a_failed_commit(tmp_path):
    before = signal.getsignal(signal.SIGINT)
    with pytest.raises(ExportError):
        export(tmp_path, {"a.png": b"A"}, mover=mover_failing_at(1, OSError("x")))
    assert signal.getsignal(signal.SIGINT) == before


def test_a_commit_outside_the_main_thread_still_works(tmp_path):
    import threading

    errors = []

    def run():
        try:
            export(tmp_path, {"a.png": b"A"})
        except BaseException as error:  # pragma: no cover
            errors.append(error)

    thread = threading.Thread(target=run)
    thread.start()
    thread.join()
    assert errors == []
    assert (tmp_path / "a.png").exists()


def test_a_folder_with_foreign_files_is_not_removed_by_the_replacement(tmp_path):
    export(tmp_path, {"raw/f.png": b"R"})
    (tmp_path / "raw" / "mine.txt").write_text("m")
    export(tmp_path, {"a.png": b"A"})
    assert (tmp_path / "raw" / "mine.txt").read_text() == "m"
    assert not (tmp_path / "raw" / "f.png").exists()


def test_an_unreadable_lock_is_still_reported_as_locked(tmp_path):
    (tmp_path / LOCK_NAME).mkdir()
    with pytest.raises(ExportError) as raised:
        OutputSession(tmp_path).__enter__()
    assert raised.value.code == "output.locked"
    assert "desconocido" in raised.value.message


# ---- review fixes: the commit point, syncing, leftovers --------------------------------------------


@pytest.mark.parametrize("step", [1, 2])
def test_a_crash_while_cleaning_up_after_the_commit_keeps_the_new_export(
    tmp_path, monkeypatch, step
):
    from sprite_export import output as output_module

    export(tmp_path, {"a.png": b"OLD", "old.png": b"O"})
    real, calls = output_module.shutil.rmtree, {"n": 0}

    def crashing(path, *args, **kwargs):
        calls["n"] += 1
        if calls["n"] == step:
            raise Crash()
        return real(path, *args, **kwargs)

    with pytest.raises(Crash):
        with OutputSession(tmp_path) as session:
            session.write_bytes("a.png", b"NEW")
            session.write_bytes("b.png", b"B")
            calls["n"] = 0
            monkeypatch.setattr(output_module.shutil, "rmtree", crashing)
            session.commit()
    monkeypatch.undo()
    with OutputSession(tmp_path):
        pass
    assert (tmp_path / "a.png").read_bytes() == b"NEW"
    assert (tmp_path / "b.png").read_bytes() == b"B"
    assert not (tmp_path / "old.png").exists()
    assert read_registry(tmp_path) == ["a.png", "b.png"]
    assert listing(tmp_path) == [REGISTRY_NAME, "a.png", "b.png"]
    assert not (tmp_path / ".querencia_backup").exists()


def test_a_crash_removing_the_journal_is_undone_by_the_next_start(tmp_path, monkeypatch):
    from sprite_export import output as output_module

    export(tmp_path, {"a.png": b"OLD", "old.png": b"O"})
    real = output_module.Path.unlink

    def crashing(self, *args, **kwargs):
        if self.name == COMMIT_JOURNAL:
            raise Crash()
        return real(self, *args, **kwargs)

    with pytest.raises(Crash):
        with OutputSession(tmp_path) as session:
            session.write_bytes("a.png", b"NEW")
            monkeypatch.setattr(output_module.Path, "unlink", crashing)
            session.commit()
    monkeypatch.undo()
    with OutputSession(tmp_path):
        pass
    assert (tmp_path / "a.png").read_bytes() == b"OLD"
    assert (tmp_path / "old.png").read_bytes() == b"O"


def test_leftovers_of_a_finished_commit_are_cleaned_at_the_next_start(tmp_path):
    export(tmp_path, {"a.png": b"A"})
    (tmp_path / ".querencia_backup").mkdir()
    (tmp_path / ".querencia_backup" / "x.png").write_bytes(b"x")
    (tmp_path / (COMMIT_JOURNAL + ".tmp")).write_text("half")
    with OutputSession(tmp_path):
        pass
    assert listing(tmp_path) == [REGISTRY_NAME, "a.png"]


def test_data_is_synced_before_the_moves_and_folders_after(tmp_path, monkeypatch):
    events = []
    real_fsync = os.fsync

    def spy(descriptor):
        events.append("fsync")
        real_fsync(descriptor)

    def mover(source, target):
        events.append("move")
        os.replace(source, target)

    monkeypatch.setattr(os, "fsync", spy)
    export(tmp_path, {"a.png": b"A"}, mover=mover)
    first = events.index("move")
    last = len(events) - 1 - events[::-1].index("move")
    assert events[:first].count("fsync") >= 3  # the file, the registry and the journal
    assert "fsync" in events[last + 1 :]


def test_a_folder_that_cannot_be_synced_does_not_stop_the_export(tmp_path, monkeypatch):
    real_open = os.open

    def refusing(path, flags, *args, **kwargs):
        if flags == os.O_RDONLY:
            raise PermissionError("no se puede abrir la carpeta")
        return real_open(path, flags, *args, **kwargs)

    monkeypatch.setattr(os, "open", refusing)
    export(tmp_path, {"a.png": b"A"})
    assert (tmp_path / "a.png").exists()


def test_a_failure_writing_the_journal_leaves_nothing_behind(tmp_path, monkeypatch):
    from sprite_export import output as output_module

    export(tmp_path, {"a.png": b"OLD"})

    def full_disk(source, target):
        raise OSError("disco lleno")

    with pytest.raises(ExportError) as raised:
        with OutputSession(tmp_path) as session:
            session.write_bytes("a.png", b"NEW")
            monkeypatch.setattr(output_module.os, "replace", full_disk)
            session.commit()
    monkeypatch.undo()
    assert raised.value.code == "output.commit_failed"
    assert (tmp_path / "a.png").read_bytes() == b"OLD"
    assert listing(tmp_path) == [REGISTRY_NAME, "a.png"]


def test_folders_created_for_a_failed_export_are_removed(tmp_path):
    out = tmp_path / "build" / "sprites" / "cow"
    with pytest.raises(RuntimeError):
        with OutputSession(out):
            raise RuntimeError("boom")
    assert not (tmp_path / "build").exists()


def test_existing_folders_are_never_removed(tmp_path):
    (tmp_path / "build").mkdir()
    (tmp_path / "build" / "mine.txt").write_text("m")
    with pytest.raises(RuntimeError):
        with OutputSession(tmp_path / "build" / "sprites" / "cow"):
            raise RuntimeError("boom")
    assert (tmp_path / "build" / "mine.txt").exists()
    assert not (tmp_path / "build" / "sprites").exists()


def test_a_committed_export_keeps_its_folder(tmp_path):
    export(tmp_path / "new" / "cow", {"a.png": b"A"})
    assert (tmp_path / "new" / "cow" / "a.png").exists()


def test_a_created_folder_that_is_no_longer_empty_is_left_alone(tmp_path):
    out = tmp_path / "new" / "cow"
    with pytest.raises(RuntimeError):
        with OutputSession(out):
            (out / "someone.txt").write_text("hi")
            raise RuntimeError("boom")
    assert (out / "someone.txt").exists()


def test_a_folder_whose_sync_fails_does_not_stop_the_export(tmp_path, monkeypatch):
    import stat

    real_fsync = os.fsync

    def picky(descriptor):
        if stat.S_ISDIR(os.fstat(descriptor).st_mode):
            raise OSError("no soportado")
        real_fsync(descriptor)

    monkeypatch.setattr(os, "fsync", picky)
    export(tmp_path, {"a.png": b"A"})
    assert (tmp_path / "a.png").exists()


def test_signal_handlers_installed_outside_python_are_restored_to_the_default(tmp_path, monkeypatch):
    """Blender installs its own C handlers: Python sees them as None and
    signal.signal refuses to set None back."""
    calls = []

    def fake_signal(number, handler):
        if handler is None:
            raise TypeError("signal handler must be signal.SIG_IGN, signal.SIG_DFL, or a callable object")
        calls.append((number, handler))
        return None  # what the previous handler looks like to Python

    monkeypatch.setattr(signal, "signal", fake_signal)
    export(tmp_path, {"a.png": b"A"})
    assert (signal.SIGINT, signal.SIG_DFL) in calls
    assert (signal.SIGTERM, signal.SIG_DFL) in calls
