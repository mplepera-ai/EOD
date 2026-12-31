"""Prove the aggregate rejects damaged proof without touching retained evidence."""
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
SOURCE = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else HERE.parent / "1e-2a/evidence"
if not __debug__:
    raise SystemExit("Assertions must be enabled")


def run(path):
    return subprocess.run([sys.executable, HERE / "verify.py", path], capture_output=True,
                          text=True, timeout=300)


def accepted(path):
    result = run(path)
    assert result.returncode == 0 and result.stdout.splitlines()[-1] == "WHY_VERIFIED", result.stderr


def reject(path, reason, diagnostic):
    result = run(path)
    assert result.returncode != 0 and "WHY_VERIFIED" not in result.stdout, reason
    assert "AssertionError" in result.stderr and diagnostic in result.stderr, result.stderr
    print("REJECT", reason, "exit", result.returncode, diagnostic)


def mutate(root, name, reason, prefix, change, diagnostic):
    target = root / "logs" / (name + ".log")
    lines = target.read_text().splitlines(keepends=True)
    index, = [i for i, row in enumerate(lines) if row.startswith(prefix)]
    original = lines[index]
    lines[index] = change(original)
    assert lines[index] != original
    target.write_text("".join(lines))
    try:
        reject(root, reason, diagnostic)
    finally:
        shutil.copyfile(SOURCE / "logs" / target.name, target)


def corrupt(row):
    # Preserve valid syntax so only the comparison can detect this change.
    return row[:-2] + ("1" if row[-2] == "0" else "0") + "\n"


with tempfile.TemporaryDirectory() as scratch:
    root = Path(scratch)
    shutil.copytree(SOURCE / "logs", root / "logs")
    for name in ("candidate", "inherited", "village", "pics", "walkthrough.mp4"):
        (root / name).symlink_to(SOURCE / name)
    accepted(root)
    print("ACCEPT intact copies")
    mutate(root, "revised-silence-write", "missing refused write", "STATE 2124 ", lambda _: "", "boundary")
    mutate(root, "revised-rain-read", "different restored state", "END 2076 ", corrupt, "continuation")
    mutate(root, "revised-focus-write", "missing terminal", "ADJACENT_OK ", lambda _: "", "revised-focus-write")
    mutate(root, "offer-24-read", "historical denial", 'PAGE 24 ["why", 23, 124]',
           lambda row: row.replace("No recorded cause.", "Missed a table place."), "(24, 'PAGE')")
    mutate(root, "fit", "wrong fit count", "FIT_OK ", lambda row: row.replace("439531", "439532"), "fit")
    mutate(root, "proof", "duplicate exit", "EXIT ", lambda row: row + row, "proof")
    mutate(root, "navigation", "engine warning", "NAV_OK ", lambda row: "WARNING: control\n" + row, "navigation")
    accepted(root)
    print("ACCEPT restored copies")
    print("CONTROLS_OK accepted=2 refused=7")
