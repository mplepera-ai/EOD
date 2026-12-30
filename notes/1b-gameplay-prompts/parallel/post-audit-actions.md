# Parallel review | 30 December follow-up

[Schedule](README.md) · [I0 working agreement and owner decisions](first-home-contract.md) · [Original audit scope](Claude_G5_V5_B4_R5.md)

The independent audit covers four branches. Its 247 listed files matched the supplied checksums. Its Godot 4.7.2 evidence supersedes the earlier supplemental 4.8 results for this scope. The inherited benchmark had 5,178 passes out of 5,179 on each tested tree. Only the production launcher assertion failed. No hardware or owner acceptance is implied.

| Session | Disposition | Next action |
|---|---|---|
| 1 | [1E.2a candidate](https://github.com/mplepera-ai/EOD/blob/36ddb053698e93b224ce7e014f23e75e3357449f/notes/1e-2a/README.md) outside the audit | Keep its [independent review](https://github.com/mplepera-ai/EOD/blob/36ddb053698e93b224ce7e014f23e75e3357449f/notes/1e-2a/Claude_Audit.md) separate. |
| 2 | G5 and Willow Bend ready with changes | G5a |
| 3 | V5 ready for prototype acceptance. Decisions respond to need, trade and pace. Supplier remains scripted. | Optional V5a |
| 4 | B4 ready with changes | B4a before B5. Optional B4b separately. |
| 5 | R5 ready for design acceptance. Independent results match 39 tables. | Hold runtime changes. Preserve the 180-tick saving target and the global limit of three active contributors. |
| 6 | [M1 delivered](https://github.com/mplepera-ai/EOD/blob/c3de05446263a7f8f5bd3bdf43801b63c562a424/notes/parallel/miracles/HANDOFF.md) outside the audit | Independent M1 review below. |

G5a, B4a, optional V5a and the read-only M1 audit can run concurrently with separate worktrees and profiles. Do not run timing studies together on one machine. The first home and integrated temple remain on hold. No entry below changes an implementation until dispatched.

## Session 4 · B4a

```text
EOD Session 4 / B4a only. In mplepera-ai/EOD verify prototype/resources-construction at f4ff93549fee8f40b0959ac3173e25bae7d7870f (code b040932f254cc71837b5727a2545d2b0f24652a3). If newer work exists, reconcile it without overwriting it. Use a separate checkout and disposable profiles. Godot 4.7.2.stable.official.ed1daf0bf with assertions. Keep draft #18. Only game/prototypes/eod_build/ and notes/parallel/building/.

Reproduce B-CANCEL-01 before editing. From Crew.start with six logs, take one policy step for 501 or three for 502. Cancel before reservation. Repeated order requests reserve the withdrawn site, return existing_site and leave the fingerprint unchanged. Show that withdrawing the shed can strand the fully funded home. In building_workers.gd order(), skip canceled projects before the negative-index test. Preserve transaction refusal of explicit attempts to reserve a withdrawn proposal.

Add failing-before and passing-after tests. Cross both sites, six/late, before/after reserve and live/restored (16 runs). Require other project complete, zero withdrawn use, identical live/restored state and empty next command. Exercise both withdrawn, stale/future revision, wrong site and worker, replay, delayed unload and every cancellation boundary along five histories. Follow for up to 300 orders. Require termination or an explicit pause without repeated refusal. Preserve exactly six distinct pieces across physical locations and losses. Claims never add pieces. No duplicate receipts.

Separately test B-SCRIPT-01. In the cancel example at tick 11 issue a legal move on 501 instead of the scripted cancel. The audit still saw a repeated finish_carry at 17 with two pieces carried after the first fix. Keep explicit rejection while carrying. Address the scripted trigger separately if necessary so the worker completes delivery or enters an explicit hold. Report this control separately from the 68 accepted-cancel branches. Do not weaken any guard.

Preserve the original six-ready and late histories. Matthew permits the shed to take three available logs when five are in the yard and the sixth is incoming. He permits a NEW proposal with fresh evidence and consent after withdrawal. Keeping the old proposal closed is mandatory. Do not implement the new proposal lifecycle in B4a.

Re-run B1–B4 (427, 1,992, 1,213, 5,654 plus new tests), five archived histories and restart JSON byte comparisons, 169 restores with 3,113 later ticks, the boundary sweep and both startup paths. The benchmark expects exactly one P1A3 launcher failure in 5,179. Preserve old evidence. Publish B4a logs, manifest, pins, first divergence, handoff and separate change summaries to this branch only. No merge, production edits, B5 or integration. Stop for independent verification.
```

## Session 2 · G5a

```text
EOD Session 2 / G5a only. In mplepera-ai/EOD verify prototype/visual-upgrade at a6b572268b086b66fc91b65cf66ed0f44bd17e63 (code 0794958f06a615293008110e5837a96c6fb299c3). Reconcile any later work before editing. Use Godot 4.7.2 with assertions, Mobile renderer, disposable user profiles. Own only game/prototypes/eod_visual/ and notes/parallel/graphics/.

Reproduce G-SEL-01 with village/capture.gd at sample 28, wide, scene.actor_pixel(28). Frozen repeated taps select 38 then 36 at 640×360, but 38 twice at 1280×720. In village/director.gd candidates(), express the pick radius in a consistent reference viewport or world scale. Check camera projection and aspect ratio. A clamped overlay scale alone need not preserve the candidate set. Use one definition for selection and visible feedback. In overlay.gd count the actual cycle set at the original tap. Re-centering the query on the newly selected actor currently changes the label from four to three even on the working small view.

Test real pointer input and direct calls. At 640×360, 1280×720 and 2400×1080 use equivalent projected positions at identical pose and camera. Compare ordered IDs, visit every candidate exactly once and wrap. Match the displayed count throughout. Include one person, empty ground, close view, panning, resizing, return from another selection and 75% world scale. Check buttons and gesture cancellations. Re-run six suites (140,489 plus new tests), Revision validation, compact launch and startup comparison. Preserve the original renders and publish new labeled before/after evidence with a new manifest, pins and handoff. No art redesign, performance default, device test, production edits, merge or other branches. Stop for independent verification.
```

## Session 3 · V5a optional

```text
EOD Session 3 / V5a only. Verify mplepera-ai/EOD prototype/living-village-ai at 5c7e46ba949e79049acea17599ab001ff9c2f716. Reconcile any later changes. Godot 4.7.2 with assertions, isolated profiles. In people_demo at tick 12 inspect Alder. The projected expired lease is shown as live. Label the walking estimate explicitly or confine it to the Walking study. Test projected late, on-time and exactly-at-expiry cases. Compare inspection with actual receipts. Keep model, decision logic, schedules and earlier evidence unchanged. Rerun V1–V5, compare digests and reversed-order traces and confirm the single expected P1A3 benchmark failure. Only game/prototypes/eod_agents/ and notes/parallel/villagers/. Publish evidence and handoff on that branch. No merge or production edits.
```

## Claude · Independent M1 review

```text
Read-only independent EOD audit. Pin mplepera-ai/EOD prototype/divine-powers at c3de05446263a7f8f5bd3bdf43801b63c562a424, code f4c2b671b6eca96874d6c3d7e78fa455e61b753e, develop 7156d5c8ac0216bc169156a94a5b321b247c61db. Read notes/1b-gameplay-prompts/parallel/06-miracles.md and contracts.md at docs ec23a95f0b17be8db65d78839eb54bf12495a81b, then notes/parallel/miracles/HANDOFF.md and M1/reproduce.md at the submission. Record drift, verify scope, fixtures and manifests. Use clean detached checkouts, Godot 4.7.2.stable.official.ed1daf0bf, assertions, Mobile rendering and separate empty profiles. Write independent probes outside tracked trees. Separate fresh, archived and unrun checks.

Compare carrier-only delivery of 300-1 at tick 11 with the assisted tick-zero transfer and cost one. Trace the overlay's one external piece against zero original loose timber. Confirm trees 301–303 untouched. Check preview, cancel, focus loss, double confirm, echo, delayed retry, simultaneous pickup, rejected cost, stale revision, missing owner, invalid water, blocked receiver, explicit ground fallback, inclusive reach, cooldown and 1×/4× replay. Verify camera and button releases. Check actual committed events and command IDs, not just the animation. Confirm no belief, completed building, shelter, free resources or duplicate spend. Distinguish the mock rack from real B authority and replay from a durable save.

Reproduce reported 353 model checks, 18 stone checks, 88 scene checks twice, 198 film checks, inherited startup, suite exception and documented compatibility tests. Inspect raw diagnostics even on zero exits. Return the seven gate verdicts, first divergence, reproduction scripts, logs, manifest and smallest correction prompts. State whether the isolated M1 checkpoint is ready for owner acceptance and whether M2 can be considered. No edits, posts, merges, device work, B integration or M2 development.
```

## Claude · Independent G5a and B4a follow-up

```text
After delivery, fetch the current G5a and B4a candidate heads. Record exact SHAs, distinguish tested code from evidence and confirm their ancestry from the G and B pins above. Compare both with their original controls on Godot 4.7.2 in separate worktrees and disposable profiles. Audit only delivered corrections. Independently test the full crowd cycle, displayed count and input at all three sizes. Test all 16 withdrawal cases, the extra-move carrying case, a withdrawal that previously stranded a fully funded home, both withdrawals, delayed unload and the five-history boundary sweep. Check direct invalid requests still fail, the late shed still starts and the original proposal stays closed. The future fresh proposal policy is outside B4a. Rerun the stated suites, compare source scope, manifests and unchanged histories. Return separate verdicts, remaining blockers, logs, first divergent steps and whether B5 is eligible. No approval, code edits, merge, integration, hardware work or public comments.
```

## Later work

After B4a verification, B4b may expose histories 3–5 via visible controls or a legend. Compare each with keyboard playback at 640×360 and 1280×720. Keep this separate from correction work. A new proposal lifecycle needs a separate implementation and tests before the joined route relies on it. B5 still needs a distinct assignment. No integrated temple until B5 and an approved religion implementation both exist.
