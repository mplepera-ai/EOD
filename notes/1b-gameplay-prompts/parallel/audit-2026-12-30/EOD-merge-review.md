# Echoes of Divinity | Shared merge review
**30 December 2026 · mplepera-ai/EOD · HOLD.** Use this as a review handoff, not a new milestone. No shared branch changed. The six current deliveries can coexist in Git. The graphics selection defect is still present and the required engine and rendered checks remain open.

## Common instruction for all six sessions

> Stay on your assigned branch. Verify the reference table below against origin. Read the working agreement, first-home contract and your current handoff, in that order. The contract records the two accepted gameplay decisions; it does not approve the rest of the engineering proposals. The dated schedule and PR titles lag the current deliveries. Report your branch, exact head, develop parent, planning SHA, fixture digest, scope and blockers. If a ref moves, stop and reconcile it. Do not reset, rebase, merge, push to a shared branch, begin a new milestone, or treat a prototype as a production feature. The next recommended work is the G5a correction and independent review only. Keep the other sessions at review.

**Reference sources:** [Working agreement](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/contracts.md) · [First-home contract](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/first-home-contract.md) · [G5a assignment](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/post-audit-actions.md) · [Integration plan](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/integration.md).

### Immutable references

- Game parent: `develop` at `7156d5c8ac0216bc169156a94a5b321b247c61db` (merged PR #16). Game tree `ece162075f7c2b0af82dd29674770b2ef3a06f54`.
- Planning only: `docs/1b-gameplay-prompts` at `1527d5742a5d2b94761619826c233612c98bac5c`. Do not merge it into the game.
- Accepted branch: `main` at `c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3`. Leave untouched.
- Fixture: `notes/1b-gameplay-prompts/parallel/first-home.json`, SHA-256 `f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff`. The four copies in G, V, B and M are byte-identical to the planning copy.
- Acceptance engine: Godot `4.7.2.stable.official.ed1daf0bf`, assertions enabled. Use Mobile/Vulkan for rendered checks and disposable profiles. F6: `res://preview/village_life.tscn`. F5 runs the separate benchmark.

| Session | Branch and current delivery | Tested source | Published head |
|---|---|---|---|
| 1 · Foundation | `fix/1e2a-villager-explanations` · [1E.2a, draft #19](https://github.com/mplepera-ai/EOD/pull/19) | `e8a92fdc577f0d87137751801585f1d25d404ec9` | `36ddb053698e93b224ce7e014f23e75e3357449f` |
| 2 · Graphics | `prototype/visual-upgrade` · [G5 + Willow Bend](https://github.com/mplepera-ai/EOD/blob/a6b572268b086b66fc91b65cf66ed0f44bd17e63/notes/parallel/graphics/HANDOFF.md) | `0794958f06a615293008110e5837a96c6fb299c3` | `a6b572268b086b66fc91b65cf66ed0f44bd17e63` |
| 3 · Villagers | `prototype/living-village-ai` · [V5a, draft #17](https://github.com/mplepera-ai/EOD/pull/17) | `8b9e45a1afb458a4ffd258de5107d405a62a8873` | `6aac170f87b72d141ebd61ed99a39e4f45848502` |
| 4 · Construction | `prototype/resources-construction` · [B5a, draft #18](https://github.com/mplepera-ai/EOD/pull/18) | `d052bbf554dd19ab0c156d2d9ced28a2f634bcc3` | `adecbcff1a30cb2ae6173cb767bed275b6385053` |
| 5 · Divine economy | `design/divine-economy` · [R5 design](https://github.com/mplepera-ai/EOD/blob/d42823504fb9f0737d4942b4e7d57dc3818b40cd/notes/parallel/belief/HANDOFF.md) | `a096ef1ab613e94ee4a60a845a3d7e40ac93c35c` | `d42823504fb9f0737d4942b4e7d57dc3818b40cd` |
| 6 · Miracles | `prototype/divine-powers` · [M3 Fire & Weather](https://github.com/mplepera-ai/EOD/blob/e1e153f2490752aff02026a1befeeaa60ff80b59/notes/parallel/miracles/HANDOFF.md) | `bada627b9533d1f4f20b3b61cf4ee6c88fbffaa8` | `e1e153f2490752aff02026a1befeeaa60ff80b59` |

Run the [read-only reference checker](EOD-check-pins.py) with `python /path/to/EOD-check-pins.py` at the root of a full EOD clone. It reads Git refs and objects, verifies ancestry, the tested game trees and the five fixture hashes. It does not fetch, change files or authorize acceptance. Use `--offline` only for a local tracking-ref comparison. A changed head is a deliberate stop: issue a revised matrix after review. The six branch heads matched origin twice. Only #17, #18 and #19 are open PRs; all are drafts against develop. The graphics, economy and miracles branches have no open PR.

## First action: G5a only

**Reproduced at the published graphics head.** Freeze Willow Bend at sample 28 with the wide camera. Tap the projected pixel of actor index 28 (villager ID 38) five times. Direct scene calls and simulated mouse press/release pairs agree.

| Viewport | Villager IDs visited | Count from the overlay's current recentered query |
|---|---|---|
| 640 × 360 | 38 → 36 → 39 → 37 → 38 | 4 → 3 → 2 → 3 → 4 |
| 1280 × 720 | 38 → 38 → 38 → 38 → 38 | 1 throughout |
| 2400 × 1080 | 38 → 38 → 38 → 38 → 38 | 1 throughout |

The minimum 12-pixel radius in `game/prototypes/eod_visual/village/director.gd` covers a different world area at each resolution. The overlay queries around the selected actor rather than the original tap. The counts above were calculated using that query, not captured from a rendered display. The six existing graphics suites passed 140,489 checks but did not cover this failure.

**Dispatch to Session 2:** Start at the G head above. Keep the picking radius consistent in reference or world coordinates. Use the original tap's ordered candidate set for the cycle and displayed count. Preserve the art and simulation. Test all three sizes, 75% and 100% rendering, close view, camera pan, resize, empty ground, single actor, UI buttons and gesture cancellation. Verify a stable count of four and a complete cycle at all sizes in this case. Rerun all six suites, publish before/after evidence, pin the resulting code and delivery separately, and stop for independent review. No other milestone.

To reproduce the selection failure, run the [companion probe](EOD-G5a-probe.gd) from outside the repository in a disposable checkout with isolated user data:

```text
godot --headless --path game --quit-after 180 --script /absolute/path/to/EOD-G5a-probe.gd
```

The current checkout returns 1 and identifies the two larger viewports. A corrected selection should return 0. The probe checks selection, not the rendered HUD. Verify the count separately on the pinned Mobile renderer. An exit with no terminal `SELECTION_ONLY` line is not a pass.

## What the audit established

A disposable, detached merge rehearsal used Foundation → Graphics → Villagers → Construction → Economy → Miracles. No conflicts or tracked working-tree changes remained. The combined tree was `0f77a327559d6efc2834da3336ce57e782c30262`, with game tree `e29e2a705beb77952e5357fa2cab417c0712ec8a`. These are local comparison fingerprints, not remote commits. A G5a correction will change them.

The 1,783 changed paths include 168 new prototype files and one production edit, `game/presentation/read_models/village_book.gd`. No production simulation, save, startup or regression fixture changed. Each tested source has the same game tree as its published head. All 1,947 entries across 23 manifests matched at their original delivery revisions, not against later replacements. All 12 direct scene smoke launches completed. This establishes code coexistence, not an integrated village.

**Fresh runs** used Godot 4.8.stable.official.6b1d9928d headless, with isolated profiles. The inherited suite ran 5,179 checks: 5,177 passed, with two failures: pinned engine version and the known P1A3 gameplay-shell assertion against the Android benchmark launcher. The separate B4a and B5 suites each failed their version assertion only. The B5a input test requires a display and was not qualified. The M2 replay driver initially required arguments; the subsequent explicit write/read runs passed. No new device, rendered or timing qualification is claimed. Archived 4.7.2 results do not replace a final run of the combined tree.

| Session | Fresh result and next review |
|---|---|
| Foundation | Compared 5,464 Quiet and 5,510 Rain decisions through tick 1,800. Decision IDs, timing, actors, needs, task lists and choices matched. Below-threshold hunger labels fell from 811/834 to zero; low-band contradictions from 1,306/1,307 to zero. The categories overlap. Juniper's first card now matches Why → Back at tick 24. Rechecked the archived verifier and 7 + 11 negative controls. Finish [independent review](https://github.com/mplepera-ai/EOD/blob/36ddb053698e93b224ce7e014f23e75e3357449f/notes/1e-2a/Claude_Audit.md), including save limits, layouts and human comprehension. No new save format. |
| Graphics | G5a is missing at the published head. Fix only the selection and count behavior above. Preserve the outdoor cairn and separate hall. The G4 replay still uses older V2 movement data, not V5 live decisions. |
| Villagers | V2 tested 40 choices and 30,003 sensitivity points. V3 custody and priority checks and V4's 144,000 person-tick audit passed. V5 normal and reversed bids matched the archived trace across 576,000 person-ticks per pass. V5a displayed late, on-time and at-expiry estimates for Alder, Moss and Dara. Verify the pinned full inspection and update the PR summary to V5a. Supplier replies remain scripted. |
| Construction | B4a exercised 16 withdrawal cases and 68 cancellation boundaries, with 10 explicit pauses. The extra move delivered the load and completed the home at tick 28. B5a passed 271 feedback assertions, matched all 230 receipts across 11 cases and restored 241 states with 7,443 continuation ticks. Repeat display-dependent input checks. Regenerate detached Home first packets 14–35 or resume from tick 13; the corrected labor reason changes the receipt history, not production saves. |
| Divine economy | R1–R5 calculations reproduced, with the common first-home fixture checked for R2–R5. Accept the design record separately. The 180-tick Rain target while saving is settled; the global three-person cap and Mixed versus Flat trial are proposals, not live rules. |
| Miracles | M1 model, stone and scene checks passed. M2 restored 235 boundaries and 4,501 later steps. Two M3 runs matched each other and the archived trace, routes and exposure exports byte for byte. Review the M1–M3 chain, including rendered controls, before any M4 work. The mock rack, crop response, exposure and reserve are not production authorities. |

## Decisions to carry forward

1. **B-ORDER-01 — verified in the construction prototype.** With six ready, the home takes priority and opens at tick 28. With five in the yard and one carried, the shed claims three at receipt 5, leaving two unclaimed. Receipt 6 unloads the sixth once. An exact retry creates no second delivery. The shed opens at tick 39. The home remains three logs short and the remaining three are stored, not automatically available. Do not confuse this with V5's separate shrine experiment.
2. **B-CANCEL-02 — only the closure half is implemented.** After withdrawal, the old site refuses reserve, claim and another proposal. The project is keyed by plot, so there is no way to submit a new proposal on the same plot with fresh evidence and consent. This was deliberately outside B4a. It is not a regression in that correction. Before a joined first-home route, assign a separate testable lifecycle: preserve the old ID, history and custody, validate ongoing need and new consent, create a distinct proposal ID, reject stale commands and duplicates, and prove a cold restart. Do not reopen the canceled project.
3. **Shared authority is still a proposal.** V chooses tasks and reports arrivals; B must own inventory, work, custody and occupancy; G renders committed events; F owns persistence. Resolve V's 5 + 7 effort ticks versus B's whole work units, exclusive expiry, actor mapping and world transforms before joining. The 3-log shed, 3-log/2-work shrine and 12-log/8-work hall are distinct. M1's loose log 300-1 is external to the six-log fixture. A failed transfer must not spend power.

## Review and merge order

1. **Now:** complete G5a; keep the other tracks in review. Ask each session to acknowledge the reference table and any drift. Reconcile the planning status without rewriting historic evidence. Do not begin F2, R6, M4, a temple integration or a new parallel round.
2. **Verify:** independently review the exact new graphics head, #19, #17, #18 and M1–M3, and confirm R5 as design only. Record source, scope, logic, compatibility, endurance, meaning, experience and explainability. Use the pinned Godot, separate fresh profiles and rendered checks. Have the owner review the visible changes. Update stale summaries; do not silently substitute newer heads.
3. **Consolidate:** after review, use a new integration branch based on the approved develop SHA. Preserve history and validate each merge. Recommended sequence: #19 first, then G5a, #17, #18, M3 and the R5 design record. Either retarget the drafts with approval or integrate their pinned heads in one review PR. Do not merge the same changes twice. Keep the planning branch separate. Do not promote to main.
4. **Gate the combined PR:** rerun the inherited suite and all focused checks, deterministic comparisons, 26 save/load pairs, D1/V1, 30-minute desktop session, Fast and adjacent save-limit cases. Check the benchmark exception only in its own configuration. Compare the reviewed tree and evidence, record owner acceptance, then merge once to develop. Give all six sessions that exact new SHA and the updated planning SHA; require agreement before further parallel work.
5. **After the merge:** the first joint deliverable should be one unassisted home. Replace the scripted supplier and crew with real arrivals and accepted construction receipts, show the reason for delays, and prove restart while carrying, mid-frame, after withdrawal and after occupancy. The temple, live worship economy and miracle-assisted comparison come later.
