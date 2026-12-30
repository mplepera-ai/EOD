# Session 3 / V5 · Challenge the settlement

**Ready for Matthew’s review.** Matthew asked for autonomous responses to shortages, emergencies and competing priorities while preserving meals and rest ahead of socializing. V5 is the last numbered villager milestone in the pinned plan. [Stress report](v5/README.md) · [Watch 37 seconds](v5/trials.mp4) · [Handoff for G, B and F](v5/EXCHANGE.md) · [Evidence hashes](v5/SHA256SUMS) · [Draft PR 17](https://github.com/mplepera-ai/EOD/pull/17)

Run [people_demo.tscn](../../../game/prototypes/eod_agents/people_demo.tscn) directly with **F6**. Press **S** or [Trials](v5/entry.jpg). On Combined, the first call at 44 ends Alder and Juniper’s visit. Follow Fern’s detour at 111 and Gale’s takeover at 149. At 423 a new crop need delays the shrine. Compare Shortage and Surplus at the same tick. **Space** plays or pauses. **Left / Right** steps through incident ticks, **Up / Down** changes the villager and **R** returns to zero. Drag the timeline or click someone on the map. **Esc** returns to the original clock. **D**, **K** and **C** still open the previous inspectors.

## Revisions

| Item | Verified value |
|---|---|
| Worktree and upstream | Separate `villagers` worktree on `prototype/living-village-ai` tracking the same origin branch. No local changes needed after the notes commit. |
| [Roadmap](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/03-villagers.md) and [agreement](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/contracts.md) | `docs/1b-gameplay-prompts` at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21`, unchanged |
| Starting base and verified develop | `7156d5c8ac0216bc169156a94a5b321b247c61db` |
| [V4 handoff](https://github.com/mplepera-ai/EOD/blob/cf31e93574df7321c06ffa6b7903e46204deb0c3/notes/parallel/villagers/HANDOFF.md) | `cf31e93574df7321c06ffa6b7903e46204deb0c3` with game tree `ead652244cece3986d6c82723fe11591e9115b73` matching V4 code `0ae343683c7714970513978964ae76199c0e2d93` |
| Tested V5 code | [19d94fece295d2b8470a777f132fb940a70c0191](https://github.com/mplepera-ai/EOD/commit/19d94fece295d2b8470a777f132fb940a70c0191) |
| Game tree | `5b9d15e535c46b676427f7ca3d53f393e2051290` |
| Prototype subtree | `e7fe2089859d96607767d289f1e23f2ec3442210` |
| Notes subtree with probes before this report | `7b0f2e12a15249ff92cc0e062d5584dc6b70beaf` |
| [First home](../../../game/prototypes/eod_agents/first-home.json) | Unchanged copy of `notes/1b-gameplay-prompts/parallel/first-home.json` at the docs pin. SHA-256 `f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff` |
| [Trial inputs](../../../game/prototypes/eod_agents/crisis_yard.gd) | V5 code pin. Same starting roster and normal dry schedule for all eight cases. Synthetic supplier, weather held fixed, test alerts and four isolated local maps. |
| Manifest | SHA-256 `72e9b46dff358a74e8f0999f15d7d56b6668aa49120eca9d86592e105d336311` |

Linux x86-64. Official Godot `4.7.2.stable.official.ed1daf0bf` with assertions. Executable SHA-256 `8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e`. Python 3.12.16 and FFmpeg 7.1.6. Vulkan Mobile on Mesa llvmpipe with a private virtual X display. Functional checks shared the host with separate profiles and outputs. Timing numbers in inherited logs are incidental. No performance, device, release-build or hardware conclusion.

## Verification on the tested code

| Check | Expected and observed |
|---|---|
| [Replay comparison](v5/replay.txt) and [engine checks](v5/probe.txt) | Exit 0. Eight cases × four households × 1,800 ticks. Reversed incoming bids in a fresh process. Full data and reports matched byte for byte and the source snapshot was unchanged. Pre-push traces also matched. |
| [Independent audit](v5/audit.txt) and [six injected faults](v5/controls.csv) | Exit 0. Reconstructed 576,000 person-ticks, both participants’ service eligibility, all assignments, deadlines, receipts and delay intervals. No visit crossed a meal or rest threshold. Expected first bad ticks detected. [Development corrections](v5/attempts.txt). |
| [Emergencies](v5/crops.csv), [people](v5/people.csv) and [delays](v5/queue.csv) | 24 of 24 calls resolved, longest 70 ticks. Longest assigned wait 88. Four permanent timber holds have continuous reasons. No player action. |
| [Balances](v5/balance.md) and [public playback](v5/motion.csv.gz) | Exit 0. The reconstructed timber totals balanced through all 57,632 boundaries. All 72,000 Combined actor samples matched the corresponding frame’s timber custody and stages. |
| [Inspector](v5/inspector.txt), [captures](v5/capture.txt) and [clip](v5/clip.txt) | Exit 0. Actual pointer and keyboard events, selection, 32 household trials, play, pause, speed, scrubbing and clock restoration. 1280×720 and 832×468. Silent 37-second H.264 clip. Full 740-frame decode passed. |
| [V4](v5/days-replay.txt), [V3](v5/crew-replay.txt), [V2](v5/choices-replay.txt), [V1](v5/movement.txt) | Exit 0. V4 data also matched before development. All V4 CSVs and the compressed trace, five V3 files, twelve V2 comparisons, four raw V1 motion and job hashes and the V1 summary matched. Both startup checks passed. |
| [Village Life](v5/village-logic.txt) and [Village Book](v5/book-markers.txt) | Exit 0. 258 and 127 checks passed. Separate writes and reads at 12, 24 and 96 passed. |
| [Inherited suite](v5/suite.txt) | Expected and observed exit 1. All PASS, FAIL, SUMMARY and EXIT lines match [V4](v4/suite.txt). The one failure among 5,179 checks remains P1A3. It expects the gameplay shell while the project retains its benchmark launcher. No simulation tick applies. |

## Reproduce from the repository root

First compare the latest owner instruction, branch, documentation and any local edits with the revisions above. Use the pinned engine on PATH. Keep the fresh directories outside the repository.

```bash
set -eu
git status --short --branch
git worktree list
git fetch origin prototype/living-village-ai develop docs/1b-gameplay-prompts
tested=19d94fece295d2b8470a777f132fb940a70c0191
git merge-base --is-ancestor "$tested" HEAD
git diff --exit-code "$tested" HEAD -- game 'notes/parallel/villagers/*.gd' 'notes/parallel/villagers/*.py' 'notes/parallel/villagers/*.sh'
git diff --exit-code 7156d5c8ac0216bc169156a94a5b321b247c61db HEAD -- . ':!game/prototypes/eod_agents/' ':!notes/parallel/villagers/'
here="$PWD/notes/parallel/villagers"
for v in v1 v2 v3 v4 v5; do (cd "$here/$v" && sha256sum -c --quiet SHA256SUMS); done
work=$(mktemp -d)
bash "$here/run-v5.sh" "$work/trials"
for file in "$here/v5/"{controls,crops,decisions,people,queue,results}.csv "$here/v5/"{stress.jsonl,motion.csv}.gz; do
  cmp "$file" "$work/trials/v5/$(basename "$file")"
done
bash "$here/run-v4.sh" "$work/days"
for file in "$here/v4/"*.csv "$here/v4/days.jsonl.gz"; do
  cmp "$file" "$work/days/v4/$(basename "$file")"
done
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
cmp "$here/v1/summary.csv" "$work/walks/v1/summary.csv"
```

The Mobile checks require a display. Use fresh profiles for these and the inherited checks. Keep each write/read pair together. The last command reproduces the known exit 1.

```bash
fresh_profile() {
  HOME=$(mktemp -d "$work/profile.XXXXXX")
  export HOME XDG_DATA_HOME="$HOME/data" XDG_CACHE_HOME="$HOME/cache" XDG_CONFIG_HOME="$HOME/config"
}
mkdir "$work/screens" "$work/movie"
fresh_profile
godot --path game --rendering-method mobile --resolution 1280x720 --audio-driver Dummy -s "$here/crisis_controls.gd" -- "$work/screens"
fresh_profile
godot --path game --rendering-method mobile --resolution 1280x720 --audio-driver Dummy -s "$here/crisis_movie.gd" -- "$work/movie"
ffmpeg -loglevel error -framerate 20 -i "$work/movie/trial-%04d.jpg" -map 0:v -c:v libx264 -crf 17 -preset medium -pix_fmt yuv420p -movflags +faststart "$work/trials.mp4"
ffmpeg -v error -xerror -i "$work/trials.mp4" -f null -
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

## Dependencies and remaining limits

- **B** · `prototype/resources-construction` moved from tested B3 code `466ecf999197423dbd54e8a7111ee2ef491be6a9` at dispatch to its [B3 handoff](https://github.com/mplepera-ai/EOD/blob/42f10321bfab0f797fe86a74de6ec9eeebcd22f0/notes/parallel/building/HANDOFF.md) at `42f10321bfab0f797fe86a74de6ec9eeebcd22f0`. That exercise supplies actual receipts to scripted workers. V5 uses its own isolated test responses and makes no shelter grant.
- **R** · [R3 proposal](https://github.com/mplepera-ai/EOD/blob/d42823504fb9f0737d4942b4e7d57dc3818b40cd/notes/parallel/belief/R3/B-G.md) on `design/divine-economy` at R5 handoff `d42823504fb9f0737d4942b4e7d57dc3818b40cd`. Three separate logs and two work units are a design control. Actual clearing access remains unresolved. No belief calculation, approval or prayer event.
- **G** · `prototype/visual-upgrade` moved from G4 `ea118a7c109fda62554bcd23fefa8853e549fa7b` to [G5](https://github.com/mplepera-ai/EOD/blob/e0d7508311bc78bd5355b531b4031f0163cf8ea6/notes/parallel/graphics/HANDOFF.md) at `e0d7508311bc78bd5355b531b4031f0163cf8ea6`. The geometric proposal is for separate access review. V5 uses the original schematic household view and local waypoints. No shared art or route was imported.
- **F** · No remote `fix/1e2a-villager-explanations` ref was returned. V5 does not require F1 edits. No save or reload support for these projected records. The [exchange](v5/EXCHANGE.md), [decisions](v5/decisions.csv), [public trace](v5/motion.csv.gz) and [internal evidence](v5/stress.jsonl.gz) are offered at this notes commit, derived from the code pin above.

## Review

| Gate | Result |
|---|---|
| Logic | Tested needs, linked alerts, stable awards, closure and detour, preserved partial effort, separate reserves and one-time receipts. |
| Compatibility | Prior data unchanged. Known launcher check still open. No integration result claimed. |
| Endurance | All eight 1,800-tick trials repeated. Longer runs, persistent emergencies and arbitrary arrivals remain untested. |
| Meaning | An invitation grants no inventory, construction or belief. Only completed service grants relief. Permanent shortage remains visible. |
| Experience | Eight captures and a continuous clip available. Human comprehension and owner acceptance pending. |
| Scope | Only `game/prototypes/eod_agents/` and `notes/parallel/villagers/`. No production controller, allocator, startup, schema or sibling edits. No merge. |
| Explainability | Event log, delay intervals, person records, negative controls, supply changes and original schedules are preserved. |

## Next eligible operation

No decision is needed to replay V5. Review the combined trial beside Shortage and Shrine. V5 ends the assigned sequence. No V6 is specified. If integration is separately commissioned after the foundation handoff, [I0](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/integration.md) is the exchange review. Before connecting the supplier, decide whether interrupted work preserves fractional progress or restarts a whole work unit. V5 preserves the five ticks.

> Review EOD Session 3 V5 on prototype/living-village-ai. Verify the tested code and notes against the pinned handoff and repeat run-v5.sh. Compare Combined, Shortage and Shrine for all four households. Check both participants’ care gates, the loaded detour, the interrupted frame, crop handoffs and permanent holds. Review the proposed partial-work rule with B. Report any first divergence and evidence on draft PR 17. Do not integrate or merge.
