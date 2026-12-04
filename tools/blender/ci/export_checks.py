"""Export checks of the sprites-export CI job (spec 006, RF-13 to RF-17,
RF-31, RF-33, RNF-1).

    python ci/export_checks.py --blender <blender> --out <export of the test model> \
        --raw <its untrimmed renders>

It checks the export the job has already made and runs a few more, small
ones, through the entry point of the tool inside Blender. It prints one line
per check ("CHECK <name>: OK|FAIL ...") and exits with 1 if any failed.
"""
import argparse
import dataclasses
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time
import traceback
from pathlib import Path

TOOL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL))

from sprite_export import naming, timing  # noqa: E402
from sprite_export.config import load_config  # noqa: E402
from sprite_export.output import LOCK_NAME  # noqa: E402
from sprite_export.validation import load_and_validate  # noqa: E402
from sprite_export.verify import verify_export  # noqa: E402

BASE_MANIFEST = TOOL / "models" / "test-quadruped.json"
BASE_BLEND = TOOL / "test_assets" / "test-quadruped.blend"
SOURCE_FPS = 24.0
FOUR = ["sw", "nw", "ne", "se"]


@dataclasses.dataclass(frozen=True)
class Result:
    """What an export run said: exit code and everything it printed."""

    code: int
    text: str


# ---- pure helpers (tested with pytest) ---------------------------------------------------


def expect(result, code, *fragments):
    tail = "\n".join(result.text.splitlines()[-12:])
    assert result.code == code, f"código de salida {result.code}, esperado {code}\n{tail}"
    for fragment in fragments:
        assert fragment in result.text, f"falta «{fragment}» en la salida\n{tail}"


def frame_names_in(document):
    return {
        frame["name"]
        for animation in document["animations"]
        for frames in animation["directions"].values()
        for frame in frames
    }


def expected_frame_names(manifest, config, source_fps):
    directions = config.directions_for_type(manifest.model_type)
    names = set()
    for animation in manifest.animations:
        count = timing.frame_count(animation.start, animation.end, source_fps, config.fps)
        for direction in directions:
            for index in range(count):
                names.add(naming.frame_name(manifest.model, animation.name, direction, index))
    return names


def check_only_directions(document, directions):
    assert document["directions"] == list(directions), document["directions"]
    for animation in document["animations"]:
        assert sorted(animation["directions"]) == sorted(directions), sorted(animation["directions"])


def check_no_shadow(document):
    assert "shadow" not in document["passes"], "hay pasada de sombra"
    for animation in document["animations"]:
        for frames in animation["directions"].values():
            assert all("shadow" not in frame for frame in frames), "hay sombra en un fotograma"


def body_entries(document):
    return {
        frame["name"]: frame["body"]
        for animation in document["animations"]
        for frames in animation["directions"].values()
        for frame in frames
    }


def check_pivot_is_centre(document):
    centre = document["canvas"]["width"] / 2
    for name, entry in body_entries(document).items():
        pivot = entry["pivot_canvas"]
        assert abs(pivot["x"] - centre) < 0.01 and abs(pivot["y"] - centre) < 0.01, (name, pivot)


def check_same_pixels_per_tile(small, large):
    """The same frame rendered in a bigger canvas has the same size in pixels
    and its offset shifts by half the difference of the canvases."""
    shift = (large["canvas"]["width"] - small["canvas"]["width"]) / 2
    first, second = body_entries(small), body_entries(large)
    assert set(first) == set(second), "los fotogramas no coinciden"
    for name, entry in first.items():
        other = second[name]
        for axis in ("w", "h"):
            assert abs(entry["rect"][axis] - other["rect"][axis]) <= 1, (name, axis, entry["rect"], other["rect"])
        for axis in ("x", "y"):
            assert abs(other["offset"][axis] - entry["offset"][axis] - shift) <= 1, (
                name, axis, entry["offset"], other["offset"], shift)


def snapshot(folder):
    """Every file under ``folder`` (hidden ones too) with its content."""
    folder = Path(folder)
    if not folder.is_dir():
        return {}
    return {
        path.relative_to(folder).as_posix(): path.read_bytes()
        for path in sorted(folder.rglob("*"))
        if path.is_file()
    }


# ---- running the tool inside Blender --------------------------------------------------------


class Runner:
    def __init__(self, blender, workdir):
        self.blender = blender
        self.workdir = Path(workdir)

    def export(self, manifest, out, raw=None):
        command = [
            self.blender, "-b", "escena_plantilla.blend", "--python-exit-code", "1",
            "--python", "export_sprites.py", "--", "--manifest", str(manifest), "--out", str(out),
        ]
        if raw is not None:
            command += ["--keep-raw", str(raw)]
        done = subprocess.run(
            command, cwd=TOOL, capture_output=True, text=True,
            env={**os.environ, "PYTHONUNBUFFERED": "1"},
        )
        return Result(done.returncode, done.stdout + done.stderr)

    def make_variants(self):
        folder = self.workdir / "variants"
        done = subprocess.run(
            [self.blender, "-b", "--python-exit-code", "1", "--python",
             str(TOOL / "ci" / "make_export_variants.py"), "--", str(folder)],
            cwd=TOOL, capture_output=True, text=True,
        )
        assert done.returncode == 0, done.stdout[-1500:] + done.stderr[-1500:]
        return folder

    def manifest(self, name, blend=BASE_BLEND, **changes):
        """A small manifest of a 4-direction animal with one frame per
        direction (a frame costs seconds of render in the job)."""
        data = json.loads(BASE_MANIFEST.read_text(encoding="utf-8"))
        data.update(type="wildlife", directions=4, blend=str(blend))
        data["animations"] = [{"name": "idle", "action": "idle", "start": 1, "end": 2, "loop": True}]
        data.update(changes)
        path = self.workdir / f"{name}.json"
        path.write_text(json.dumps(data), encoding="utf-8")
        return path


failures = []


def run(name, function):
    started = time.monotonic()
    try:
        detail = function() or ""
        print(f"CHECK {name}: OK ({time.monotonic() - started:.0f} s) {detail}".rstrip(), flush=True)
    except Exception as error:  # noqa: BLE001 - any failure is a failed check
        failures.append(name)
        print(f"CHECK {name}: FAIL ({time.monotonic() - started:.0f} s) {error}", flush=True)
        traceback.print_exc()


def load_document(folder):
    return json.loads((Path(folder) / "test-quadruped.json").read_text(encoding="utf-8"))


def main(argv=None):
    parser = argparse.ArgumentParser()
    parser.add_argument("--blender", required=True)
    parser.add_argument("--out", required=True)
    parser.add_argument("--raw", required=True)
    args = parser.parse_args(argv)

    config = load_config()
    workdir = Path(tempfile.mkdtemp(prefix="querencia_export_checks_"))
    runner = Runner(args.blender, workdir)
    main_out, main_raw = Path(args.out), Path(args.raw)
    base, report = load_and_validate(BASE_MANIFEST, config)
    assert report.ok, [e.format() for e in report.errors]

    # -- the export the job already made ----------------------------------------------------
    def main_export_frames():
        document = load_document(main_out)
        expected = expected_frame_names(base, config, SOURCE_FPS)
        assert frame_names_in(document) == expected, sorted(expected ^ frame_names_in(document))[:6]
        for pass_name in ("body", "shadow"):
            for atlas in document["passes"][pass_name]["atlases"]:
                assert (main_out / atlas["file"]).is_file(), atlas["file"]
        check_pivot_is_centre(document)
        return f"{len(expected)} frames, body and shadow"

    def main_export_verify():
        problems = verify_export(main_out, main_raw, config)
        assert not problems, problems[:5]
        return "0 differences against the untrimmed renders"

    run("main-export-frames", main_export_frames)
    run("main-export-verify", main_export_verify)

    # -- small exports -------------------------------------------------------------------------
    state = {}
    state["variants"] = None

    def build_variants():
        state["variants"] = runner.make_variants()

    run("make-variants", build_variants)

    def four_directions():
        result = runner.export(runner.manifest("four"), workdir / "a", raw=workdir / "a_raw")
        expect(result, 0, "Direcciones: 4 (sw, nw, ne, se)")
        document = load_document(workdir / "a")
        check_only_directions(document, FOUR)
        assert not [n for n in snapshot(workdir / "a") if any(f"_{d}_" in n for d in ("s", "w", "n", "e"))]
        return "only sw, nw, ne, se"

    def verify_four():
        problems = verify_export(workdir / "a", workdir / "a_raw", config)
        assert not problems, problems[:5]

    def deterministic_json():
        result = runner.export(runner.manifest("four"), workdir / "b")
        expect(result, 0)
        first = (workdir / "a" / "test-quadruped.json").read_bytes()
        second = (workdir / "b" / "test-quadruped.json").read_bytes()
        assert first == second, "los JSON de dos ejecuciones difieren"
        same_pixels = all(
            (workdir / "a" / name).read_bytes() == (workdir / "b" / name).read_bytes()
            for name in snapshot(workdir / "a")
            if name.endswith(".png")
        )
        return f"identical JSON; atlas pixels {'identical' if same_pixels else 'differ'}"

    def canvas_1024():
        result = runner.export(runner.manifest("big", canvas=1024, shadow=False), workdir / "big")
        expect(result, 0)
        large = load_document(workdir / "big")
        assert large["canvas"] == {"width": 1024, "height": 1024}, large["canvas"]
        check_pivot_is_centre(large)
        check_same_pixels_per_tile(load_document(workdir / "a"), large)
        return "pivot at 512, same pixels per tile as 512"

    def shadow_false():
        result = runner.export(runner.manifest("noshadow", shadow=False), workdir / "noshadow")
        expect(result, 0)
        check_no_shadow(load_document(workdir / "noshadow"))
        assert not [n for n in snapshot(workdir / "noshadow") if "shadow" in n], "hay archivos de sombra"

    run("four-directions", four_directions)
    run("verify-four-directions", verify_four)
    run("deterministic-json", deterministic_json)
    run("canvas-1024", canvas_1024)
    run("shadow-false", shadow_false)

    # -- failures leave the previous output untouched --------------------------------------------
    def copy_of_a(name):
        target = workdir / name
        shutil.copytree(workdir / "a", target)
        return target

    def validation_fails():
        out = copy_of_a("keep_validation")
        before = snapshot(out)
        result = runner.export(runner.manifest("invalid", type="dragon"), out)
        expect(result, 1, "type", "no se ha escrito nada")
        assert snapshot(out) == before, "la salida cambió"

    def stale_lock():
        out = workdir / "locked"
        out.mkdir()
        (out / LOCK_NAME).write_text("pid=1 host=obsoleto\n")
        before = snapshot(out)
        result = runner.export(runner.manifest("four"), out)
        expect(result, 3, LOCK_NAME, "pid=1 host=obsoleto", "borra")
        assert snapshot(out) == before, "la salida cambió"

    def bad_body(label, blend_name, fragment):
        out = copy_of_a(f"keep_{label}")
        before = snapshot(out)
        blend = state["variants"] / blend_name
        result = runner.export(runner.manifest(label, blend=blend, shadow=False), out)
        expect(result, 2, "test-quadruped_idle_sw_000", fragment, "La salida anterior no se ha tocado")
        assert snapshot(out) == before, "la salida cambió"

    run("validation-fails-untouched", validation_fails)
    run("stale-lock", stale_lock)
    run("empty-body", lambda: bad_body("empty", "hidden.blend", "vacío"))
    run("body-cut-by-canvas", lambda: bad_body("cut", "huge.blend", "borde"))

    if failures:
        print(f"{len(failures)} comprobaciones fallidas: {', '.join(failures)}", flush=True)
        return 1
    print("CHECK all: OK", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
