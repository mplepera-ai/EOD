# Reproduction and gate record

## Setup

Run in a Git checkout with Python 3, GNU tar and the pinned Godot **editor** on PATH. The packet is pinned to the read-only audit revision. Inspect its scripts before use. The review archive includes the original source files and transcripts. Keep temporary projects and probes outside the repository and outside the two boundary scans. No file under game is rewritten in place.

```sh
set -eu
godot --version
out=$(mktemp -d)
p=71b7832bd48e8c072a1bbeeb8b7012a705fe6078
packet=9aa763ee5c68b4bf20ad5b4518a08ebff08e8e33
n=$PWD/notes/1d3-1
mkdir "$out/parent" "$out/current" "$out/packet"
git archive "$p" game notes | tar -xC "$out/parent"
git archive HEAD game notes | tar -xC "$out/current"
git archive "$packet:notes/1b-gameplay-prompts/post-audit" | tar -xC "$out/packet"
audit=$out/packet/evidence
python3 "$n/review.py"
python3 -u "$n/verify.py" "$out/regression" "$audit"
```

The focused runner compares initial state, identities and one tick for all eight profiles across the normal checkout, git archive and assertion-suppressed archive with the untouched debug parent. It also executes the archived H1 and H3 probes, the injected startup refusal, allocator regression, belief tests and placement matrix. See [the terminal counts](evidence/after/correction.log). The assertion lint rejects unreviewed calls within balanced expressions, with inline and multiline negative controls. Capture and test scripts are excluded. [The original scan](evidence/before/lint.log) failed on the two affected production files.

## Baseline and persistence

```sh
for revision in parent current; do
  (
    cd "$out/$revision"
    python3 -u notes/1d3/verify.py "$out/$revision-suites"
    for v in 1d3 1d2 1d1 1c1 1c2; do
      python3 -u "notes/$v/restart.py" "$out/$revision-$v"
    done
    XDG_DATA_HOME="$out/$revision-long" timeout 900 godot --headless --path game \
      --script "$PWD/notes/1d2/aftermath.gd" --quit-after 600
  )
done
for v in 1d3 1d2 1d1 1c1 1c2; do
  for log in "$out/parent-$v/"*.txt; do
    cmp "$log" "$out/current-$v/$(basename "$log")"
  done
done
```

[Parent](evidence/before/suites.log) and [candidate](evidence/after/suites.log) use the unmodified inherited runner. It isolates data, config and caches, sets a 900-second limit per process and runs `godot --headless --path game --script res://…gd --quit-after 600`. Its disposable gameplay copy changes just the launcher and project name specified in game/preview/README.md. It requires the exact unique terminal summary and status, rejects script and engine errors, warnings, assertions and unexpected failures.

| Suites | #9 and correction | Result |
|---|---:|---|
| Preview, dry spell, decision, powers, input | 26 / 115 / 32 / 372 / 9 | Zero failures |
| Witnesses, stories, settlement | 149 / 91 / 157 | Zero failures |
| Drought, boundaries, sacred focus | 160 / 134 / 122 | Zero failures |
| Disposable gameplay history | 5,177 in 56 groups | Exit 0 |
| Committed benchmark | 5,177 in 56 groups | Exit 1, the same one failure |

The [benchmark log](evidence/after/benchmark.txt) is from the unchanged Android launcher configuration. The [disposable gameplay log](evidence/after/gameplay.txt) covers the same 56 groups. Only `production gameplay shell runnable from project` fails, in the 60-check P1A3 group. No test count drift. The historical schema, migration, integrity, ownership, fork and golden checks remain enabled.

[All five restart sets](evidence/after/restarts.log) match their parent text files and each uninterrupted suffix. [Focus](evidence/after/focus-restart.txt) includes West Ridge rain at 20, origin 176 and claim 241. Builders 6, 12 and 13 create object 105 at tick 56 via event 486. Tick 108 retains 765 events, authority `cf8db8eb6605f6fb3e3668b49d029be44a80b69250c2c16379f9a2cce96cb3b7` and next draw 2439769024. [Aftermath](evidence/after/aftermath.log) reaches tick 180 twice. [Drought matrix](evidence/after/drought.log) covers the five powers. Silence, rain at 20 and rain at 42 preserve 6, 12 and 8 beds respectively.

## Archived probes

Run the external scripts with fresh homes per experiment. Keep just the intended writer and reader together. The H1 failure is expected exclusively on the parent proxy and must include the missing spell diagnostic. All candidate logs must be clean, even after a zero status. Use the debug editor executable for every probe.

```sh
probe() {
  home=$1
  project=$2
  script=$3
  shift 3
  mkdir -p "$home"
  HOME="$home" XDG_DATA_HOME="$home/data" XDG_CONFIG_HOME="$home/config" XDG_CACHE_HOME="$home/cache" \
    timeout 900 godot --headless --path "$project" --script "$script" --quit-after 600 -- "$@"
}
cp -r "$out/parent/game" "$out/parent-proxy"
python3 "$audit/tools/strip_asserts.py" "$out/parent-proxy"
probe "$out/old-proxy" "$out/parent-proxy" "$audit/probes/h1_release_init.gd"
for rev in parent current; do
  for script in h1_release_init card_reload stone_table; do
    probe "$out/$rev-$script" "$out/$rev/game" "$audit/probes/$script.gd"
  done
  probe "$out/$rev-h3" "$out/$rev/game" "$audit/probes/h3_allocator.gd" \
    plain rain powers witnesses stories settlement drought focus
done
probe "$out/legal" "$out/parent/game" "$n/legal_move.gd" write
probe "$out/legal" "$out/current/game" "$n/legal_move.gd" read
```

The actual H1 and H3, table and card probes used scratch game copies with the archived code in res://audit. Absolute script paths also let the focused runner leave game pristine. The two new test fixtures are gzip copies of SaveService files from the parent, compressed only for source control. To recreate the stories, use fresh focus worlds and save immediately after the last command. Timestamps vary. The table route moves 68 at tick 0 to (1100,1300) and at 2 to (820,2250). The clearing route rains on plot 0 at 20, moves 66 at 48 to (−2150,0) and at 50 to (−3400,−600). See [table writer](evidence/before/oldsave.log), [clearing continuation](evidence/before/clearing.log) and [boundary checks](evidence/after/placement.log).

[Cross-build writers and reads](evidence/after/old-writers.log) use the same probe helper with the following revisions. Each row uses a fresh process for the reader and compares continuation after 12 ticks.

```sh
for row in "d44d862 powers 20 10" "4123de1 settlement 24 20" "52c4d6c drought 30 20" "52c4d6c drought 42 20"; do
  set -- $row
  dest="$out/$2$3"
  mkdir -p "$dest"
  git archive "$1" game | tar -xC "$dest"
  probe "$dest/user" "$dest/game" "$audit/probes/xsave_write.gd" "$2" "$3" old "$4"
  probe "$dest/user" "$out/current/game" "$audit/probes/xsave_load.gd" old
  if [ "$3" = 30 ]; then
    probe "$dest/user" "$out/current/game" "$audit/probes/forged_save.gd" old
  fi
done
```

[Eight forged saves](evidence/after/forged_save.log) were refused and the unchanged control loaded. The archived float-tick case fails at the envelope boundary. The other seven fail semantic validation. Four additional re-signed Move policy defects fail validation, including a version downgrade.

## Rendered review

The desktop used Xvfb, Mesa llvmpipe LLVM 19.1.7 and Vulkan Forward Mobile. Game Render Studio target verification used real Godot frames. The scripts inject screen touches into the scene handlers and activate controls programmatically. No physical-device, human-play or exported-release result is implied.

```sh
render() {
  dest=$1
  project=$2
  script=$3
  mkdir -p "$dest"
  XDG_DATA_HOME="$dest/data" XDG_CACHE_HOME="$dest/cache" XDG_CONFIG_HOME="$dest/config" \
    timeout 1200 xvfb-run -a godot --path "$project" --audio-driver Dummy --rendering-method mobile \
      --resolution 1280x720 --script "$script" --quit-after 900 -- "$dest"
}
render "$out/before" "$out/parent/game" "$n/paired.gd"
render "$out/after" "$out/current/game" "$n/paired.gd"
render "$out/table" "$out/current/game" "$n/table_capture.gd"
render "$out/focus" "$out/current/game" res://preview/focus_capture.gd
render "$out/drought" "$out/current/game" res://preview/drought_capture.gd
```

The paired routes produce five cards each and `PAIRED_OK`. [Table feedback](evidence/after/table.png) shows disabled confirmation and the reason. [The neighbor](evidence/after/table-frame.log) commits at (820,2019). Require `FOCUS_CAPTURE_OK`, `DROUGHT_CAPTURE_OK`, exit 0 and no assertion or engine diagnostics. For a direct launch use the play command in the [handoff](README.md) with `--quit-after 6`.

The [focus walkthrough](evidence/after/focus-scene.log) reached assembly, construction, visit, prayer and silence. The [drought walkthrough](evidence/after/drought-scene.log) exercised all five powers and showed the expected outcomes for [silence](evidence/after/harvest-silence.png), [early](evidence/after/harvest-early.png) and [late rain](evidence/after/harvest-late.png). Both ended with the required markers.

## Test development notes

An early startup harness instantiated scene resources without entering the tree and logged leaked controls at exit. The final test adds each host to the actual scene tree and frees it. The first field-center attempt started beyond the Move range. The corrected test stages an ordinary approach at (−2250,90) so it exercises the service rule. Failed development runs were excluded from passing results. The assertion-suppressed parent failure and known launcher assertion remain in the evidence. No release export was attempted.

## Seven gates

| Gate | Review status |
|---|---|
| Logic | Corrected cases pass, including refusal, unchanged failure state, retry and continuation. |
| Compatibility | Parent controls, historical save reads, forged rejections and legacy replay pass. New tagged Move histories require this reader. |
| Endurance | Open. The audited stall and oversized saves remain. No changes to replay cost, retention or storage. |
| Meaning | Existing belief outcomes, observations and decisions preserved. The proposal to protect services still needs owner play. |
| Experience | Desktop scripted checks only. Owner play, blind review and device gates pending. |
| Scope | Four scoped commits, evidence and no changes to the benchmark, PRs 1–9, prototype or main. |
| Explainability | Direct and heard sources separated. Broken links give incomplete evidence. The cairn retains the original chain. |

No formal gate closure. Review this correction before any further assignment.
