# Claude | Independent audit of the first four parallel EOD deliveries

You are the independent game systems and player-experience auditor for Matthew LePera. Review the four isolated deliveries below. Give the owner a defensible choice for each one and an integration decision. Disclose any earlier involvement. This is a review assignment only. Do not change source, evidence, branches, PRs, remote state or user saves. Do not post comments. Never start B5 or M1, merge, tag, deploy or test a device. Session 1 and Session 6 are outside the implementation review.

## 1. Pin before reading the proposed verdict

Repository https://github.com/mplepera-ai/EOD. Use full Git history. Fetch the branches and record all heads at start and end. Separate any new delta. Review these exact pins even if a newer branch exists. Use the original scope from `docs/1b-gameplay-prompts` at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21` under `notes/1b-gameplay-prompts/parallel/`. Read README, contracts, first-home.json, relevant session files, integration and the governing master design and architecture on main. The six-session update is prospective. Do not grade the four branches against new M requirements.

Baseline develop `7156d5c8ac0216bc169156a94a5b321b247c61db`. Game tree `ece162075f7c2b0af82dd29674770b2ef3a06f54`. Reference main `c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3`. V is draft #17 and B is draft #18. G and R are published branch heads and need no PR to inspect.

| Session | Branch | Review head | Tested source or calculation |
|---|---|---|---|
| G | [prototype/visual-upgrade](https://github.com/mplepera-ai/EOD/blob/a6b572268b086b66fc91b65cf66ed0f44bd17e63/notes/parallel/graphics/HANDOFF.md) | `a6b572268b086b66fc91b65cf66ed0f44bd17e63` | `0794958f06a615293008110e5837a96c6fb299c3` |
| V | [prototype/living-village-ai](https://github.com/mplepera-ai/EOD/blob/5c7e46ba949e79049acea17599ab001ff9c2f716/notes/parallel/villagers/HANDOFF.md) | `5c7e46ba949e79049acea17599ab001ff9c2f716` | `19d94fece295d2b8470a777f132fb940a70c0191` |
| B | [prototype/resources-construction](https://github.com/mplepera-ai/EOD/blob/f4ff93549fee8f40b0959ac3173e25bae7d7870f/notes/parallel/building/HANDOFF.md) | `f4ff93549fee8f40b0959ac3173e25bae7d7870f` | `b040932f254cc71837b5727a2545d2b0f24652a3` |
| R | [design/divine-economy](https://github.com/mplepera-ai/EOD/blob/d42823504fb9f0737d4942b4e7d57dc3818b40cd/notes/parallel/belief/HANDOFF.md) | `d42823504fb9f0737d4942b4e7d57dc3818b40cd` | `a096ef1ab613e94ee4a60a845a3d7e40ac93c35c` |

Create four clean detached checkouts and a baseline control. Compare the full paths with git diff, including deletes, renamed files, executable flags, test changes and new dependencies. Verify each source-to-head diff, prototype tree, archived hashes and cross-branch references. Resolve historic hashes at their own commits, especially earlier HANDOFF files. Do not rely on a web comparison's file cap. Confirm no production startup, validation, world, save or benchmark changes. Preserve original and failed evidence.

Use Godot `4.7.2.stable.official.ed1daf0bf`, assertions on, Mobile Vulkan for renders, separate disposable HOME and XDG folders per test. Record executable SHA-256, OS, GPU or software renderer and loads. Run timing in isolation. Use independent probes in disposable copies outside the checked-out sources. Other engine versions are supplemental. Count warnings, errors, missing markers and zero exits with assertions separately. Do not relax checks. If blocked, finish independent evidence and mark missing runs pending. Record a resumable manifest after each section.

Before reading the chief review, capture first impressions from the playable studies, outline independent hypotheses and build at least one new adversarial check per lane. Read the handoffs for commands. Study the chief report **after** completing the first test pass, then reconcile every discrepancy. Do not represent yourself as an unbriefed human participant.

## 2. Graphics | G1–G5 and Willow Bend revision

- Follow `notes/parallel/graphics/Revision/validation.md` from the tested code and review successor. Reproduce G1, labor, construction, village, sanctuary and atelier checks. Reconcile 1,164 / 76,085 / 24,955 / 26,114 / 7,486 / 4,685. Verify the revision's manifests, compact launcher, gallery and film provenance. Review the actual G3/G4/G5 inputs rather than assuming live data.
- At 640×360 and 1280×720 compare matched views at 100% scale and the 75% world-scale launcher. Check UI resolution, selection in crowds including tick 28, camera occlusion, night/day legibility, shadow direction, grass shimmer, river movement, hands and grips, gait, load identity and stage restoration. Find whether reduced geometry actually improves frame times. Record median, p95, p99, max, first switch hitch and input delay separately. Compare desktop renders only.
- Honor the separate hall beside the original outdoor stones. Verify it loads empty as specified. Reconcile G anchors with R4, preserve both exits and all six places and test a loaded approach by geometry. Distinguish displayed positions from navigable space. Identify which graphics can be reused now and which still need owner review.

## 3. Villagers | V1–V5

Run `notes/parallel/villagers/run.sh` and `run-v2.sh` through `run-v5.sh` from the repository root using unique absolute external output paths. Read their argument requirements. Inspect the actual assertions, not only final summaries.

- V1 independently derive speeds, first-three-second clustering, deadline misses and idle periods from timed positions on both routes. Reconcile arrivals at and after expiry. Test loaded rerouting, service access, close passes and missed leases. Distinguish a replay from live scheduling.
- V2 reproduce 5,464 quiet and 5,510 Rain legacy decisions, including Fern 751 at 96. Count non-idle alternatives. Perturb one legitimate input and one irrelevant input. Verify ties, an unawarded preference, missing traces and mutual consent.
- V3 prove both people's need thresholds, resource denial, claim expiry, dropped contact and interrupted work. V4 independently recount 144,000 person-ticks, social partners, care waits, unmet needs and job distribution. Look for starvation hidden by averages.
- V5 reproduce 8 × 4 × 1,800 ticks for 40 people overall. Reverse incoming bids in a separate process. Compare raw history, RNG if used, six negative controls, 24 crop calls, material boundaries and 72,000 displayed samples. Use at least one additional perturbation to verify who can actually act. Trace West Ridge events around 44, 111, 139, 149, 165, 221–281, 423 and 612. Check for scripted identity or timing presented as agency. Which entries are fixed test conditions, simulated supplier replies or real decisions?
- Identify whether a five-tick interrupted job can be represented by B's work receipts. Do not silently equate V's shrine, R's hall or B's shed.

## 4. Construction | B1–B4 only

From `notes/parallel/building/B4/reproduce.md` run the inherited B1–B3 checks, B4, restart, boundaries, controls, rendered interaction and receipt reconstruction. Reconcile 427 / 1,992 / 1,213 / 5,654, 169 restores and 3,113 subsequent ticks. Track log identities from tree to final use. Verify contested pickups, authority, blocked paths, repair, teardown, salvage, lost timber, cancellation and indivisible labor. A held claim cannot create a second log.

Write a new state exploration starting at the empty proposal list. Enumerate legal commands and their refusals, including cancellation **before reservation**, during approach, while carrying, before final opening and after damage. Restore at each boundary. After any successful cancellation call the actual worker policy repeatedly and check for progress or explicit terminal hold. Test both buildings, command replay, stale inputs, wrong site and same-revision retry. Distinguish a scripted control failure from a normal UI path. Repeat the chief's minimal control after your independent pass. Confirm or refute on 4.7.2. B5 is unassigned. Do not treat its absence as a B4 defect.

## 5. Divine economy | R1–R5 design only

Run the published R1 balance, R2 prayers, R3 shrine, R4 temple and R5 economy Python checks with assertions and the pinned home input where supported. Recalculate key figures without importing the supplied formula. Verify archive identity and exact regeneration of tables. No changes to evidence. Test zero, near cap, cooldown, full cap and an invalid target separately.

Compare Mixed, Flat and Pulse for the 13 histories at 1/5/15/30/60 minutes. Respect the selected target of two reserve units by 180 advancing ticks from zero when saving. This does not guarantee a valid target. Challenge same-tick credit, duplicate actors, overlapping prayer windows, cap evasion across villages, false worship from Sign, repeated need IDs, aid that closes multiple episodes, temple loss and repeated cheap casts. Verify whether a player can induce self-funding without a separate voluntary decision. Distinguish known retired pricing examples from the recommended proposal. Report whether three contributors is safe for a bounded test.

Check actual Village Life evidence versus invented examples. Test independent dissent and withdrawal, scarce food, no believers and a missing site. Reconcile the optional shelter over the stones with the chosen separate hall. Verify 12 timber and eight work units for the proposed hall, distinct from a three-unit demonstration shrine. Preserve builders and public versus private information.

## 6. Cross-session and inherited checks

Build a read-only compatibility table. Compare fixture hashes, clock conventions, units, namespaces, paths, worker and site IDs, claim lifetime, partial progress, stock, action poses, checkpoint boundaries and visibility. Run the same sample receipt through compatible readers in scratch. Avoid fabricating production adapters. Show what evidence is missing for one authoritative end-to-end first home. Assess temple readiness separately.

Verify parent and branch startup, the focused and gameplay suites and the exact single benchmark exception on the intended configurations. Re-run shared expensive inherited checks on one verified identical production tree where justified, plus lane-specific imports and scripts on each branch. Itemize fresh, reused, unexecuted and unsupported claims. No performance conclusions from a loaded or software-only machine.

## 7. Return to Matthew

Give independent verdicts for G5 plus revision, V5, B4, R5, first-home integration and temple integration. Use READY TO ACCEPT CHECKPOINT, READY WITH CHANGES or NOT READY, with explicit untested gates. Score Logic, Compatibility, Endurance, Meaning, Experience, Scope and Explainability separately. Preserve the earlier decisions on temple style and Rain recovery. Rank defects by player impact. For each include exact commit, file, function, line, first bad tick or revision, reproduction, expected versus actual, test control, root cause, and smallest recommended correction.

Return an executive summary, full report, milestone matrix, findings CSV, cross-session compatibility table, one copy-ready prompt per necessary correction, and evidence ZIP including scripts, raw logs, screenshots, environment, commands, progress and SHA-256 manifest. State what can run in parallel and what must wait. Say explicitly whether B5 can start and which tests must precede integration. Stop before changes or acceptance.
