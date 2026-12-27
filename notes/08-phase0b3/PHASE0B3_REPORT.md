# Phase 0B.3 human meaning candidate — Document 35 only

The authorized actual-event -> observation -> interpretation -> memory/belief primitive pipeline is implemented, with structured knowledge-safe WHY queries and headless integration evidence. This is a review candidate. First Miracle, final Phase 0B acceptance and Code Baseline 0.2 freeze are not claimed or begun.

## Authority and exact starting point

Before any source edit, `phase0b3_prepare.py` mechanically verified clean HEAD exactly `16e3a38e8c6fc0ae968e0434229c09a1627b08a9` and accepted Phase 0B.1 `32a79aca6ef52293c770f057f06fb8e7dc7407a0` as an ancestor. The existing exact repository was reused; the supplied accepted bundle supplied the original annotated `checkpoint-phase0b2-accepted` tag, verified to peel to that HEAD. Branch: `feature/phase0b3-human-meaning`. Accepted tags/history remain intact.

The standalone user-supplied Documents 35 and 45 are byte-identical to dispatch copies. The full dispatch is preserved as `phase0b3/dispatch.zip`, SHA-256 `899b12b5a200a8c20258a56018a39efb074b7142541cc80315f2112bb73323b3`; internal manifest passes 29/29. Architecture manifest passes 26/26 and all 28 architecture files remain byte-identical. The prior dispatches and schema-1 golden fixture remain unchanged. Golden SHA-256: `804f237b690b48ccfb6f12509618de95ad0e5c29968e583ae5827fba05a28b93`.

See `phase0b3-integrity.txt`, `phase0b3-lineage.txt` and `phase0b3-protected-code.txt`. The exact final candidate/parent and ZIP/bundle hashes are in the external delivery receipt to avoid a self-referential commit hash. `tests/verify_phase0b3_lineage.ps1` supports pre-edit HEAD and the final direct-child candidate and mechanically checks protected files.

## Production implementation and input choices

- `domain/humans/meaning_rules.gd` contains generic fixed-point perception, candidate validation/scoring, interpretation tie selection and belief math. No world search, theology, hidden evidence injection or collective inference exists.
- `simulation/humans/human_meaning.gd` coordinates the explicit observer transaction. For each sorted observer with nonzero quality it emits observation, interpretation, creates persistent memory plus reciprocal owner membership, emits memory-created, then optionally updates the attributed subject belief. All inputs are validated before any candidate RNG/event work; final validation precedes publication. Mid-request ID/event exhaustion rolls everything back.
- WorldSession adds `process_human_event`, `why_interpretation`, `why_memory` and `why_belief`. Existing advance, utility inputs and current-intent WHY bodies are byte-identical. No cadence trigger invokes meaning processing.
- `persistence/snapshots/meaning_validation.gd` validates new controlled events/records and rejects partial causal chains, hidden-fact projection errors, bad quality/support/tie data, invalid subjects, incorrect memory encoding/defaults and inconsistent belief changes/final records. Existing schema validation adds the new module and reserves the new `human.meaning` source-system namespace for atomic service publication. No EventLedger implementation change occurred.

The observer API uses two aligned arrays: strictly ascending unique villager IDs and exact PerceptionInputs. Fact keys are unique existing top-level source keys; the service sorts them and deeply copies selected values. Nested facts are visible only as part of an explicitly selected top-level key. The caller supplies the visibility policy; this slice cannot decide spatial visibility. Missing/duplicate keys, malformed normalized values and hidden/nonnumeric/out-of-range evidence references reject the request. A zero factor or rounded-zero product produces no observation, memory, belief, identity or RNG draw. Empty observer lists are validated no-ops.

Quality applies the shared fixed-point helper left-to-right to visibility, distance quality and attention. Candidate support starts at supplied base, adds sorted centered-trait contributions and observed evidence contributions, then clamps 0..10,000. Trait/evidence weights are signed BPS [-10,000,10,000]. `observation_quality_bps` is reserved derived evidence; other evidence must be an observed int in 0..10,000. Supplied candidate definitions, actual components and winner are recorded; confidence is selected support, not objective truth. Exact ties use stable interpretation-key order and `human.interpretation_tiebreak` only. Valence is a supplied label with no gameplay interpretation.

Belief effect keys are the six independent dimension names without `_bps`, bounded [-5,000,5,000] before confidence scaling. Persisted values use `_bps` fields. Missing effects are zero. Signed formula deltas are recorded separately from clamped new values. A nonzero subject must be a reserved allocated global identity with no human/settlement/household/memory type; the world root is not a reserved subject. Zero subject produces no belief update. Existing beliefs supply old values; a missing belief starts at six zeroes. No alignment aggregate or cross-axis coupling is introduced.

Memory facts are copied from observation only. Salience is max(quality, support), emotion zero, retention normal, and last-reinforced equals creation tick. Every explicit request represents fresh processing; repeated delivery is not deduplicated and produces another observation/memory rather than reinforcing an old memory. This primitive has no transmission, compaction, decay or reinforcement behavior.

## Causal evidence, WHY and compatibility

The production chain is actual -> observation -> interpretation -> memory-created -> belief update, with direct observation/interpretation parents on memory creation and interpretation/memory-created parents on belief update. Full records are detached; numeric component comparisons are type-strict. Consecutive production belief events chain previous new values into subsequent old values, and current records match the latest event. A pre-existing accepted legacy belief can supply the first old values; historical evidence is not fabricated to explain an old storage-only record.

WHY includes the owned observation, interpretation, memory and belief evidence as applicable. The objective source is explicitly projected to event ID/type/tick; hidden source facts remain available only through the separate objective ledger API and never appear as villager knowledge. Causal traversal is bounded (3 levels for interpretation, 4 for belief). Unknown/non-owner lookups return empty results. Legacy records without pipeline history return their record plus an explicit evidence-unavailable flag.

Save schema remains 2. SaveService, codec, shared integrity, migrations, frozen schema-1 validators, allocators, RNG, integer clock, HumanSchema and HumanStore remain byte-identical. The new namespace has stronger semantic validation; accepted legacy storage behavior remains. No global registration-uniqueness semantics were added.

M.1 guard: utility ACTIONS/WEIGHTS, continuation formula, context-provider semantics, cadence, planned-end interval, threshold-parent breadth and current-intent acquisition/last-material-change WHY are unchanged. Entire utility selector, ActionContext, maintenance and config files match the accepted commit. Existing `valid_decision` is unchanged, including the accepted decision state_deltas follow-up. Low codec wording and fixed-point guard remain untouched. Future tuning still requires the accepted historical-save compatibility ADR gate.

## Tests and reproducibility

All 2,540 accepted assertions remain and prior `phase0b1.gd`/`phase0b2.gd` files are byte-identical. The prior runner is byte-identical after removing only the seven new B3 hook lines. No accepted assertion or expected behavior was changed. Six new groups add 188 assertions, for **37 groups / 2,728 assertions / zero failures**, with zero warnings/errors in both full normal and clean-export runs.

New coverage includes quality math and rounded zero; strict observer/input/candidate validation; non-observer and zero-quality ignorance; hidden-fact non-leakage and hidden-source perturbation invariance; actual trait-driven candidate diversity; independent support arithmetic/clamps; zero-subject behavior; all six positive/negative belief bounds, independence and frozen fear/dependence numeric invariants; real tie RNG continuation across disk save/load; memory reciprocity/deep-copy isolation; exact causal links/knowledge-safe WHY; late allocation failure rollback; semantic corruption including boolean/float substitutions; checksum-valid malformed meaning rejection through the real disk load path; and standard/stress fixture deterministic digests and budgets.

Final logs are `phase0b3-test-output.txt` and `phase0b3-clean-checkout-test-output.txt`. The clean source is exported from the staged Git tree and every exported file compared to its Git object, with fresh runtime directories and no imported editor cache. Final executable sources are compared to that tested export before commit. Only evidence/report files are finalized after testing.

The unchanged wrapper pins `4.7.2.stable.official.ed1daf0bf`, runs `--headless --path <repository> --script res://tests/run.gd --quit-after 600`, captures full output and fails on warnings/errors or missing success summary. Its local CA override is temporary and removed afterward; no runtime network dependency is added.

```powershell
./tests/verify_phase0b3_lineage.ps1 -Git <git.exe>
./tests/run.ps1 -Godot <Godot_v4.7.2-stable_win64_console.exe> -RuntimeRoot <fresh-runtime> -CertificateBundle <local-ca-bundle.crt> -Log <full-log>
```

For a source-only clean export, run the lineage gate against its source repository and verify export identity first. The export intentionally contains no `.git` directory. The prior phase-specific lineage scripts remain historical tools for their own checkpoints.

Structural scans cover all new authoritative files: domain 4, simulation 3, events 1, AI 2, core 4, app 1, persistence 8, with zero violations. The complete production dependency graph remains acyclic. Both runs create zero renderable/gameplay nodes and retain one headless root node initially/finally.

## Integration, growth and remaining gates

`tests/fixtures/meaning_scenario.gd` uses production registration/input APIs only: one settlement, 12 households, 40 villagers, deterministic trait differences, a reserved synthetic subject and a generic anomaly with visible and hidden facts. Twelve explicit observer candidates yield nine nonzero-quality observers. The stress case uses 100 villagers/25 households and 30 candidates yielding 24 observers. Both advance 30 simulated days with the unchanged maintenance code before meaning processing. The provider remains at its conservative default unavailable context; the separate preserved B2 fixtures continue exercising all feasible actions.

Digests cover canonical authoritative world plus ledger, excluding wall-clock save-envelope metadata. The standard digest matches repeated runs, reversed candidate input order, real save/load and post-load processing continuation. Bounds are unchanged: standard <5 MB and stress <10 MB; both also stay below warning thresholds. No history is pruned and no MAX_BYTES value is raised. Exact timings, bytes, events and digests are recorded in both logs and the delivery evidence.

Processing work is proportional to explicit observers and candidate/weight count, without spatial discovery or all-pairs villager scans. Subject indexes, complete candidate copying and persistence semantic validation have additional world/history-dependent costs. Tests provide bounded local diagnostics, not a renderer/mobile capacity or long-campaign claim.

No new blocking deferred item is identified. P0A-DEFER-001 remains OPEN and byte-identical. M.1 and the accepted Low follow-ups remain governed as above. Long-term event/memory growth, future spatial providers, visibility policies, rumor/transmission and historical rule changes require later authorized work.

Logic, Compatibility, bounded Endurance, controlled Meaning and structured Explainability have executable evidence. Experience remains N/A because no playable/rendered slice is authorized. Scope is limited by the recorded diff and protected-code checks; independent chief-developer and Claude reviews remain required for final gate disposition.


| Measurement | Normal | Clean export |
|---|---:|---:|
| 40-villager creation (us) | 79,351 | 85,574 |
| Standard 30-day advance (us) | 1,607,749 | 1,578,229 |
| Standard meaning transaction (us) | 82,503 | 79,223 |
| Standard save (us) | 512,687 | 535,971 |
| Standard load (us) | 282,983 | 290,217 |
| Standard save (bytes) | 368,780 | 368,780 |
| Standard events | 485 | 485 |
| 100-villager 30-day advance (us) | 4,227,606 | 4,237,403 |
| Stress meaning transaction (us) | 223,914 | 219,231 |
| Stress save (bytes) | 928,296 | 928,296 |
| Stress events | 1,211 | 1,211 |

Exact normal/clean digests are recorded in `phase0b3-data-evidence.md`.

## Stop

Document 35 only is complete and packaged for review. There is no GodState, miracle/divine power, theology rule, rumor, collective belief, culture/religion/institution, science system, memory compaction/decay, economy/movement, presentation, Resume redesign, action execution, thread/native extension, runtime LLM or new dependency. First Miracle remains unauthorized and unstarted. No Phase 0B.3 acceptance or Code Baseline 0.2 freeze is claimed.
