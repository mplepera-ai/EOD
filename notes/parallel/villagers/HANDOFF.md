# Session 3 / V4 · Give 40 villagers different days

**Ready for Matthew’s review.** The owner asked for different daily responsibilities and relationships across the 40 villagers, with essential meals and rest ahead of socializing. [Results and three example days](v4/README.md) · [Watch West Ridge](v4/days.mp4) · [40 timelines](v4/quiet.svg) · [Evidence manifest](v4/SHA256SUMS) · [Draft PR 17](https://github.com/mplepera-ai/EOD/pull/17)

Run [people_demo.tscn](../../../game/prototypes/eod_agents/people_demo.tscn) directly with **F6**. Press **D** for Days. Compare the four households, follow an individual, scrub a day or use **V** for their next visit. Try Alder at 257 and 272 on Quiet. Briar prepares an extra place, Alder eats there and they meet afterward. Close with **Esc**. **K** still opens the V3 crew and **C** the choices inspector.

## Revision and recovery

| Item | Verified value |
|---|---|
| Worktree and upstream | Isolated `villagers` worktree on `prototype/living-village-ai`, tracking the same branch on origin. No local changes required after the notes commit. |
| [Session](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/03-villagers.md) and [agreement](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/contracts.md) | `docs/1b-gameplay-prompts` at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21`, unchanged |
| Original base and verified develop | `7156d5c8ac0216bc169156a94a5b321b247c61db` |
| [Starting V3 handoff](https://github.com/mplepera-ai/EOD/blob/8181ccd179838ace8eb3191a9859ccf4a791ca7e/notes/parallel/villagers/HANDOFF.md) | `8181ccd179838ace8eb3191a9859ccf4a791ca7e` with game tree `f96c78fe25057663b9e6a2de541e8f48826bb755` matching tested V3 `0eeb7731fe3475bfc8c21efd768fedbf1afbe926` |
| Tested code | [0ae343683c7714970513978964ae76199c0e2d93](https://github.com/mplepera-ai/EOD/commit/0ae343683c7714970513978964ae76199c0e2d93) |
| Game tree | `ead652244cece3986d6c82723fe11591e9115b73` |
| Prototype subtree | `865fb7232b4b1736e7bfcdb445d5efc7e3f70fcd` |
| Notes subtree with probes before this report | `7ce1ea1bedbe1c43418315b84ab99e9bfd589fb5` |
| [Shared input](../../../game/prototypes/eod_agents/first-home.json) | Unchanged copy of `notes/1b-gameplay-prompts/parallel/first-home.json` at the docs pin. SHA-256 `f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff` |
| [Schedule inputs](../../../game/prototypes/eod_agents/day_yard.gd) | V4 code pin. Four independent projections of the named starting households. Synthetic work invitations, rota, local coordinates, weather effect, familiar neighbors and fixed home sequence. |
| Manifest | SHA-256 `b583a72fc9e60aa33e143c0750a2bf9d6216a2f3817d27204fb878267ca9517e` |

Linux x86-64. Official Godot `4.7.2.stable.official.ed1daf0bf` with assertions, executable SHA-256 `8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e`. Python 3.12.16 and FFmpeg 7.1.6. Vulkan Mobile on Mesa llvmpipe with a private virtual X display. Functional checks used isolated profiles and outputs but shared a host. Timing fields in the inherited suite are incidental. No benchmark, physical device or release claim.

## Verification on the tested code

| Check | Expected and observed |
|---|---|
| [Replay](v4/replay.txt) and [probe](v4/probe.txt) | Exit 0. Quiet and Rain through 1,800 with all 40 villagers, repeated from fresh processes. Every compared result matched byte for byte, including the raw schedule, controls and pre-commit trial. Starting session snapshot unchanged. |
| [Independent reconstruction](v4/audit.txt) | Exit 0. All 144,000 person-ticks classified. Six full 288-tick days plus 72 ticks per person and route. Each route has 240 distinct complete daily sequences of finished job types. No premature service, overlapping use of a seat, or visit crossing either participant’s threshold. |
| [Care and time](v4/people.csv), [waits](v4/waits.csv), [service delays](v4/access_delays.csv) | Both sides of both thresholds checked for both participants. 2,333 meals and 1,409 mat rests. Every person slept on all six full days per route. All 55 waits of 24 ticks or more have cause breakdowns. The separate need-to-relief delays include travel and service. |
| [Trade and household controls](v4/controls.csv) | Preferred trade matches increased against both no-skill controls. Named leads did more assigned work than with duty preference removed. Earned rapport changed the ordered visits in five of eight household comparisons. All 334 completed meetings were mutual. |
| [Supply and housing](v4/yards.csv) | All eight example schedules reach six delivered and installed units and four construction services. 262 of 264 water requests completed. In each run the last request at 1,798 was still in transit. [Open requests](v4/unfinished.csv) are excluded from completions. |
| [Controls](v4/inspector.txt), [captures](v4/capture.txt) and [clip](v4/clip.txt) | Exit 0. Pointer and keyboard controls, all 40 names, both routes, roster and map selection, replay, seeking, day changes, restoring the clock and original snapshot. 1280×720 and 832×468. Silent 32-second H.264 clip, 640 frames, full decode passed. |
| [V3](v4/crew-replay.txt), [V2](v4/choices-replay.txt), [V1](v4/movement.txt) | Exit 0. V3 also passed before development. All five V3 data files, twelve V2 comparisons, four raw motion and job hashes and the V1 summary match. Both startup paths still pass. |
| [Village Life](v4/village-logic.txt) and [Village Book](v4/book-markers.txt) | Exit 0. 258 and 127 checks passed. Separate writes and reads at 12, 24 and 96 passed. |
| [Inherited suite](v4/suite.txt) | Exit 1. All PASS, FAIL, SUMMARY and EXIT lines match [V3](v3/suite.txt). The sole failure among 5,179 checks remains P1A3, which expects a gameplay shell as the launcher. The project retains the benchmark. |

[Early trials and corrections](v4/attempts.txt) preserve the first issues with specialist opportunities, food queues, sleep and the delayed evening water round, plus implementation and audit fixes. The late watch and priority for water among work requests reduced the longest completed round from 105 ticks in the shared-sleep trial to 33.

## Reproduce from the repository root

First compare the latest owner instruction, branch, documentation and any local edits with the revisions above. Use the pinned engine on PATH. Keep the fresh directories outside the repository.

```bash
set -eu
git status --short --branch
git worktree list
git fetch origin prototype/living-village-ai develop docs/1b-gameplay-prompts
tested=0ae343683c7714970513978964ae76199c0e2d93
git merge-base --is-ancestor "$tested" HEAD
git diff --exit-code "$tested" HEAD -- game 'notes/parallel/villagers/*.gd' 'notes/parallel/villagers/*.py' 'notes/parallel/villagers/*.sh'
git diff --exit-code 7156d5c8ac0216bc169156a94a5b321b247c61db HEAD -- . ':!game/prototypes/eod_agents/' ':!notes/parallel/villagers/'
here="$PWD/notes/parallel/villagers"
for v in v1 v2 v3 v4; do (cd "$here/$v" && sha256sum -c --quiet SHA256SUMS); done
work=$(mktemp -d)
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
```

The Mobile checks require a display. Use fresh profiles for these and the inherited checks. Keep each write/read pair together. The last command reproduces the known exit 1.

```bash
fresh_profile() {
  HOME=$(mktemp -d "$work/profile.XXXXXX")
  export HOME XDG_DATA_HOME="$HOME/data" XDG_CACHE_HOME="$HOME/cache" XDG_CONFIG_HOME="$HOME/config"
}
mkdir "$work/screens" "$work/movie"
fresh_profile
godot --path game --rendering-method mobile --resolution 1280x720 --audio-driver Dummy -s "$here/day_controls.gd" -- "$work/screens"
fresh_profile
godot --path game --rendering-method mobile --resolution 1280x720 --audio-driver Dummy -s "$here/day_movie.gd" -- "$work/movie"
ffmpeg -loglevel error -framerate 20 -i "$work/movie/day-%04d.jpg" -map 0:v -c:v libx264 -crf 17 -preset medium -pix_fmt yuv420p -movflags +faststart "$work/days.mp4"
ffmpeg -v error -xerror -i "$work/days.mp4" -f null -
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
| Logic | Reciprocal meetings, duty cover, travel budgets, station access, service timing and fixed material accounting passed independent checks. |
| Compatibility | No production writes. The original state and V1–V3 outputs match. Known project launcher assertion remains open. |
| Endurance | Two complete 1,800-tick routes, matched controls and fresh replays. No claims about longer endurance, persistent memory or future weather. |
| Meaning | Only completed service grants relief. Loading counts as labor. Loaded movement counts as travel. Physical home installation and occupancy remain with B. |
| Experience | Direct scene, eight captures and continuous video ready. Human comprehension and owner acceptance pending. |
| Scope | Only this session’s prototype and notes. No imported sibling code, production allocator, save schema, shared art, startup or launch changes. No approval or merge. |
| Explainability | Per-person activity, contacts, jobs, delays, failed bids, work dependencies and unfinished requests are recorded. The roster and day strip are read-only. |

**For B.** At start `prototype/resources-construction` was at `a8b792d4c672ca25414fa512692a0a36cacdbbb3` with the B1 handoff. At verification [the B2 handoff](https://github.com/mplepera-ai/EOD/blob/34ef94982f449b53dccd06015328d0449b51a3fc/notes/parallel/building/HANDOFF.md) at `34ef94982f449b53dccd06015328d0449b51a3fc` awaited owner review. It covers timber supply. Building and occupancy are still planned. [Household projections](v4/homes.csv) at this notes checkpoint assume accepted work time slots on fixed illustrative supplier responses. Actual reservations, inventory, construction, cancellation and occupancy are untested here. The V1 [travel expiry cases](v1/expiry.csv) still apply to any future adapter.

**For G and F.** [Compressed trace](v4/days.jsonl.gz), [ordered visits](v4/visits.csv) and [per-day rows](v4/calendar.csv) at this notes checkpoint document map positions, activity, elapsed time and relationships. The [planner](https://github.com/mplepera-ai/EOD/blob/0ae343683c7714970513978964ae76199c0e2d93/game/prototypes/eod_agents/day_run.gd) projects local straight paths. Obstacle avoidance, navigation in the real settlement, inter-household relationships and persistence are untested. These rows are outside the Village Book and have no save authority.

## Next eligible operation

No decision is needed to reproduce V4. V5 awaits dispatch. Verify this handoff, run the V4 command and compare the latest supplier handoff before introducing stress cases.

> Continue EOD Session 3 on prototype/living-village-ai with V5 only. Verify V4 and the pinned roadmap. Preserve essential meals and rest ahead of visits. Remove a resource, close a path, interrupt construction, introduce an urgent crop need and test a shrine competing with a home. Show what happens without player intervention. Check reproducibility, fairness and bounded waits or recorded causes. Publish the stress report, first bad ticks, a trace for G and capacity and cancellation needs for B and F. Stay in the villager sandbox, update draft PR 17 and do not merge.
