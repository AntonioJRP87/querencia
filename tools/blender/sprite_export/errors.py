"""Errors and validation reports of the sprite export tool.

Messages are written for the artist, so they are in Spanish; code and
comments stay in English.
"""
from __future__ import annotations

from enum import IntEnum


class ExitCode(IntEnum):
    """Exit codes of the export command."""

    OK = 0
    VALIDATION = 1
    RENDER = 2
    LOCKED = 3
    USAGE = 4


class ExportError(Exception):
    """A failure the artist can act on.

    ``code`` is a stable dotted identifier (for tests and logs), ``message``
    says what failed and what to do, and ``context`` names the model,
    animation, frame or field involved.
    """

    def __init__(
        self,
        code: str,
        message: str,
        *,
        exit_code: ExitCode = ExitCode.VALIDATION,
        **context: object,
    ) -> None:
        super().__init__(code, message)
        self.code = code
        self.message = message
        self.exit_code = exit_code
        self.context = dict(context)

    def format(self) -> str:
        """The message followed by its context, in alphabetical order."""
        if not self.context:
            return self.message
        details = ", ".join(f"{key}={self.context[key]}" for key in sorted(self.context))
        return f"{self.message} [{details}]"

    def __str__(self) -> str:
        return self.format()


class ValidationReport:
    """Every error and warning found by a validation, in the order found."""

    def __init__(self) -> None:
        self.errors: list[ExportError] = []
        self.warnings: list[str] = []

    @property
    def ok(self) -> bool:
        """True when there are no errors (warnings do not count)."""
        return not self.errors

    def add_error(self, error: ExportError) -> None:
        self.errors.append(error)

    def add_warning(self, warning: str) -> None:
        self.warnings.append(warning)

    def merge(self, other: ValidationReport) -> None:
        """Append the errors and warnings of another report."""
        self.errors.extend(other.errors)
        self.warnings.extend(other.warnings)

    def raise_if_errors(self) -> None:
        """Raise the first error, if any."""
        if self.errors:
            raise self.errors[0]
