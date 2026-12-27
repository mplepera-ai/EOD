# Phase 0B.2 implementation candidate — Document 34 only

Needs/health/life-stage maintenance, bounded utility intent selection and actual DecisionTrace/WHY evidence are implemented. No action execution or Phase 0B.3 work is included. This is a candidate for independent review, not an accepted checkpoint or Code Baseline 0.2.

## Starting authority and lineage

Before changing source, `phase0b2_prepare.py` mechanically verified clean HEAD exactly `32a79aca6ef52293c770f057f06fb8e7dc7407a0` and successful ancestry from `cf65261bf8f359dd2b70881f1074e1dc19f9c3b6`. The existing repository was reused at that exact commit; the supplied accepted bundle was fetched to import the original annotated `checkpoint-phase0b1-accepted` governance tag, which was verified to peel to the same commit. The prior baseline was not substituted as the starting point. Branch: `feature/phase0b2-needs-intent`.

`tests/verify_phase0b2_lineage.ps1` repeats the gate before final evidence runs and also supports the completed direct-child candidate. `phase0b2-lineage.txt` records its output. The external delivery receipt records the exact resulting candidate commit and parent, ZIP/bundle hashes, and post-commit ancestry checks. Keeping the candidate hash outside the commit avoids self-reference.

The entire authorized dispatch is preserved byte-for-byte in `phase0b2/dispatch.zip`, SHA-256 `8c92772e13562ab8b967c0ba773cf985a190eadaa528a9ab53543bd34b9e5144`; internal manifest 28/28 passes. Architecture manifest 26/26 passes and all 28 architecture files are unchanged. The accepted prior dispatch ZIP and golden schema-1 fixture are unchanged. See `phase0b2-integrity.txt`.

## Production changes and decisions

- `simulation/humans/human_config.gd`: provisional 12-tick cadence, hunger +220, energy/rest urgency +160 and social +25. Threshold bands are low/moderate/high/critical at 2,500/5,000/7,500. Life stages are derived at 4/13/18/60 years using the frozen 288-tick day and 360-day year; elder is open-ended.
- `simulation/humans/human_maintenance.gd`: chronological maintenance on every crossed positive cadence boundary, ascending EntityId, bounded drift, health mirror, threshold emission and selection. Stable per-villager event order is hunger, energy, safety, social, health threshold changes, then a material decision. Safety does not drift. Health condition/alive are never simulated.
- `ai/humans/action_context.gd`: detached validated production provider input containing only the four feasibility booleans and another villager ID or zero. Default is all unavailable, so idle remains feasible. No fake resource store, social graph, inventory, movement or opportunity scoring is introduced.
- `ai/humans/utility_selector.gd`: feasibility-first exclusion; six action keys in lexical order; need / 100 integer base or idle 5; centered-trait contributions through the accepted fixed-point helper; trait modifier clamp; ordered trait then neutral-context (10,000) application; explicit +5 continuation component; final 0..10,000 clamp. Deferred memory/belief, cultural/social, skill/confidence and environmental/opportunity modifier terms are absent. This is the ADR-033 subset of the frozen pipeline. Exact adjusted ties use stable action order and `human.utility_tiebreak` only.
- `WorldSession`: transaction-safe advance, explicit `set_human_state`, `set_action_context`, `reevaluate_intent`, derived life-stage and `why_current_intent` APIs. Direct state inputs validate exact BPS records and mirror equality, with optional sorted existing evidence IDs and immediate reevaluation. Failures preserve the entire live world, clock, RNG and ledger.
- HumanStore adds internal replacement and sorted-ID access for the detached maintenance transaction. WorldState remains a composition owner. HumanSchema links current production intent to selected action/target. Persistence validation checks actual production trace shape, components, candidate feasibility, historical inputs, selection/tie metadata and prior-intent references. The public event-input boundary also refuses malformed production traces. EventLedger itself is byte-identical; no registration uniqueness strengthening occurred.

The selector's returned trace is exactly what the decision event stores. WHY returns that detached event, current intent and bounded causal edges (maximum depth 32); it never generates explanation prose. Relevant latest threshold IDs are derived from history once per transaction and combined with explicit evidence. No all-pairs villager scan or per-villager history scan is performed.

## Explicit input and persistence contracts

Schema remains 2. SaveService, migration registry, shared integrity helper, canonical codec, frozen schema-1 validators, RNG and clock infrastructure are unchanged. All human state, traces and RNG persist through existing canonical integer serialization.

ActionContext is an external input to the provider boundary, not persisted world authority. An external session restore resets provider inputs; callers must re-supply equivalent context before deterministic continuation. Internal transaction commits retain them. This prevents inputs from a previous world leaking into a replacement world. Save/load tests use the same public provider interface to reapply inputs; no test bypasses the selector or maintains a parallel human model.

An unchanged action/target keeps its original decision event and original start/planned-end pair. The global 12-tick cadence continues reevaluation after that planned end; the interval is metadata, not evidence of execution. A target change is material. An infeasible former action cannot receive continuation or win.

Accepted storage-only intent fixtures remain loadable under their original contract. They are not retroactively assigned invented scores; WHY returns their original facts. All new production selector decisions use the full checked trace. Belief/memory record storage stays at the accepted checkpoint; no later behavior is introduced.

## Regression preservation and new verification

All accepted groups and negative controls remain. The only accepted-test adjustment is the Phase 0B.1 no-drift assertion's advance from 12 to 11 ticks: its pre-maintenance storage/isolation property remains, while new tests separately prove required tick-12 behavior. The old prohibition on any needs/AI behavior is superseded by this authorization. No assertion was removed and the original 2,055-check total remains. Six new groups add 485 checks, for **31 groups / 2,540 assertions**.

New tests cover cadence boundaries and config use; 288 vs 24x12 and offset-jump equivalence; sorted event order; saturation and health mirror; stage endpoints; event/clock/age overflow rollback; malformed inputs and detached reads; every critical-need action; infeasibility exclusion; material target changes; unchanged reevaluation suppression; exact formula shape and independently calculated rounding; actual different-trait choices; absence of deferred scoring terms; WHY evidence parents; corrupted trace/tie rejection; adjusted ties and named-RNG save/load continuation; 40-villager repeated-run/scrambled-order/save-load determinism; and 40/100-villager 30-day growth measurements.

The unchanged boundary scanner covers domain, simulation, events, AI, core, app and persistence. An expanded dependency check includes the new AI/simulation modules and detects no cycles. Both headless runs report zero renderable/gameplay nodes, one root node initially/finally, zero failures and zero warnings/errors. Full logs are `phase0b2-test-output.txt` and `phase0b2-clean-checkout-test-output.txt`.

The final normal source is exported from the staged Git tree for the clean run, without `.godot` cache or runtime files. Each export source file is compared with the staged Git object before testing. Fresh isolated runtime directories are used. The original harness wrapper verifies Godot `4.7.2.stable.official.ed1daf0bf`, executes `--headless --path <repository> --script res://tests/run.gd --quit-after 600`, captures full output and rejects warnings/errors/missing summary.

Reproduce with PowerShell (Git and Godot paths supplied by the caller):

```powershell
./tests/verify_phase0b2_lineage.ps1 -Git <git.exe>
./tests/run.ps1 -Godot <Godot_v4.7.2-stable_win64_console.exe> -RuntimeRoot <fresh-directory> -CertificateBundle <local-ca-bundle.crt> -Log <output-log>
```

For a source-only export, run the lineage gate against its source Git repository first and compare exported files; the export intentionally has no `.git` directory. The CA override is temporary harness configuration and removed on completion. No runtime networking is used.

## Growth, cost and limitations

Both standard and stress cases are bounded 30-day fixtures. The standard includes 40 villagers/12 households; stress includes 100 villagers/25 households. Actual byte sizes and host timings are recorded verbatim in both logs. No save limit was raised or event pruned. The standard remains below the 2 MB warning and 5 MB hard limit; stress remains below the 5 MB warning and 10 MB hard limit.

Per-boundary work is O(N) with a fixed six-action catalog. IDs are sorted at transaction/query boundaries. Full snapshot copying, validation and a single history-index build occur around the transaction and have world/ledger-dependent cost. Direct setup commands favor the accepted isolation model over bulk-creation throughput. These diagnostic timings do not claim mobile/rendering capacity, integrated Phase 0B.3 performance or long-campaign ledger scalability.

Early development caught and fixed an invalid event-importance label and a test variable using the wrong codec return type; final logs contain neither issue. No production test expectation was relaxed to mask them.

No new blocking deferred item is identified. Existing P0A-DEFER-001 stays OPEN and byte-identical. The accepted Low stale codec wording and unreachable fixed-point guard remain unchanged. The accepted registration-history uniqueness limitation remains unchanged. External context/world integration (R-25) and long-term ledger growth remain later-phase risks, with no workaround systems added here.


| Measurement | Normal | Clean export |
|---|---:|---:|
| 40-villager creation (us) | 810,935 | 610,681 |
| 40-villager 30-day advance (us) | 4,204,542 | 3,963,608 |
| Standard save (us) | 848,562 | 891,256 |
| Standard load (us) | 560,262 | 531,755 |
| Standard save (bytes) | 570,891 | 570,891 |
| Standard events | 493 | 493 |
| 100-villager 30-day advance (us) | 11,479,411 | 10,202,725 |
| Stress save (bytes) | 1,423,054 | 1,423,054 |
| Stress events | 1,226 | 1,226 |

## Stop

Document 34 only is complete and packaged for independent review. No action execution, inventory consumption, movement, jobs/skills, social effects, perception/memory/interpretation/belief processing, gods/miracles, presentation, Resume redesign, threads/native extensions or LLM service was added. Phase 0B.3 remains unauthorized and unstarted. No accepted checkpoint or Code Baseline 0.2 is claimed.
