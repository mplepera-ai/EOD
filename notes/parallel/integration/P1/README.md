# P1 · Before publishing a track handoff

Run from the root of the full checkout for the **commit you plan to publish**. Commit game changes first. Use the same process for prototype, design and production tracks. Keep the transcript with that track’s handoff and repeat after any change to the game or gate.

```bash
set -euo pipefail
transcript=$(mktemp)
echo "Saving output in $transcript"
python3 notes/parallel/integration/P1/preflight.py |& tee "$transcript"
```

If this directory has not reached the track yet, use the script from the reviewed integration ref. Run it against the current track in place. There is no need to import another track or merge a review branch.

```bash
set -euo pipefail
transcript=$(mktemp)
echo "Saving output in $transcript"
tool=$(mktemp)
trap 'rm -f "$tool"' EXIT
git show origin/integration/1b-parallel-consolidation-p1:notes/parallel/integration/P1/preflight.py > "$tool"
python3 "$tool" |& tee "$transcript"
```

Require exit 0, the proposed commit and game tree, `ASSERTIONS_OK` with the current script count and `PREFLIGHT_OK`. This wrapper runs the repository’s unchanged `notes/1d3-1/assertions.py` with isolated Python even if its own interpreter is optimized. It relays both output streams. A failure prints the gate’s rejected script paths or the checkout error and exits nonzero. A dirty game or gate invalidates the pin. A notes-only follow-up may cite the tested source if its game tree and gate are identical.

For each rejected expression, determine whether the call commits work or only observes it. Run required work once at the original branch and time. Keep short circuits intact and check the result with the existing assertion and message. Keep expensive diagnostics debug-only. Rerun this check and the track’s actual debug, restart and deterministic comparisons. Inspect all logs, including successful processes. The scanner alone cannot establish release equivalence, gameplay acceptance or merge approval.
