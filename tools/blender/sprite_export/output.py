"""Safe writing of the output folder of a model (spec 006, RF-18, RF-29 to RF-31).

Everything is written first to a staging folder inside the output folder.
Only when the export has finished does ``commit`` move it into place:

1. a journal records the files that are going to be replaced and the new ones;
2. the files of the previous export (listed in its registry) go to a backup;
3. the new files are moved in, together with the new registry;
4. the journal is deleted (the commit point), then the backup and the staging
   folder.

The commit point is the deletion of the journal: a crash before it is undone
by ``recover`` at the next start, before anything else; a crash after it only
leaves a stale backup that the next start deletes. Data and folders are
synced to disk before the moves and before the journal is deleted, so a power
cut cannot leave moved files empty. Files that are not in the registry (the artist's own)
are never moved, replaced or deleted. A lock file keeps two exports from
writing to the same folder.
"""
from __future__ import annotations

import contextlib
import json
import os
import shutil
import signal
import socket
from pathlib import Path, PurePosixPath
from typing import Callable, Iterator

from .errors import ExitCode, ExportError

LOCK_NAME = ".querencia_export.lock"
REGISTRY_NAME = ".querencia_export"
COMMIT_JOURNAL = ".querencia_commit"
STAGING_NAME = ".querencia_tmp"
BACKUP_NAME = ".querencia_backup"
_RESERVED_PREFIX = ".querencia_"
_FORMAT = "1"

Mover = Callable[[Path, Path], None]


def read_registry(out_dir: Path | str) -> list[str]:
    """The files the previous export wrote (empty if there was none)."""
    path = Path(out_dir) / REGISTRY_NAME
    if not path.is_file():
        return []
    return _read_names(path, "files", "output.registry_invalid", "El registro de la exportación anterior")


def _read_names(path: Path, key: str, code: str, what: str) -> list[str]:
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
        names = data[key]
        if not isinstance(names, list):
            raise ValueError("no es una lista")
        for name in names:
            _check_relative(name)
    except (OSError, ValueError, KeyError, TypeError) as error:
        raise ExportError(
            code,
            f"{what} está dañado ({error}). Revisa o borra el archivo {path} a mano.",
            exit_code=ExitCode.RENDER,
            file=str(path),
        ) from error
    return list(names)


def _check_relative(name: object) -> None:
    """Raise ValueError unless ``name`` is a safe relative path with ``/``."""
    if not isinstance(name, str) or not name or "\\" in name:
        raise ValueError(f"nombre no válido {name!r}")
    path = PurePosixPath(name)
    if path.is_absolute() or any(part in ("", ".", "..") for part in name.split("/")):
        raise ValueError(f"nombre no válido {name!r}")


class OutputSession:
    """Context manager that owns an output folder while an export runs."""

    def __init__(self, out_dir: Path | str, mover: Mover = os.replace) -> None:
        self.out = Path(out_dir)
        self._move = mover
        self._locked = False
        self._committed = False
        self._old_files: list[str] = []
        self._created: list[Path] = []  # folders this session created, deepest first

    @property
    def staging(self) -> Path:
        return self.out / STAGING_NAME

    # ---- life cycle -----------------------------------------------------------

    def __enter__(self) -> "OutputSession":
        self._acquire_lock()
        try:
            self._recover()
            self._clean_leftovers()
            self._old_files = read_registry(self.out)
            self.staging.mkdir()
        except BaseException:
            self.close()
            raise
        return self

    def __exit__(self, *exc_info: object) -> None:
        self.close()

    def close(self) -> None:
        """Discard the staging folder (unless a commit is waiting for its
        recovery), release the lock and, if nothing was committed, remove the
        folders this session had to create."""
        pending = (self.out / COMMIT_JOURNAL).exists()
        try:
            if not pending:
                shutil.rmtree(self.staging, ignore_errors=True)
        finally:
            self._release_lock()
        if not pending and not self._committed:
            for folder in self._created:
                try:
                    folder.rmdir()
                except OSError:
                    break
            self._created = []

    def _acquire_lock(self) -> None:
        if self.out.exists() and not self.out.is_dir():
            raise ExportError(
                "output.not_a_folder",
                f"La salida {self.out} existe y no es una carpeta.",
                exit_code=ExitCode.RENDER,
            )
        missing: list[Path] = []
        folder = self.out
        while not folder.exists():
            missing.append(folder)
            folder = folder.parent
        self.out.mkdir(parents=True, exist_ok=True)
        self._created = missing
        lock = self.out / LOCK_NAME
        try:
            descriptor = os.open(lock, os.O_CREAT | os.O_EXCL | os.O_WRONLY)
        except FileExistsError:
            try:
                holder = lock.read_text(encoding="utf-8").strip() or "desconocido"
            except OSError:
                holder = "desconocido"
            raise ExportError(
                "output.locked",
                f"Hay otra exportación escribiendo en {self.out} ({holder}). "
                f"Espera a que termine; si no hay ninguna en marcha, borra el archivo {lock} a mano.",
                exit_code=ExitCode.LOCKED,
                lock=str(lock),
            ) from None
        with os.fdopen(descriptor, "w", encoding="utf-8") as handle:
            handle.write(f"pid={os.getpid()} host={socket.gethostname()}\n")
        self._locked = True

    def _release_lock(self) -> None:
        if self._locked:
            self._locked = False
            with contextlib.suppress(FileNotFoundError):
                (self.out / LOCK_NAME).unlink()

    # ---- writing ----------------------------------------------------------------

    def write_bytes(self, name: str, data: bytes) -> Path:
        """Write a file of the export to the staging folder."""
        try:
            _check_relative(name)
            if name.split("/")[0].startswith(_RESERVED_PREFIX):
                raise ValueError("nombre reservado")
        except ValueError as error:
            raise ExportError(
                "output.invalid_name",
                f"Nombre de archivo de salida no permitido: {name!r} ({error}).",
                exit_code=ExitCode.RENDER,
            ) from error
        target = self.staging / name
        target.parent.mkdir(parents=True, exist_ok=True)
        _write_synced(target, data)
        return target

    # ---- commit -------------------------------------------------------------------

    def commit(self) -> None:
        """Move the staged files into the output folder."""
        if self._committed:
            raise ExportError(
                "output.already_committed",
                "La exportación ya se había confirmado.",
                exit_code=ExitCode.RENDER,
            )
        new_files = self._staged_names()
        old_set = set(self._old_files)
        for name in new_files:
            if name not in old_set and (self.out / name).exists():
                raise ExportError(
                    "output.foreign_file",
                    f"Ya existe un archivo ajeno a la herramienta con el nombre {name}; "
                    "no se sobrescribe. Muévelo o renómbralo y vuelve a exportar.",
                    exit_code=ExitCode.RENDER,
                    file=name,
                )
        _write_synced(
            self.staging / REGISTRY_NAME,
            (json.dumps({"format": _FORMAT, "files": new_files}, indent=2) + "\n").encode("utf-8"),
        )
        new_names = new_files + [REGISTRY_NAME]
        old_names = [n for n in self._old_files + [REGISTRY_NAME] if (self.out / n).is_file()]
        with _signals_ignored():
            self._write_journal(old_names, new_names)
            try:
                for name in old_names:
                    self._relocate(self.out / name, self.out / BACKUP_NAME / name)
                for name in new_names:
                    self._relocate(self.staging / name, self.out / name)
                self._sync_folders(old_names + new_names)
            except Exception as error:
                self._recover()
                raise ExportError(
                    "output.commit_failed",
                    f"No se pudo confirmar la exportación ({error}). "
                    "La salida anterior se ha restaurado.",
                    exit_code=ExitCode.RENDER,
                ) from error
            self._finish(old_names)
        self._committed = True

    def _staged_names(self) -> list[str]:
        return sorted(
            path.relative_to(self.staging).as_posix()
            for path in self.staging.rglob("*")
            if path.is_file()
        )

    def _relocate(self, source: Path, target: Path) -> None:
        target.parent.mkdir(parents=True, exist_ok=True)
        self._move(source, target)

    def _write_journal(self, old: list[str], new: list[str]) -> None:
        temp = self.out / (COMMIT_JOURNAL + ".tmp")
        try:
            _write_synced(temp, json.dumps({"old": old, "new": new}).encode("utf-8"))
            os.replace(temp, self.out / COMMIT_JOURNAL)
            _sync_folder(self.out)
        except OSError as error:
            with contextlib.suppress(OSError):
                temp.unlink()
            raise ExportError(
                "output.commit_failed",
                f"No se pudo iniciar la confirmación de la exportación ({error}). "
                "La salida anterior no se ha tocado.",
                exit_code=ExitCode.RENDER,
            ) from error

    def _sync_folders(self, names: list[str]) -> None:
        folders = {self.out}
        for name in names:
            folders.update(p for p in (self.out / name).parents if self.out in p.parents)
        for folder in sorted(folders):
            _sync_folder(folder)

    def _finish(self, old_names: list[str]) -> None:
        # Deleting the journal is the commit point: from here the new export
        # is the valid one and only leftovers remain.
        (self.out / COMMIT_JOURNAL).unlink()
        _sync_folder(self.out)
        shutil.rmtree(self.out / BACKUP_NAME, ignore_errors=True)
        shutil.rmtree(self.staging, ignore_errors=True)
        self._prune_empty_parents(old_names)

    def _clean_leftovers(self) -> None:
        """Delete what a finished or abandoned export left in the folder."""
        shutil.rmtree(self.out / BACKUP_NAME, ignore_errors=True)
        shutil.rmtree(self.staging, ignore_errors=True)
        with contextlib.suppress(FileNotFoundError):
            (self.out / (COMMIT_JOURNAL + ".tmp")).unlink()

    # ---- recovery -------------------------------------------------------------------

    def _recover(self) -> None:
        """Undo a commit that was cut short: put the old files back and
        remove the new ones that were already moved in."""
        journal = self.out / COMMIT_JOURNAL
        if not journal.exists():
            return
        old = _read_names(journal, "old", "output.journal_invalid", "El diario de la confirmación")
        new = _read_names(journal, "new", "output.journal_invalid", "El diario de la confirmación")
        backup = self.out / BACKUP_NAME
        old_set = set(old)
        for name in new:
            # An old file that has not reached the backup yet is still in place.
            if name in old_set and not (backup / name).exists():
                continue
            with contextlib.suppress(FileNotFoundError):
                (self.out / name).unlink()
        for name in old:
            if (backup / name).exists():
                self._relocate(backup / name, self.out / name)
        shutil.rmtree(backup, ignore_errors=True)
        shutil.rmtree(self.staging, ignore_errors=True)
        self._prune_empty_parents(new)
        journal.unlink()

    def _prune_empty_parents(self, names: list[str]) -> None:
        """Remove the folders the given files left empty (never the output
        folder itself)."""
        for name in names:
            for parent in (self.out / name).parents:
                if parent == self.out or self.out not in parent.parents:
                    break
                try:
                    parent.rmdir()
                except OSError:
                    break


def _write_synced(path: Path, data: bytes) -> None:
    """Write a file and force its content to disk."""
    with open(path, "wb") as handle:
        handle.write(data)
        handle.flush()
        os.fsync(handle.fileno())


def _sync_folder(folder: Path) -> None:
    """Force the entries of a folder (renames, new files) to disk. Not every
    system lets a folder be opened; there it is skipped."""
    try:
        descriptor = os.open(folder, os.O_RDONLY)
    except OSError:
        return
    try:
        os.fsync(descriptor)
    except OSError:
        pass
    finally:
        os.close(descriptor)


@contextlib.contextmanager
def _signals_ignored() -> Iterator[None]:
    """Ignore Ctrl+C and termination while the commit moves files. Outside
    the main thread signals cannot be changed and nothing is done."""
    try:
        previous = {
            signal.SIGINT: signal.signal(signal.SIGINT, signal.SIG_IGN),
            signal.SIGTERM: signal.signal(signal.SIGTERM, signal.SIG_IGN),
        }
    except ValueError:
        yield
        return
    try:
        yield
    finally:
        for number, handler in previous.items():
            # A handler installed outside Python (as Blender does) shows up as
            # None and cannot be set back: use the default one.
            signal.signal(number, signal.SIG_DFL if handler is None else handler)
