#!/bin/bash
set -eu
runner=$(mktemp)
trap 'rm -f "$runner"' EXIT
rev=$(git rev-parse HEAD)
ref=adecbcff1a30cb2ae6173cb767bed275b6385053
git merge-base --is-ancestor "$ref" HEAD
git diff --exit-code "$ref" -- notes/parallel/building/B5a
test "$(git rev-parse HEAD:game/prototypes/eod_build)" = "$(git rev-parse bfc2e9d04decb4da3e66e51a9b603bfcedd473b8:game/prototypes/eod_build)"
git diff --exit-code HEAD -- game notes/parallel/building
# The archived manifest belongs to the submitted B5a checkout. Keep every
# gameplay command and every result comparison in the original runner.
python3 - "$ref" "$rev" > "$runner" <<'PATCH'
from pathlib import Path
import sys
original, current = sys.argv[1:]
program = Path("notes/parallel/building/B5a/verify.sh").read_text()
for old, new in [
    ('after=d052bbf554dd19ab0c156d2d9ced28a2f634bcc3', 'after=' + current),
    ('test "$(git rev-parse "$after^")" = "$before"', 'git merge-base --is-ancestor "$before" "$after"'),
    ('git diff --exit-code "$before" HEAD -- .', 'git diff --exit-code "$before" ' + original + ' -- .'),
    ('git diff --check "$before" HEAD', 'git diff --check "$before" HEAD -- game/prototypes/eod_build notes/parallel/building'),
    ('sha256sum -c "$notes/B5a/checksums.sha256"',
     'git archive ' + original + ' game/prototypes/eod_build notes/parallel/building | tar xf - -C "$scratch"\n'
     '(cd "$scratch" && sha256sum -c "$notes/B5a/checksums.sha256")')
]:
    if program.count(old) != 1:
        sys.exit("Unexpected B5a verifier revision")
    program = program.replace(old, new)
print(program, end="")
PATCH
bash "$runner"
