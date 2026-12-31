"""Read-only EOD audit snapshot for the P1 consolidation candidate. Python 3.10+ and Git.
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
    "audit/parallel-2026-12-30": "461f592050804447f663355b6a37eaa788d889d8",
    "develop": "7156d5c8ac0216bc169156a94a5b321b247c61db",
    "docs/1b-gameplay-prompts": "1527d5742a5d2b94761619826c233612c98bac5c",
    "fix/1e2a-villager-explanations": "340fc72723a1998ed83f7101782ff086976d102b",
    "prototype/visual-upgrade": "90c515011fea1503a53c7693b05ef0111ef53eb1",
    "prototype/living-village-ai": "4c9de831d83469695514447629cf122ad11e29b5",
    "prototype/resources-construction": "1a0142e0b76cc1a98d83f210ba73bce51a2b350f",
    "design/divine-economy": "d42823504fb9f0737d4942b4e7d57dc3818b40cd",
    "prototype/divine-powers": "35e61a1020ec716546d989ac956531ed4ab04d9b",
    "main": "c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3",
    "integration/1b-parallel-consolidation-p1": "17cc7ebff3da7a36b0c3be278fc1bc1d2fb16060"
}
CANDIDATE = 'integration/1b-parallel-consolidation-p1'
REPOSITORY_TREE = '913bdb1f46094b12cb475998aa0dbe18a6d7aded'
GAME_TREE = 'ad707e8e5f97c2621aeb526efb5f31f46ff09e05'
ORIGINAL = {
    "prototype/visual-upgrade": "b1e9c5fb647ae9b36b3e533a51a72889b45c1a01",
    "prototype/living-village-ai": "6aac170f87b72d141ebd61ed99a39e4f45848502",
    "prototype/resources-construction": "adecbcff1a30cb2ae6173cb767bed275b6385053",
    "prototype/divine-powers": "e1e153f2490752aff02026a1befeeaa60ff80b59"
}
ORDER = [
    "fix/1e2a-villager-explanations",
    "prototype/visual-upgrade",
    "prototype/living-village-ai",
    "prototype/resources-construction",
    "design/divine-economy",
    "prototype/divine-powers"
]
DOCS = "notes/1b-gameplay-prompts/parallel/"
FIXTURE = "f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff"
LANES = {
    "fix/1e2a-villager-explanations": ("f7600d3dd3d25ce100b10fa9632949a0543f7e28", None),
    "prototype/visual-upgrade": ("d9e0ebe84339fb21f51d79ec25e14f1854536dfe", "eod_visual/construction"),
    "prototype/living-village-ai": ("89278aa549dfec27b8ba89a89d0ba88dd37f68a5", "eod_agents"),
    "prototype/resources-construction": ("bfc2e9d04decb4da3e66e51a9b603bfcedd473b8", "eod_build"),
    "design/divine-economy": ("a096ef1ab613e94ee4a60a845a3d7e40ac93c35c", None),
    "prototype/divine-powers": ("e7cf20db95c552d785e83121683d4843fcc7a989", "eod_miracles"),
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
        if name in ORIGINAL:
            require(git("rev-parse", source + "^").decode().strip() == ORIGINAL[name],
                    "incorrect P1 source parent: " + name)
            require(git("rev-parse", head + "^").decode().strip() == source,
                    "incorrect evidence parent: " + name)
    head = PINS[CANDIDATE]
    require(git("rev-parse", head + "^{tree}").decode().strip() == REPOSITORY_TREE,
            "candidate repository tree changed")
    require(git("rev-parse", head + ":game").decode().strip() == GAME_TREE,
            "candidate game tree changed")
    gate = ":notes/1d3-1/assertions.py"
    require(git("rev-parse", head + gate) == git("rev-parse", base + gate), "gate changed")
    for name, (_, directory) in LANES.items():
        if directory:
            check_fixture(head, "game/prototypes/" + directory + "/first-home.json")
    # Walk back over review-only commits without skipping any merges.
    cursor = head
    for name in reversed(ORDER):
        while True:
            require(cursor != base, "missing merge: " + name)
            parents = git("show", "-s", "--format=%P", cursor).decode().split()
            if len(parents) != 1:
                break
            require(git("rev-parse", cursor + ":game") == git("rev-parse", parents[0] + ":game"),
                    "unexpected integration code change at " + cursor)
            cursor = parents[0]
        require(len(parents) == 2 and parents[1] == PINS[name], "unexpected merge: " + name)
        flags = ("diff-tree", "-r", "--raw", "--no-abbrev", "--no-renames", "-z", "--no-commit-id")
        require(git(*flags, base, parents[1]) == git(*flags, parents[0], cursor),
                "merge changed the track delta: " + name)
        cursor = parents[0]
    require(cursor == base, "integration base changed")
    print("MATCH: six tracks in order, source trees, candidate trees, gate and all five fixture copies.")
    print("Review only. Matching pins grant no merge or release approval.")
    return 0

if __name__ == "__main__":
    try:
        sys.exit(main())
    except (ValueError, OSError, subprocess.SubprocessError) as error:
        print("STOP:", error, file=sys.stderr)
        sys.exit(1)
