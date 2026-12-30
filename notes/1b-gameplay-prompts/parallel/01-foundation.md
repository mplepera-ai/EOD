# Session 1 | Corrections and saves

[Session map](README.md) · [Read the working agreement first](contracts.md) · [Handoff](handoff.md) · [Integration](integration.md)

Branch `fix/1e2a-villager-explanations`. Start from `7156d5c8ac0216bc169156a94a5b321b247c61db` for a new lane. Resume existing work from its verified handoff. Execute only the milestone dispatched.

**Player outcome.** The game tells the truth about a villager's choices. A player who saves halfway through a job gets the same world back.

### F1 · Finish the running 1E.2a correction

The [active brief](../post-audit/Codex_1E_2a_Villager_Explanations.md) controls. Do not reset its checkout, start another runner, or change its required output. If it is still running, leave it in that session. If delivered, inspect its exact draft and handoff before doing anything else.

- Correct X-01 and X-02. Show truthful offer wording and the same evidence before and after Why → Back. Preserve the choice at event 751.
- Complete the existing tests and save-options proposal. Do not implement a save format in F1. Separate the independent verification assignment from self-tests.
- **Exit** — exact evidence, corrected draft or patch and a persistence decision for the owner. Owner reviews the wording and decides how long one world needs to remain saveable.

### F2 · Measure the persistence options

After F1's note is available, use a separate branch `prototype/long-session-saves` from the agreed code parent. Use `notes/parallel/foundation/` for isolated experiments. Review `notes/1d3-3/archive-proposal.md`, Architecture 04 `7 and the original [1E.3 assignment](../EOD_1E3_save_resume_Codex_Prompt.md).

Compare the existing codec, lossless record encoding and bounded segments with verified checkpoints. Reuse production data. Time encoding, prior-generation validation, candidate proof, readback, recovery and refusal separately. Measure 30, 60 and 120 simulated minutes on quiet and Rain routes. Where legacy writes fail, report the refusal accurately and use a live test snapshot for the experiment. Record memory, actual aggregate disk use, cold restart and warm replacement. Keep the 16 MiB decode guard, 2 MB warning and 5 MB hard file budget in view.

**Exit** — a table of measured options, retention proof, migration and rollback plan, and explicit proposed time and space budgets. Preserve ordered typed event IDs, historical Why, memories and receipts. Do not adopt lossy summary rules. Ask for a format decision before F3.

### F3 · Make long sessions recoverable

Production milestone only after a reviewed architecture decision and a new implementation brief with exact parent, branch and file list. Version the format. Read legacy worlds and migrate without destroying the previous generation. Validate world, scenario, generation and all referenced records. Use the shared hauling fixture for a future-facing test, keeping real save fixtures separate.

**Exit** — prove identical live and fresh-process continuations. Exercise former quiet 2123/2124, Rain 2063/2064 and Focus 4223/4224 limits on the legacy format. On the new format test the approved horizon, plus failure at its real bound. Check missing segments, corrupt data, wrong scenarios, failed publish and two consecutive restarts. Independent persistence review before using it in F4.

### F4 · Save, Resume and autosave

Adapt the original 1E.3 brief to the approved integrated successor. Use `gameplay/1e3-save-resume` only after its base is pinned. Provide New, Save, Load and conditional Resume. At least three rotating autosave slots, durable sequence ordering, verified fallback, manual-save isolation, no overlapping writers. Do not change F5 benchmark startup.

**Exit** — restart after more than two full rotations. Corrupt the newest slot, interrupt writes, fill the disk in a controlled fixture, attempt double input and verify restoration while paused. Report recovery accurately. Distinguish platform claims from Linux results.

### F5 · Integration and endurance

On a separate integration dispatch follow [the checklist](integration.md). Establish a stable first-home candidate, then a temple candidate. Repeat a fresh-process restore during a timber delivery and after final occupancy. Document any untested Windows replacement behavior. Send the exact head for independent review and owner play. Do not self-approve.

## At each stop

Update your own handoff. Return a short summary, evidence link, branch and tested SHA, one unresolved decision if needed, and a message naming the next eligible F milestone. Never advance by changing another session’s files.
