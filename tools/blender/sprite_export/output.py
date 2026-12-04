"""Safe writing of the output folder of a model (spec 006, RF-18, RF-29 to RF-31).

Everything is written first to a staging folder inside the output folder.
Only when the export has finished does ``commit`` move it into place:

1. a journal records the files that are going to be replaced and the new ones;
2. the files of the previous export (listed in its registry) go to a backup;
3. the new files are moved in, together with the new registry;
4. the journal, the backup and the staging folder are deleted.

A crash between the journal and its deletion (a power cut in the few
milliseconds the commit lasts) is repaired by ``recover`` at the next start,
before anything else. Files that are not in the registry (the artist's own)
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

    @property
    def staging(self) -> Path:
        return self.out / STAGING_NAME

    # ---- life cycle -----------------------------------------------------------

    def __enter__(self) -> "OutputSession":
        self._acquire_lock()
        try:
            self._recover()
            self._old_files = read_registry(self.out)
            shutil.rmtree(self.staging, ignore_errors=True)
            self.staging.mkdir()
        except BaseException:
            self._release_lock()
            raise
        return self

    def __exit__(self, *exc_info: object) -> None:
        self.close()

    def close(self) -> None:
        """Discard the staging folder (unless a commit is waiting for its
        recovery) and release the lock."""
        try:
            if not (self.out / COMMIT_JOURNAL).exists():
                shutil.rmtree(self.staging, ignore_errors=True)
        finally:
            self._release_lock()

    def _acquire_lock(self) -> None:
        if self.out.exists() and not self.out.is_dir():
            raise ExportError(
                "output.not_a_folder",
                f"La salida {self.out} existe y no es una carpeta.",
                exit_code=ExitCode.RENDER,
            )
        self.out.mkdir(parents=True, exist_ok=True)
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
        target.write_bytes(data)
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
        (self.staging / REGISTRY_NAME).write_text(
            json.dumps({"format": _FORMAT, "files": new_files}, indent=2) + "\n", encoding="utf-8"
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
        temp.write_text(json.dumps({"old": old, "new": new}), encoding="utf-8")
        os.replace(temp, self.out / COMMIT_JOURNAL)

    def _finish(self, old_names: list[str]) -> None:
        shutil.rmtree(self.out / BACKUP_NAME, ignore_errors=True)
        shutil.rmtree(self.staging, ignore_errors=True)
        (self.out / COMMIT_JOURNAL).unlink()
        self._prune_empty_parents(old_names)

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
            signal.signal(number, handler)
