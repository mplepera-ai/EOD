# First home | I0 working agreement

[Schedule](README.md) · [Correction prompts](post-audit-actions.md) · [Historical integration plan](integration.md) · [Common fixture](first-home.json)

30 December 2026. **Two owner decisions are settled.** The engineering proposals below are for review. This document does not dispatch new code or grant acceptance. Use the original audited trees for comparisons. Preserve their histories.

## Matthew’s decisions

### B-CANCEL-02 · A fresh proposal needs fresh evidence and consent

A withdrawal closes that proposal permanently. A household still needing shelter may make a new proposal with new evidence and consent. The previous proposal, labor, receipts, withdrawals and material history remain inspectable.

- **V** records the unmet need, the fresh assessment and consent. **B** assigns a new proposal ID distinct from the plot ID. Keep the history link to the withdrawn proposal. Revalidate plot access, competing claims, workers and available materials. Close or explicitly settle any outstanding physical custody from the earlier proposal.
- **Example** — household 101 withdraws a proposal for plot 501. A later shelter assessment and new consent allow another application for 501 if it is still available. Old commands cannot target the new proposal by plot alone. No new construction, occupancy or refund occurs merely because the old project was closed.
- **Prove** — refusal with stale consent, reused evidence, resolved shelter need or occupied plot. Accept fresh evidence and consent once. Duplicate requests return the same result. Save and restore across withdrawal and a later application. Check old transcripts, resources, receipts and the Why link.
- **Sequencing** — B4a keeps the existing refusal for the same project. A later, explicitly assigned building policy change introduces the new identity. Do not relax B4a to permit resurrection.

### B-ORDER-01 · Let the shed start with stock on hand

When the home lacks its sixth log and the shed has the three it needs, **let the shed start immediately**. Do not reserve the five yard logs for the home because another log is in transit. Keep a higher priority for shelter when both are eligible. A delivery commitment is never spendable timber.

| Event | Available or recoverable timber | In transit | Committed to shed | Result |
|---|---:|---:|---:|---|
| Initial state | 5 | 1 | 0 | Home needs six. Shed is eligible. |
| Shed awarded three | 2 | 1 | 3 | Home remains proposed. |
| Sixth piece arrives | 3 | 0 | 3 | Shed can finish. Home needs three more pieces. |
| Example with three further lawful deliveries | 6 | 0 | 3 | Recheck home eligibility, need, consent and access. |

The table summarizes allocation. Keep individual claims, stock, cargo and installed materials distinct in the ledger. Stored timber counts toward potential supply only through a legal withdrawal. The last row requires extra supply outside the six-log control. Do not invent it, unlock the control tree silently or change the recorded `late` history. With no further supply the home may wait indefinitely. Explain the shortage. The choice to build the shed is intended behavior.

**B** publishes missing amounts and usable stock. **V** can consider lawful gathering or hauling when other needs allow. **G** shows actual progress. Re-evaluate on supply, release and demand changes. Test the six-ready home-first control, five-plus-one shed-first control, failed delivery, already claimed timber, duplicate unload, no supply and later genuine resupply. Verify every physical piece exactly once.

## Engineering proposals for an isolated first-home test

| Boundary | Proposed rule and authority | Required test |
|---|---|---|
| Time and identity | Foundation owns advancing simulation ticks. Keep revision, command ID, tick, render frame and worker identity distinct. Translate fixture workers 201/202 to concrete V actors explicitly. | At pause, 1× and 4×, the same tick inputs yield identical events even with rendering disabled. Refuse missing or ambiguous mappings. |
| Effort | B owns progress for each project, stage and installment. V submits validated elapsed work. Use integer effort ticks. Only B commits a whole unit at its threshold. | In the V5 relief example at tick 139, preserve 5 of 12 ticks. A substitute contributes 7. Check 11/12 gives zero units, 12/12 gives one, duplicates add nothing. Pause and restore at 5/12. |
| Interrupted work | A person can leave to meet a need. Release that person's work authority. Retain lawful progress with the active proposal. Withdrawal closes it and records its disposition. | A late receipt from the first worker cannot double-pay the substitute. Reject work on withdrawn proposals. Never transfer prior labor to a fresh proposal silently. |
| Claims | B issues a unique claim with an exclusive expiry tick. Size the initial term from route, load and service estimates. Renew only by explicit accepted progress before expiry. | For expiry 53 allow pickup at 52, refuse at 53. Test renewal, pause, missed deadline, reroute, a second bidder and recovery. Expiry releases uncollected stock. Carried goods stay with the carrier until a verified delivery, return or handoff. |
| Authority | B alone owns physical inventory, plot capacity, construction and occupancy. V proposes work and reports arrivals. G reads committed state. R may offer a public proposal. M requests a transfer. | Retire V's prerecorded supplier and replies, B's scripted crew and any V3 forced need changes on the joined route. Race a pickup and an M request for the same log. Accept at most one. A losing cast spends zero. |
| Presentation | Render explicit status before stage thresholds. Keep evidence for waits and cancellation. | At the B4 `cancel` tick 12 show cancellation, not the G3 fallback footprint. Use shed-specific stages. Verify the two-log pose against actual IDs. |
| Persistence | Foundation owns the approved durable boundary. Save outstanding claims, effective deadlines, proposal identity, physical IDs and custody, work fractions, receipts, occupancy, RNG and pending outputs. | Cold-process reload with two logs in transit, mid-frame at partial effort, immediately after withdrawal and after occupancy. Compare continuations, stale outputs, failed writes and backup recovery. A detached packet alone does not qualify. |

### Coordinates

Use an explicitly named world frame in integer X/Z centimetres. Store a versioned transform per study. The following are proposed conventions for a disposable test. Existing visual placements still require calibration.

| Input | Transform into or out of the common frame |
|---|---|
| B and V3 first-home fixture | Identity in an isolated fixture world. For placement in another world add a recorded origin and orientation. Anchors are 501 (200,400), 301 (900,0), 302 (1000,300), control 303 (3300,0). |
| V5 ward | Subtract the recorded ward centre from authored coordinates to get local offsets. Apply the chosen axis mapping and add the target ward centre. Example source centre (−2500,−2200). Do not apply the centre twice. |
| G study | Subtract the agreed world origin, transform horizontal axes, then divide by 100 to get scene metres. Elevation comes from the terrain. The authored tree at −15.7 m is not a verified fixture correspondence. Bind individual assets to entity IDs and check additional independent landmarks. |
| R4 and G sanctuary | Keep the absolute Village Life centimetre anchors in their named frame. For a separate study use an explicit placement transform. Preserve outdoor stones, both approaches, six places and the aisle. |

Round-trip each reference point through the inverse transform to the original centimetre. Test mirrored axes, invalid scale, absent origin, wrong frame, collision and loaded approach clearance. Reject an uncalibrated placement. Do not claim that the four maps already coincide.

### Admission to later work

1. Verify B4a and G5a independently. The two owner choices above resolve policy questions only. B5 can be considered after B4a verification and a separate dispatch. B5 can use a labeled proposal fixture.
2. Agree on the implementation of new proposals and the contract tests before joining the systems. Retain an unassisted home as the first playable control. First-home work does not require the temple or a miracle.
3. Keep the 3-timber, 2-work shrine separate from the 12-timber, 8-work hall and the 3-timber shed. Give the hall its own lawful supply. Keep the hall empty beside the historical outdoor stones. Integrated religion still requires explicit approval.
4. The M1 fixture's extra loose log 300-1 is external to the six B pieces. Never add it to a joined run without recording an actual source. R5 remains a design. Keep the contributor cap global in any Mixed trial.

## Reference pins

| Study | Submitted head | Tested code or calculation |
|---|---|---|
| G | a6b572268b086b66fc91b65cf66ed0f44bd17e63 | 0794958f06a615293008110e5837a96c6fb299c3 |
| V | 5c7e46ba949e79049acea17599ab001ff9c2f716 | 19d94fece295d2b8470a777f132fb940a70c0191 |
| B | f4ff93549fee8f40b0959ac3173e25bae7d7870f | b040932f254cc71837b5727a2545d2b0f24652a3 |
| R | d42823504fb9f0737d4942b4e7d57dc3818b40cd | a096ef1ab613e94ee4a60a845a3d7e40ac93c35c |
| M, outside this audit | c3de05446263a7f8f5bd3bdf43801b63c562a424 | f4c2b671b6eca96874d6c3d7e78fa455e61b753e |

Reviewed against the owner-supplied Claude audit of G5/V5/B4/R5, especially `pkg/findings.csv`, `pkg/compatibility-table.md` and `runs/X-receipt-readers.txt`. Original documentation ec23a95f0b17be8db65d78839eb54bf12495a81b. Game baseline 7156d5c8ac0216bc169156a94a5b321b247c61db.
