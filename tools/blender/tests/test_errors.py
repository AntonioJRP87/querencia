from sprite_export.errors import ExitCode, ExportError, ValidationReport


def test_exit_codes_match_the_plan():
    assert ExitCode.OK == 0
    assert ExitCode.VALIDATION == 1
    assert ExitCode.RENDER == 2
    assert ExitCode.LOCKED == 3
    assert ExitCode.USAGE == 4


def test_export_error_carries_code_message_and_context():
    error = ExportError(
        "manifest.unknown_animation",
        "La animación no existe en el modelo.",
        model="cow",
        animation="walk",
    )
    assert error.code == "manifest.unknown_animation"
    assert error.message == "La animación no existe en el modelo."
    assert error.context == {"model": "cow", "animation": "walk"}
    assert error.exit_code == ExitCode.VALIDATION


def test_export_error_format_names_the_context_in_a_stable_order():
    error = ExportError("x.y", "Falla.", model="cow", animation="walk")
    assert error.format() == "Falla. [animation=walk, model=cow]"


def test_export_error_format_without_context_is_just_the_message():
    assert ExportError("x.y", "Falla.").format() == "Falla."


def test_export_error_str_is_the_formatted_message():
    assert str(ExportError("x.y", "Falla.", frame="cow_walk_s_000")) == (
        "Falla. [frame=cow_walk_s_000]"
    )


def test_export_error_accepts_another_exit_code():
    error = ExportError("lock.held", "Bloqueada.", exit_code=ExitCode.LOCKED)
    assert error.exit_code == ExitCode.LOCKED
    assert "exit_code" not in error.context


def test_export_error_is_an_exception():
    try:
        raise ExportError("x.y", "Falla.")
    except ExportError as caught:
        assert caught.code == "x.y"


def test_an_empty_report_is_ok():
    report = ValidationReport()
    assert report.ok
    assert report.errors == []
    assert report.warnings == []


def test_an_error_makes_the_report_not_ok_and_keeps_the_order():
    report = ValidationReport()
    first = ExportError("a", "Primero.")
    second = ExportError("b", "Segundo.")
    report.add_error(first)
    report.add_error(second)
    assert not report.ok
    assert report.errors == [first, second]


def test_warnings_do_not_make_the_report_fail():
    report = ValidationReport()
    report.add_warning("La sombra toca el borde.")
    assert report.ok
    assert report.warnings == ["La sombra toca el borde."]


def test_merge_appends_errors_and_warnings_of_another_report():
    one = ValidationReport()
    one.add_error(ExportError("a", "Uno."))
    other = ValidationReport()
    other.add_error(ExportError("b", "Dos."))
    other.add_warning("Aviso.")
    one.merge(other)
    assert [e.code for e in one.errors] == ["a", "b"]
    assert one.warnings == ["Aviso."]


def test_raise_if_errors_does_nothing_when_ok():
    ValidationReport().raise_if_errors()


def test_raise_if_errors_raises_the_first_error():
    report = ValidationReport()
    first = ExportError("a", "Uno.")
    report.add_error(first)
    report.add_error(ExportError("b", "Dos."))
    try:
        report.raise_if_errors()
    except ExportError as raised:
        assert raised is first
    else:  # pragma: no cover - the test fails if nothing was raised
        raise AssertionError("raise_if_errors did not raise")
