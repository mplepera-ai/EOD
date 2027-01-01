"""Run the repository's assertion gate before a track handoff (Python 3.10+)."""
from pathlib import Path
import subprocess
import sys

GATE = "notes/1d3-1/assertions.py"


def git(*args):
    return subprocess.check_output(
        ["git", "--no-optional-locks", *args], text=True
    ).strip()


def main():
    root = Path(git("rev-parse", "--show-toplevel"))
    if Path.cwd().resolve() != root.resolve():
        raise ValueError("Run from the root of the track checkout.")
    commit = git("rev-parse", "HEAD")
    tree = git("rev-parse", commit + ":game")
    print(f"COMMIT {commit}\nGAME_TREE {tree}", flush=True)

    # Even a parent launched with -O or PYTHONOPTIMIZE must run the real gate.
    # Inherit both streams so its original list of rejected paths is visible.
    result = subprocess.run([sys.executable, "-I", GATE])
    if result.returncode:
        return result.returncode if result.returncode > 0 else 1

    dirty = git("status", "--porcelain", "--untracked-files=all", "--", "game", GATE)
    if dirty or git("rev-parse", "HEAD") != commit:
        raise ValueError("Game, gate or checkout changed. Commit and rerun.\n" + dirty)
    print("PREFLIGHT_OK")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, subprocess.CalledProcessError) as exc:
        sys.exit(f"PREFLIGHT_FAILED {exc}")
