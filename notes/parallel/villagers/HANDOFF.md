# Session 3 / V5a · Walking estimates in the villager inspector

**Ready for Matthew’s review.** At tick 12 Alder is still walking in the study. The original task completed at tick 7 and recorded an extra place. The inspector now puts the projected timing under **Walking estimate** and hides it in Original.

[Three cases and receipts](v5a/README.md) · [Before](v5a/before.jpg) · [After](v5a/alder.jpg) · [Original](v5a/original.jpg) · [Checksums](v5a/SHA256SUMS) · [V5 handoff as submitted](https://github.com/mplepera-ai/EOD/blob/5c7e46ba949e79049acea17599ab001ff9c2f716/notes/parallel/villagers/HANDOFF.md) · [Draft PR 17](https://github.com/mplepera-ai/EOD/pull/17)

## Review the change

Open [people_demo.tscn](../../../game/prototypes/eod_agents/people_demo.tscn) directly with **F6**. Pause on Quiet at **012 s** using **Space**. Compare Alder with **Tab**. Switch back to Walking and use the arrows beside the selected name to find Moss and Dara. The [measured labels](v5a/after.csv) distinguish late, on time and exactly at expiry. The [completion receipts](v5a/receipts.jsonl) show what actually happened.

**S** still opens [V5 Trials](v5/README.md). Use **Left / Right** for incidents, **Up / Down** for people and **Esc** to resume the previous study. **D**, **K** and **C** open Days, Crew and Choices.

## Source and scope

| Record | Verified revision |
|---|---|
| Assignment | Matthew requested V5a only. The [post-audit dispatch](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/post-audit-actions.md) agrees. No merge or production edits. |
| Checkout | Isolated `v5a` clone of `mplepera-ai/EOD` on `prototype/living-village-ai` tracking the same origin branch. The remote started exactly at the requested pin. Two later local review commits changed the scope and remain separate and unpublished. No pending V5a edits after the evidence commit. |
| Parent | [5c7e46ba949e79049acea17599ab001ff9c2f716](https://github.com/mplepera-ai/EOD/commit/5c7e46ba949e79049acea17599ab001ff9c2f716) has the same game tree `5b9d15e535c46b676427f7ca3d53f393e2051290` as V5 code `19d94fece295d2b8470a777f132fb940a70c0191`. |
| Upstream | `develop` remained at `7156d5c8ac0216bc169156a94a5b321b247c61db`. The [roadmap](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/03-villagers.md) and fixture are unchanged since `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21`. Reviewed the [agreement](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/contracts.md) at `docs/1b-gameplay-prompts` revision `1527d5742a5d2b94761619826c233612c98bac5c`. It adds the miracles session without changing V’s scope. |
| Code | [Walking label and probes](https://github.com/mplepera-ai/EOD/commit/07f94db259828d8fff2acc354cc71d606adb768c) followed by [tested 8b9e45a1afb458a4ffd258de5107d405a62a8873](https://github.com/mplepera-ai/EOD/commit/8b9e45a1afb458a4ffd258de5107d405a62a8873). This handoff is in a separate notes commit. |
| Tested trees | Game `0fcd8b6d21414ca137561323063c0f2b67d8f52f`, agents `589e92c2434a70fc277c25e6205c80f38e4e0450`, villager notes before evidence `21051d7cd68c553d7fb5bd6553f9b3d64127cad0`. |
| Evidence | [25 files](v5a/SHA256SUMS). Manifest SHA-256 `7dfbaed10693e717f0ee575b28ed684368ee316b43615adc9d213b2d2bb320fe`. [Engine, fixture, code and trace hashes](v5a/checks.txt). |

Only [panel.gd](../../../game/prototypes/eod_agents/panel.gd) changed under `game/`. It uses the existing trip records. The [probe](inspect_v5a.gd) alone compares the independent receipts. No changes to decisions, model, schedules, controls, project entry point or V1–V5 evidence. No new interface offered to other sessions. Existing [V5 exchange](v5/EXCHANGE.md), [first-home fixture](../../../game/prototypes/eod_agents/first-home.json) and simulated suppliers remain in use. Joint resource and construction integration remains untested.

## Verification

Linux x86-64, Python 3.12.16, official Godot `4.7.2.stable.official.ed1daf0bf` with assertions. Separate temporary profiles and output directories. Headless logic and Vulkan Mobile with Mesa llvmpipe under Xvfb. Functional replays shared the host. No timing or physical-device claims.

| Gate | Result |
|---|---|
| Logic | Passed. [Full run](v5a/full.txt) exited 0. All three receipts matched a separate village stopped at tick 12. A negative control rejected the pinned inspector. [First discrepancies and fixes](v5a/attempts.txt). |
| Compatibility | [46 deterministic files](v5a/matched.sha256), four raw V1 digests and all 159 earlier manifest entries verified. [Village Life](v5a/1e-1b.txt), [Village Book](v5a/1e-2.txt) and [write/read](v5a/offers.txt) exited 0. The [suite](v5a/suite.txt) exited 1 as expected. P1A3 expects the gameplay shell instead of the configured benchmark. One failure among 5,179 checks. Status lines identical to V5. |
| Endurance | Passed the existing [V1](v5a/v1.txt), [V2](v5a/v2.txt), [V3](v5a/v3.txt), [V4](v5a/v4.txt) and [V5](v5a/v5.txt) studies, all exit 0. Reversed bids reproduced every V5 digest and the complete stress trace. Both runs covered 32 household trials of 1,800 ticks each. The independent [balance replay](v5/balance.md) matched all 57,632 boundaries. |
| Meaning | The inspector distinguishes three timing outcomes for the completed tasks. Original shows no estimate. Study timing cannot change a real claim or issue a receipt. Existing meal and rest protections passed. |
| Experience | [Pinned](v5a/before-mobile.txt) and [corrected](v5a/capture.txt) captures exited 0. Original at 1280×720 matched byte for byte. The corrected inspector also fit [832×468](v5a/small.jpg). Human comprehension awaits review. |
| Scope | Verified the two allowed directories against develop and the single game file against the dispatch pin. No changes to the previous evidence sets. |
| Explainability | [Inspection rows](v5a/after.csv) identify the actors, decisions, limits, walking arrivals and actual event IDs. Future arrivals stay hidden until their displayed tick. |

## Repeat from the repository root

Use the pinned engine on PATH and a checkout with the V5 parent available. Start with `git status --short --branch` and check the latest instructions and branch head. Use a new scratch directory for each run. The [runner](run-v5a.sh) archives the parent game, runs both inspectors and checks diagnostics and completion markers. Omitting `full` runs just the inspector comparison.

```bash
set -euo pipefail
n="$PWD/notes/parallel/villagers"
work="$(mktemp -d)"
bash "$n/run-v5a.sh" "$work/check" full | tee "$work/full.txt"
cmp "$work/check/matched.sha256" "$n/v5a/matched.sha256"
(cd "$n" && sha256sum --check --quiet v5a/matched.sha256)
(cd "$n/v5a" && sha256sum --check --quiet SHA256SUMS)
```

For the rendered comparison use a private X display and the same engine. Keep the shell variables above. The probe captures both views at 1280×720 and resizes the corrected view to 832×468.

```bash
profile() {
    export HOME="$work/home-$1"
    mkdir "$HOME"
    export XDG_DATA_HOME="$HOME/data" XDG_CACHE_HOME="$HOME/cache" XDG_CONFIG_HOME="$HOME/config"
}
for which in before after; do
    profile "$which"
    project="$PWD/game"
    if test "$which" = before; then project="$work/check/base/game"; fi
    dest="$work/$which"
    mkdir "$dest"
    godot --path "$project" --rendering-method mobile --display-driver x11 --audio-driver Dummy \
        --resolution 1280x720 --quit-after 240 --script "$n/inspect_v5a.gd" -- "$which" "$dest" >"$dest/capture.txt" 2>&1
    if grep -Eq 'ERROR:|WARNING:|Assertion failed|FATAL' "$dest/capture.txt"; then exit 1; fi
    grep "^INSPECTION_OK $which" "$dest/capture.txt"
    cmp "$dest/inspection.csv" "$work/check/$which/inspection.csv"
    cmp "$dest/receipts.jsonl" "$work/check/$which/receipts.jsonl"
done
cmp "$work/before/original.jpg" "$work/after/original.jpg"
```

The supplemental checks use the same `profile` function. Only the write/read partners for one tick share a profile. For the balance check, use [the V5 procedure](v5/balance.md) with `"$work/check/v5/v5"` as the source of both new traces and compare the generated CSV with `"$n/v5/balances.csv"`.

```bash
for key in 1e-1b 1e-2; do
    profile "$key"
    godot --headless --path game --quit-after 360 --script "$PWD/notes/$key/logic.gd"
done
for tick in 12 24 96; do
    profile "offers-$tick"
    for op in write read; do
        godot --headless --path game --quit-after 180 --script "$PWD/notes/1e-2/offers.gd" -- "$tick" "$op"
    done
done
```

## Next operation

Matthew can review whether the estimate is clear. No further milestone is assigned.

> Review EOD Session 3 V5a on prototype/living-village-ai. Verify the latest handoff against tested code 8b9e45a1afb458a4ffd258de5107d405a62a8873. Run the full comparison above. At tick 12 compare Alder, Moss and Dara with the original completion receipts. Check Original and Walking, the reversed trace and the single P1A3 exception. Report any discrepancy before integration. Leave the draft unmerged.
