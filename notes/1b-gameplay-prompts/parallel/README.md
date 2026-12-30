# Echoes of Divinity | Six Codex sessions

**First playable goal — The first home.** A household needs shelter. One villager chooses to fell a tree, another carries timber, and a frame rises on a real plot. A hungry worker can leave for a meal and return. The player can follow the work in Why, save during construction and come back to the same site. A village left alone can finish the home.

**Second goal — The first temple.** Villagers who remember a miracle can propose a shrine. If worship persists, the settlement can commit scarce timber and labor to a temple. A skeptical or struggling village may never do so. The player can see why.

**30 December 2026** · [Next assignments and audit prompts](post-audit-actions.md) · [First-home contract and Matthew’s decisions](first-home-contract.md) · [Power catalog](miracle-catalog.md)

| Session | Latest delivery | Next action |
|---|---|---|
| 1 · Foundation | 1E.2a review candidate | Separate review. Outside the four-session audit. |
| 2 · Graphics Upgrade | G5 plus Willow Bend | G5a crowd selection at three resolutions. |
| 3 · Villager Intelligence | V5 ready for prototype acceptance | Optional V5a projection label. |
| 4 · Resources and Construction | B4 needs correction | B4a cancellation and independent verification before B5. |
| 5 · Divine Economy | R5 ready for design acceptance | Preserve the proposed limits. No runtime approval. |
| 6 · Miracles | M1 Divine Hand submitted separately | Independent M1 audit before deciding on M2. |

Matthew permits a new home proposal with fresh evidence and consent. The old proposal stays closed. The shed may start immediately with three available logs even if a sixth log for the home is already being carried. The two decisions are recorded in [I0](first-home-contract.md). The rest of the contract is proposed for review. No integration or merge is authorized by this update.

[Original chief review](review-G5-V5-B4-R5.md) · [Independent audit scope](Claude_G5_V5_B4_R5.md) · [Miracles](06-miracles.md)

## Original starting points

Matthew owns design and acceptance. These are proposed parallel paths, not a change to the approved phase plan. The letters below are local work IDs. Dispatching one session starts its next bounded task. Reading this folder starts nothing. The original 1E.2 recovery is finished. PRs #14–16 are integrated into `develop`. The active correction has priority over this roadmap.

| Chat to keep | First deliverable | Working branch |
|---|---|---|
| [1 · Corrections and saves](01-foundation.md) | **F1** · Finish the active 1E.2a assignment. Preserve all work in progress. | `fix/1e2a-villager-explanations` |
| [2 · Graphics and animation](02-graphics.md) | **G1** · Show the same grove, villager and cottage in two art directions. | `prototype/visual-upgrade` |
| [3 · Movement and choices](03-villagers.md) | **V1** · Measure synchronized walks, then show a staggered, distance-based trip. | `prototype/living-village-ai` |
| [4 · Resources and construction](04-building.md) | **B1** · Follow a tree from standing timber to a delivered load of wood. | `prototype/resources-construction` |
| [5 · Worship and temple design](05-belief.md) | **R1** · Explain when power runs out and model recovery without a temple. | `design/divine-economy` |
| [6 · Miracles](06-miracles.md) | **M1** · Move an unclaimed log without duplicating timber. | `prototype/divine-powers` |

**Do not start another copy of Session 1.** Check the existing handoff for 1E.2a. Keep the existing chats for 2–5. Session 6 has delivered M1. Keep its review separate. Session 5 owns paper balance analysis. Session 6 owns the experimental effect. Use separate checkouts or Git worktrees, even on one PC.

## What runs together

| Work period | 1 · Foundation | 2 · Art | 3 · People | 4 · Building | 5 · Belief | 6 · Miracles |
|---|---|---|---|---|---| --- |
| Start independently | F1 notebook fix | G1 style board | V1 movement | B1 timber | R1 reserve | M1 Divine Hand |
| Establish rules | F2 save experiment | G2 animation | V2 competing needs | B2 hauling | R2 prayer | M2 Forest and spring |
| Demonstrate a home | F3 durable history | G3 cottage stages | V3 crews | B3 dwelling | R3 shrine | M3 Fire and weather |
| Prove continuity | F4 autosave | G4 village | V4 40 villagers | B4 shared projects | R4 temple | M4 Terrain shaping |
| Prepare review | F5 recovery | G5 temple art | V5 stress tests | B5 temple site | R5 balance | M5 Dream and inspiration |

These rows show useful pairings, not synchronized deadlines. Use the dependency notes in each brief. A fast session can advance independently using the [shared example](contracts.md) when its next task is dispatched. Do not claim integration from a stand-in.

## Start and resume messages

For a delivered milestone, first read the latest HANDOFF.md and the review status above. Keep existing sessions at review until a new task is dispatched. The original start messages below are for reference.

The documentation branch is separate from the game. If the workspace starts on `develop`, read the briefs with `git show` or the GitHub connector. Do not merge the documentation branch into the game. For example, in a Git checkout use the following for Session 4. Replace the last filename for a different session.

```sh
git fetch origin docs/1b-gameplay-prompts
git rev-parse FETCH_HEAD
git show FETCH_HEAD:notes/1b-gameplay-prompts/parallel/README.md
git show FETCH_HEAD:notes/1b-gameplay-prompts/parallel/contracts.md
git show FETCH_HEAD:notes/1b-gameplay-prompts/parallel/04-building.md
```

Record the printed SHA before the next fetch. Use it in place of FETCH_HEAD if returning later.

### 1 · Corrections and saves

```text
EOD Session 1 in mplepera-ai/EOD. If 1E.2a is running, continue it without restarting, switching branches or changing its scope. Otherwise reconcile its last handoff first.
Fetch docs/1b-gameplay-prompts. At one recorded docs SHA read notes/1b-gameplay-prompts/parallel/{README.md,contracts.md,01-foundation.md} and follow just Session 1.
Finish F1 if incomplete. If already delivered, summarize its disposition and identify the next eligible milestone without duplicating F1. Test, save evidence, update your own handoff and return the exact next prompt. No merge.
```

### 2 · Graphics and animation

```text
EOD Session 2 in mplepera-ai/EOD. Use an isolated worktree. Do not touch another session.
Fetch docs/1b-gameplay-prompts. At one recorded docs SHA read notes/1b-gameplay-prompts/parallel/{README.md,contracts.md,02-graphics.md} and follow just Session 2.
Start G1 if new. If resuming, verify your branch and handoff, then finish the current milestone. Test, save evidence, update your own handoff and return the exact next prompt. No merge.
```

### 3 · Movement and choices

```text
EOD Session 3 in mplepera-ai/EOD. Use an isolated worktree. Do not touch another session.
Fetch docs/1b-gameplay-prompts. At one recorded docs SHA read notes/1b-gameplay-prompts/parallel/{README.md,contracts.md,03-villagers.md} and follow just Session 3.
Start V1 if new. If resuming, verify your branch and handoff, then finish the current milestone. Test, save evidence, update your own handoff and return the exact next prompt. No merge.
```

### 4 · Resources and construction

```text
EOD Session 4 in mplepera-ai/EOD. Use an isolated worktree. Do not touch another session.
Fetch docs/1b-gameplay-prompts. At one recorded docs SHA read notes/1b-gameplay-prompts/parallel/{README.md,contracts.md,04-building.md} and follow just Session 4.
Start B1 if new. If resuming, verify your branch and handoff, then finish the current milestone. Test, save evidence, update your own handoff and return the exact next prompt. No merge.
```

### 5 · Worship and temple design

```text
EOD Session 5 in mplepera-ai/EOD. Use an isolated worktree. Do not touch another session.
Fetch docs/1b-gameplay-prompts. At one recorded docs SHA read notes/1b-gameplay-prompts/parallel/{README.md,contracts.md,05-belief.md} and follow just Session 5.
Start R1 if new. If resuming, verify your branch and handoff, then finish the current milestone. Test, save evidence, update your own handoff and return the exact next prompt. No merge.
```

### 6 · Miracles and environmental interaction

```text
EOD Session 6 in mplepera-ai/EOD. Fetch docs/1b-gameplay-prompts and record the SHA. Read notes/1b-gameplay-prompts/parallel/{README.md,contracts.md,06-miracles.md,miracle-catalog.md,handoff.md}. Start M1 only if new. Otherwise resume the same milestone from the handoff. Use a private worktree on prototype/divine-powers. Keep production and sibling branches untouched. Prove one real timber identity through a simulated handoff. Test, document, and stop for review. No merge.
```

## Continue the same chat

```text
Continue your assigned EOD session for one milestone. Read your latest handoff and the pinned roadmap. Resume incomplete work first. If complete, take the next eligible milestone in your own lane. Preserve work and evidence. Respect any open design or acceptance decision. Test, update the handoff, and give me the next command. Do not merge.
```

For a replacement chat, paste the session's numbered start message above and the last handoff link or branch plus commit. State which numbered milestone to continue. If a verified milestone is already complete, do not restart it. Use the [handoff form](handoff.md). If a decision blocks production, finish the scoped analysis or fixture work and name the exact decision.

## Review and integration

Use the [integration checklist](integration.md) at the first cross-session demonstration. Session 1 can act as integrator after its own task, under a separate instruction. Independent review remains separate. Session 6 is the miracles prototype, separate from integration.

- **Owner review 1** — pick one art direction from the G1 pair, judge the V1 walking clip, and watch the B1 log arrive. These can be short clips, not full play sessions.
- **Owner review 2** — play the first home. Observe one household without casting. Then help a second run with Rain. Ask what changed, who did the work, and which unmet need delayed building.
- **Owner review 3** — decide whether worship, resource competition and an optional temple feel earned. Compare a believing village with a skeptical one.
- **Release work** — keep 1F.1 hardening, deferred 1F.2 device testing and 1F.3 acceptance separate. No roadmap entry closes a prior owner gate.

The master design and phase plan on [main](https://github.com/mplepera-ai/EOD/tree/main/docs) remain authoritative. These prototypes explore parts of 2B, 3A, 3B, 6A and 8A early. They do not move those phases to complete. See the [original queue](../README.md) for historical prompts.
