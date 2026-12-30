# Session 3 / V3 · Coordinate a small crew

**Ready for Matthew’s review.** The V3 dispatch asked for cooperation with essential meals and rest ahead of socializing. [Watch the last log](v3/crew.mp4) · [Walkthrough and results](v3/README.md) · [Worker timeline](v3/workers.csv) · [Evidence manifest](v3/SHA256SUMS) · [Draft PR 17](https://github.com/mplepera-ai/EOD/pull/17)

Run [people_demo.tscn](../../../game/prototypes/eod_agents/people_demo.tscn) directly with **F6**. Open **Crew** with **K**. Compare **Meal** and **Relief** at ticks 11–21. One saves the job for the same worker and the other hands it off. In **Rest**, the carrier keeps both logs. **C → Meals and rests** shows which scheduled activity wins when two people could visit. The owner’s instruction resolves the V2 priority question. No new decision is needed to replay V3.

## Revision and recovery

| Item | Verified value |
|---|---|
| Worktree and tracking branch | Isolated `villagers` worktree on `prototype/living-village-ai` tracking the same branch on origin. No uncommitted changes required after this separate notes checkpoint. |
| [Session](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/03-villagers.md) and [agreement](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/contracts.md) | `docs/1b-gameplay-prompts` at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21` |
| Original base and develop at verification | `7156d5c8ac0216bc169156a94a5b321b247c61db` |
| [Starting V2 handoff](https://github.com/mplepera-ai/EOD/blob/78acea6970698661c3a3b020ad3d356456bd2454/notes/parallel/villagers/HANDOFF.md) | `78acea6970698661c3a3b020ad3d356456bd2454` with game tree `72bb472baf57ea480f4e2212447523deb3c25cc1` matching tested V2 `613243767f8acfd64781f83dea277159b660cc7c` |
| [Tested V3 code](https://github.com/mplepera-ai/EOD/commit/0eeb7731fe3475bfc8c21efd768fedbf1afbe926) | `0eeb7731fe3475bfc8c21efd768fedbf1afbe926` |
| Game tree | `f96c78fe25057663b9e6a2de541e8f48826bb755` |
| Prototype subtree | `05005130d2a9e30a4b6e285e0a82fa3486837adb` |
| Villager notes subtree with probes, before this report | `0af8402ed08a01ac7766d9a6c4b25220e9662938` |
| [First-home input](../../../game/prototypes/eod_agents/first-home.json) | Exact copy of `notes/1b-gameplay-prompts/parallel/first-home.json` at the docs pin. SHA-256 `f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff` |
| [Local response fixture](../../../game/prototypes/eod_agents/crew-replies.json) | `crew.replies.v1` at the tested V3 commit. SHA-256 `25d6b3066b30a814949db4af05ec3b5afcc1a04b2b89be7815181f2e4114be2c` |
| V3 manifest | SHA-256 `1355ae6e64d7589d050323214c173ef6920273c39ff3bbd154995a36f4713154` |

Linux x86-64. Official Godot `4.7.2.stable.official.ed1daf0bf` with assertions, executable SHA-256 `8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e`. Python 3.12.16 and FFmpeg 7.1.6. The Mobile renderer ran on Mesa llvmpipe on a private virtual X display. Functional checks shared the host and used separate output directories and disposable profiles. No device or performance conclusions.

## Verification on the tested code

| Check | Expected and observed |
|---|---|
| [Crew](v3/crew.txt) and [audit](v3/audit.txt) | Exit 0. Six runs supply six logs apiece, shortage ends at three. Every receipt follows arrival. No extra timber, duplicate delivery or early work. An approach grants zero units. The load survives a rest, a closure and the negative expiry check. |
| [Priority](v3/priority.txt) and [individual rows](v3/priority.csv) | Exit 0. Both original village hashes match V2 through tick 1,800. Zero of 2,247 meals and 1,891 rests displaced. Checked both sides of the existing hunger and fatigue thresholds and mutual willingness with no unmet need. |
| [Replay](v3/replay.txt) | Exit 0. Two fresh runs of all seven cases and both full village comparisons. Byte-identical output, also matching the pre-commit trial for the compared data. |
| [Controls](v3/controls.txt), [Mobile captures](v3/capture.txt) and [clip](v3/clip.txt) | Exit 0. Clicks, event navigation, playback rates, replay, seek, return and priority display. Village snapshot, clock and rate retained. Ten captures across 1280×720 and 832×468. Silent H.264 at 20 fps, 410 frames including a two-second hold. Full decode passed. |
| [V2](v3/choices-replay.txt) and [V1](v3/movement.txt) | Exit 0. The 12 archived V2 data files match, including controls, legacy order, scores and pairs. Both startup paths and movement checks pass. All four raw motion and job hashes still match. V1’s [lease expiries](v1/expiry.csv) remain relevant. |
| [Village Life](v3/village-logic.txt) and [Village Book](v3/book-markers.txt) | Exit 0. 258 and 127 checks passed. Save and read in separate processes at 12, 24 and 96 passed. |
| [Full inherited suite](v3/suite.txt) | Exit 1, matching [V2](v2/suite.txt) and [the starting project](v1/suite-parent.txt). 5,178/5,179 passed. P1A3 expects a gameplay shell but the benchmark is the configured launcher. No change to the launcher or test. |

[Development failures and fixes](v3/attempts.txt) start with the forester crossing the waiting carrier on the first straight route. The final routes maintain at least one metre of separation in all seven cases. The independent audit also caught a stale position when the path reopened. Both the event and panel issues were fixed before verification.

## Reproduce from the repository root

First compare the latest owner instruction, branch, documentation and any local edits with the revisions above. Use the pinned engine on PATH. Keep the fresh directories outside the repository.

```bash
set -eu
git status --short --branch
git worktree list
git fetch origin prototype/living-village-ai develop docs/1b-gameplay-prompts
tested=0eeb7731fe3475bfc8c21efd768fedbf1afbe926
git merge-base --is-ancestor "$tested" HEAD
git diff --exit-code "$tested" HEAD -- game 'notes/parallel/villagers/*.gd' 'notes/parallel/villagers/*.py' 'notes/parallel/villagers/*.sh'
git diff --exit-code 7156d5c8ac0216bc169156a94a5b321b247c61db HEAD -- . ':!game/prototypes/eod_agents/' ':!notes/parallel/villagers/'
here="$PWD/notes/parallel/villagers"
for v in v1 v2 v3; do (cd "$here/$v" && sha256sum -c --quiet SHA256SUMS); done
work=$(mktemp -d)
bash "$here/run-v3.sh" "$work/crew"
for f in summary.csv workers.csv receipts.csv priority.csv traces.jsonl.gz; do
  cmp "$here/v3/$f" "$work/crew/v3/$f"
done
bash "$here/run-v2.sh" "$work/choices"
for f in comparison.csv drivers.csv sensitivity.csv scenarios.jsonl {quiet,rain}-{controls.json,legacy.csv,pairs.jsonl.gz,visits.csv}; do
  cmp "$here/v2/$f" "$work/choices/v2/$f"
done
bash "$here/run.sh" "$work/walks"
(cd "$work/walks/raw" && sha256sum -c "$here/v2/motion-before.sha256")
```

The Mobile checks require a display. Use fresh profiles for these and the inherited checks. Keep each write/read pair together. The last command reproduces the known exit 1.

```bash
fresh_profile() {
  HOME=$(mktemp -d "$work/profile.XXXXXX")
  export HOME XDG_DATA_HOME="$HOME/data" XDG_CACHE_HOME="$HOME/cache" XDG_CONFIG_HOME="$HOME/config"
}
mkdir "$work/screens" "$work/movie"
fresh_profile
godot --path game --rendering-method mobile --resolution 1280x720 --audio-driver Dummy -s "$here/crew_controls.gd" -- "$work/screens"
fresh_profile
godot --path game --rendering-method mobile --resolution 1280x720 --audio-driver Dummy -s "$here/crew_movie.gd" -- "$work/movie"
ffmpeg -loglevel error -framerate 20 -i "$work/movie/crew-%04d.jpg" -map 0:v -c:v libx264 -crf 17 -preset medium -pix_fmt yuv420p -movflags +faststart "$work/crew.mp4"
ffmpeg -v error -xerror -i "$work/crew.mp4" -f null -
for logic in 1e-1b 1e-2; do
  fresh_profile
  godot --headless --path game -s "$PWD/notes/$logic/logic.gd"
done
for tick in 12 24 96; do
  fresh_profile
  for op in write read; do
    godot --headless --path game -s "$PWD/notes/1e-2/offers.gd" -- "$tick" "$op"
  done
done
fresh_profile
godot --headless --path game -s res://tests/run.gd
```

## Review and dependencies

| Gate | Finding |
|---|---|
| Logic | Arrival gates, receipt order, clearance, conservation, relief, break priority and refusal controls passed in the sandbox. |
| Compatibility | Archived legacy events, original schedules, RNG comparisons, movement and startup unchanged. Known launcher assertion remains open. |
| Endurance | Crew cases last 42–94 ticks. Quiet and Rain are read-only scheduling comparisons through 1,800, with no new full-day behavior claim. |
| Meaning | The worker can ask, travel, wait or stand down. A fixed response supplies the right or denial. Only a receipt changes observed stock or completes service. No shelter awarded. |
| Experience | [Seven interactive cases](v3/README.md), controls and captures available. Human play and comprehension pending. |
| Scope | Only the villager prototype and this lane’s notes. No production allocator, shared state, save, art, sibling code or launcher changes. No merge or approval. |
| Explainability | Ordered decisions, raw preferences, schedule, reasons, arrival links, claim IDs and source receipt chains are inspectable. |

**For B.** Checked [the B1 handoff](https://github.com/mplepera-ai/EOD/blob/cb8ef98247f4fae7c9b9b0da69986e96a2addb0f/notes/parallel/building/HANDOFF.md) on `prototype/resources-construction` at `cb8ef98247f4fae7c9b9b0da69986e96a2addb0f`. B1 is a first delivery awaiting review. No reviewed adapter was available for this job. The fixed record set above models delayed permission, refusal, partial work, release, a stop with cargo and delivery. [Worker events](v3/workers.csv) and [receipt chains](v3/receipts.csv) at this notes checkpoint show the expected sequence. B retains live arbitration, cancellation, stock and site state. No real B integration, save recovery in transit, construction or fairness test ran here.

**For G and F.** [Compressed traces](v3/traces.jsonl.gz) at this notes checkpoint include tick positions, activity, observed supply and causes. The [tested planner](https://github.com/mplepera-ai/EOD/blob/0eeb7731fe3475bfc8c21efd768fedbf1afbe926/game/prototypes/eod_agents/crew_run.gd) uses fixture-local IDs. Keep the replay separate from the Village Book and existing save schema.

## Next eligible milestone

V4 waits for dispatch. First verify this checkpoint, rerun the V3 command above and check for a reviewed building handoff. Keep scheduling separate from the historical controls.

> Continue EOD Session 3 on prototype/living-village-ai with V4 only. Verify the V3 handoff and pinned instructions. Give 40 villagers distinct days with limited skill preferences, household responsibilities and changing social partners. Keep essential meals and rest ahead of visiting. Compare workers, caregivers, farmers, haulers and builders without permanent job locks. Run two 1,800-tick days, publish per-person food, rest, water, travel, productive work, social partners, contention and unfinished work, explain every long wait and show three contrasting days. Check home progress, update the evidence and draft PR 17, and do not merge.
