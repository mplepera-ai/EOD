# Independent review · 1D.3

Parent [PR #8](https://github.com/mplepera-ai/EOD/pull/8) on `gameplay/1d2-drought-silence` matched its recorded handoff **52c4d6c293b245b042431f1f51802f232ed473c6** after fetch. PR #7 at `4123de1aaafd260b320aa798cf31a6a4a50eb83c` is an ancestor. The 1D.3 prompt came from `docs/1b-gameplay-prompts` at `8a2a80968e7ab41c20e4f528de3791e9d663595c`. No applicable AGENTS file was found. Development used an isolated worktree and then the GitHub connector on `gameplay/1d3-sacred-focus` when the cloud shell disconnected. Main was `c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3`. No merge or change to that branch.

Tested game and test scripts at **f3441fbe2e6dc9a34e21ce31126c6de0ad17238d** in [the verification run](https://github.com/mplepera-ai/EOD/actions/runs/52160439269). The draft PR records the delivery head. The evidence commit adds documentation and screen captures and retires the temporary branch-only runner. Compare the final game tree against the tested SHA. Review the cumulative diff against #8. An intermediate connector commit used the game subtree at the root, which made inherited files unavailable. A forward correction restored the full root tree from #8. The corrected tree was compared path by path with #8. No force push or change to the parent was needed. A subsequent fixture parse error was fixed by explicitly typing the detached card. No historical expected data was changed.

## What changed

* `game/app/{bootstrap,gameplay}` and `game/simulation/environment/dry_spell.gd` add an opt-in continuous profile, one new clearing, the public subject binding and bounded reserve fields. The world session still stages and validates the entire transaction.
* `game/simulation/humans` connects the individual reading table, scheduled conversations and routine executor to `sacred_focus.gd`. `game/ai/humans` and `game/domain/humans/human_schema.gd` admit the three actions and their evidence-bearing utility traces. The same score chain and named streams remain in use.
* `game/persistence/snapshots` gates the optional work context, reconstructs the registered island without the later object and replays commands and decisions in order. The allocator may interleave exactly one new object with memory IDs. Validity requires the complete typed state and ordered event graph to agree with replay. The existing spatial object schema stays intact. The saved object ID and cause join it to the construction event.
* `game/presentation` builds detached cards. `game/preview` retains the island, drought, crop and time behavior, uses a pooled object and animated villagers, and adds a target-scene capture script. `game/tests` and `notes/1d3` provide the [worked fixture](fixture.md), fault tests, disk comparisons and [owner walkthrough](README.md).

Rev A 61 and 73–75 frame this as one delivery step. 66–70 and 72 govern witnesses, reports, belief, presence, storage and inspection. The pre-existing public folk subject and the reserved subject differ in older checkpoints. Only the new world binds the hypothesis to the reserved identity. Old worlds keep their meanings. The existing Phase 0 and 0B contracts for fixed ticks, identity, events, observation, belief, signed storage and ADR-033 scoring remain intact. This implements the limited response proposed by ADR-043. It adds no superseding arithmetic, inventory system or general construction authority. Tuning remains provisional.

## Reproduce from the root

Use `4.7.2.stable.official.ed1daf0bf`. Run the parent verifier on an isolated archive of #8 and the following on the candidate. Use a fresh output directory per run.

```sh
godot --version
out=$(mktemp -d)
python3 -u notes/1d3/verify.py "$out/checks"
python3 -u notes/1d3/restart.py "$out/restart"
for v in 1d2 1d1 1c1 1c2; do
  python3 -u "notes/$v/restart.py" "$out/$v"
done
export XDG_DATA_HOME="$out/data"
timeout 450 godot --headless --path game --script "$PWD/notes/1d2/aftermath.gd" --quit-after 600
mkdir "$out/shots"
timeout 950 xvfb-run -a godot --path game --audio-driver Dummy --rendering-method mobile --resolution 1280x720 --script res://preview/focus_capture.gd --quit-after 900 -- "$out/shots"
```

The Python verifier runs each requested `godot --headless --path game --script res://…gd --quit-after 600` entry with independent data/config/cache directories, stdout and stderr logs, a 900-second timeout and required terminal summary, count and status. It rejects engine errors, warnings, extra failures and assertions. History also runs in the disposable gameplay copy from the preview README. The committed launcher is unchanged. For the inherited render use `drought_capture.gd` with its own output and data directories. Expect `DROUGHT_CAPTURE_OK`, `AFTERMATH_OK`, `FOCUS_RESTART_OK` and `FOCUS_CAPTURE_OK` on their respective routes. Full logs and original captures are attached to the linked run for 14 days.

| Check | Parent | Candidate |
| --- | ---: | ---: |
| Preview / dry spell / decision / powers / input | 26 / 115 / 32 / 372 / 9 | Same |
| Witnesses / stories / settlement | 149 / 91 / 157 | Same |
| Drought / boundaries | 160 / 134 | Same |
| Focus | Absent | 122 |
| Disposable gameplay history | 5,175 in 56 groups | 5,177 in 56 groups |
| Committed benchmark history | 5,175, one expected failure | 5,177, same one failure |

All focused and disposable gameplay runs exited 0 with zero failures. Both benchmark runs exited 1 with only `production gameplay shell runnable from project` in P1A3. Two recursive boundary scans each see one more simulation file. The P1A3 group rises from 59 to 60. This accounts for the full drift. The actual PR #8 launch, drought replay and candidate launch ran on Linux under desktop software Vulkan, Godot Forward Mobile. Game Render Studio target verification used native Godot frames, simulated touch and completed session data. No external art runtime is needed.

The extra live routes use a sign at (−2500, −1550), three distant signs after Rain to empty reserve, and two valid moves of stone 66 at ticks 48 and 50 into the clearing. Recognition alone never proposed construction. Reserve replenished at 48, 84 and 120, then remained capped at three earned units through 168. The obstruction interrupted the walk exactly once and left all three original objects intact.

## Faults and review gates

| Case | Why it cannot publish |
| --- | --- |
| Two participants, one enthusiast or duplicate ID | Need three distinct sorted IDs. |
| Recognition 199, devotion 119 with no reverence, reverence 99 with no devotion | Miss the respective inclusive limits. Exact boundaries pass. Recognition by itself is insufficient. |
| Three witnesses only, unrelated origin or a listener who also saw the event | The listener must have a supporting update from the relevant report and no direct memory of its origin. |
| Lost intent, eligibility or position | The current choice, evidence and approach must still match. A declined or interrupted attempt spends no stones. |
| Missing or wrong site, missing destination or occupied clearing | Check the authored location, object and free space. A normal two-move obstruction also tests release of the pending action. |
| Competing offer, retry, forged decision, movable copy, wrong cause, invalid types or altered carry | One pending slot and one publication. Replay rejects unsupported state even with a new checksum. |
| Dropped presence during publication | Candidate rejected with unchanged live index, events and world. The subsequent retry matches an uninterrupted commit. |

**Logic.** Verified the fixture, individual decisions, single commit, attendance, prayer, zero reserve, delayed grants, cap, pause, catch-up and failure boundaries. A separate sign-only route produces recognition without construction.

**Compatibility.** Compared inherited 1C.1 through 1D.2 restart output byte for byte with the parent. Legacy rain conversion verifies its source, transforms a detached copy, validates and re-signs with the shared helper. Schema 3 and all earlier profiles remain readable. Spell version 7 is opt-in. No automatic conversion invents a clearing or retroactive belief.

**Endurance.** Tested 10,000 saturated reward samples, the spent-reserve route through tick 168 and inherited aftermath through tick 180. The latter retained 13 meal/rest completions after tick 144. Long-session performance, memory growth and phone endurance are open.

**Meaning.** Independent exposure and interpretation produce the distinct judgments in the fixture. Settlement counts are derived. No automatic attribution follows a command.

**Experience.** The scripted desktop route used touch for Rain and selections, replay, checkpoint restore, assembly and later visits. See [listener](02-listener.jpg), [witness](03-witness.jpg), [assembly](04-assembly.jpg), [clearing](05-cairn.jpg), [prayer](07-prayer.jpg) and [silence](08-silence.jpg). These are reduced review frames. Readability and unaided discovery on phones and the product owner's 30-minute experience check remain pending.

**Scope.** One clearing, one object, three actions. No institutional religion, expansion to 1E.1, benchmark edit, export, optimization, phase freeze or acceptance. Existing hardware, historical compatibility and candidate-generation review gates remain open.

**Explainability.** Two independent starts and four fresh-process disk restores matched the uninterrupted suffixes at 20, 52, 55 and 56. Object 105 remained at (−3400, −600) with cause 486 and actors 6, 12 and 13. The probe continuation at 108 had 765 events and 43 memories. Its next random draw was 2439769024.

```text
collective evidence  7cf1d21cfa7c73fe7ad662d304fc984d74675ad0059cf7de30fc1351921209db
authority at 56      54d569af5ff0ff7975aa73b2bca3599efdec4357fb6f48ee45ee01e2f2155ac8
authority at 108     cf8db8eb6605f6fb3e3668b49d029be44a80b69250c2c16379f9a2cce96cb3b7
ledger at 108        6a6f410e84d2cb19910c8aad86297d0080203f5012dcdfec4fe66780e54d816d
RNG at 108           6055fbe9372edcb40133ce29ceae18b8f961156c161f60157516dd02218edc4b
```

For independent review, start with silence, try to explain the first story without reading the fixture, then compare the recorded decisions and disk traces. Check how the single-site policy, return on interruption, static thresholds and first available visitor affect legibility and variety. These are assumptions to evaluate.
