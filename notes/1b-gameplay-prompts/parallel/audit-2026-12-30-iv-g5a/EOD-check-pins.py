"""Read-only EOD audit snapshot after IV-01–04 and G5a, December 30, 2026. Python 3.10+ and Git.
Run at the root of a full local EOD clone. No checkout, fetch, write or merge.
A matching snapshot does NOT authorize any edit or imply that the game passed.
"""
import argparse
import hashlib
import re
import subprocess
import sys
from pathlib import Path

PINS = {
    "main": "c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3",
    "develop": "7156d5c8ac0216bc169156a94a5b321b247c61db",
    "docs/1b-gameplay-prompts": "1527d5742a5d2b94761619826c233612c98bac5c",
    "fix/1e2a-villager-explanations": "340fc72723a1998ed83f7101782ff086976d102b",
    "prototype/visual-upgrade": "b1e9c5fb647ae9b36b3e533a51a72889b45c1a01",
    "prototype/living-village-ai": "6aac170f87b72d141ebd61ed99a39e4f45848502",
    "prototype/resources-construction": "adecbcff1a30cb2ae6173cb767bed275b6385053",
    "design/divine-economy": "d42823504fb9f0737d4942b4e7d57dc3818b40cd",
    "prototype/divine-powers": "e1e153f2490752aff02026a1befeeaa60ff80b59",
}
DOCS = "notes/1b-gameplay-prompts/parallel/"
FIXTURE = "f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff"
LANES = {
    "fix/1e2a-villager-explanations": ("f7600d3dd3d25ce100b10fa9632949a0543f7e28", None),
    "prototype/visual-upgrade": ("1d7590e78f6c741045ac554a90b42e0bb97c3a5c", "eod_visual/construction"),
    "prototype/living-village-ai": ("8b9e45a1afb458a4ffd258de5107d405a62a8873", "eod_agents"),
    "prototype/resources-construction": ("d052bbf554dd19ab0c156d2d9ced28a2f634bcc3", "eod_build"),
    "design/divine-economy": ("a096ef1ab613e94ee4a60a845a3d7e40ac93c35c", None),
    "prototype/divine-powers": ("bada627b9533d1f4f20b3b61cf4ee6c88fbffaa8", "eod_miracles"),
}

def git(*args):
    p = subprocess.run(["git", "--no-pager", "--no-optional-locks", *args],
                       stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=60)
    if p.returncode:
        raise ValueError("Git could not complete " + args[0] + ". Check the full clone, remote and object availability.")
    return p.stdout

def require(condition, reason):
    if not condition:
        raise ValueError(reason)

def check_fixture(commit, path):
    raw = git("cat-file", "blob", commit + ":" + path)
    require(hashlib.sha256(raw).hexdigest() == FIXTURE, "fixture mismatch: " + path)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--offline", action="store_true", help="Check origin tracking refs, not the live server.")
    args = parser.parse_args()
    origin = git("remote", "get-url", "origin").decode().strip()
    require(re.fullmatch(r"(?:https://github\.com/|git@github\.com:|ssh://git@github\.com/)mplepera-ai/EOD(?:\.git)?/?",
                         origin, re.I), "origin must be mplepera-ai/EOD")
    if args.offline:
        print("OFFLINE: local tracking refs only, not proof of remote status.")
        raw = git("for-each-ref", "--format=%(objectname) %(refname)", "refs/remotes/origin/")
        prefix = "refs/remotes/origin/"
    else:
        raw = git("ls-remote", "--heads", "origin")
        prefix = "refs/heads/"
    heads = {ref[len(prefix):]: digest for digest, ref in
             (r.split() for r in raw.decode().splitlines()) if ref.startswith(prefix)}
    errors = []
    for name, sha in PINS.items():
        got = heads.get(name)
        if got != sha:
            errors.append(name)
            print("DRIFT:", name, "expected", sha, "found", got or "missing")
        else:
            print("MATCH:", name, sha)
    require(not errors, "Reconcile the changed refs before continuing; do not reset a worktree.")
    require(git("rev-parse", "--is-shallow-repository").strip() == b"false", "Full clone required.")
    base = PINS["develop"]
    require(git("rev-parse", base + ":game").strip() == b"ece162075f7c2b0af82dd29674770b2ef3a06f54", "base tree mismatch")
    check_fixture(PINS["docs/1b-gameplay-prompts"], DOCS + "first-home.json")
    for name, (source, fixture_path) in LANES.items():
        head = PINS[name]
        require(git("merge-base", base, head).decode().strip() == base, "wrong parent: " + name)
        require(git("merge-base", source, head).decode().strip() == source, "missing source: " + name)
        require(git("rev-parse", source + ":game") == git("rev-parse", head + ":game"),
                "tested game tree changed: " + name)
        if fixture_path:
            check_fixture(head, "game/prototypes/" + fixture_path + "/first-home.json")
    print("MATCH: six game trees, six common ancestors and all five fixture copies.")
    print("HOLD: matching pins are not acceptance. No write, merge or release authorized.")
    return 0

if __name__ == "__main__":
    try:
        sys.exit(main())
    except (ValueError, OSError, subprocess.SubprocessError) as error:
        print("STOP:", error, file=sys.stderr)
        sys.exit(1)
