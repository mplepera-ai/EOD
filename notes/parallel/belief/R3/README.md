# R3 · From cairn to shrine

[Public proposal and refusals for B and G](B-G.md) · [Measured visits and paper checks](evidence/results.md) · [Reproduce](check_shrine.py)

**Recommendation for review.** Let a shrine begin with a question from someone who keeps coming back. *“Can we stand here when it rains?”* Two regular visitors must ask for the same shelter. A third person must freely back it. Leave room for someone who wants the stones under open sky.

In the archived half hour, **71 completed visits came from just two people**. A visit counter alone would let those two speak for the village. The proposal below gives them a voice and leaves the decision open. No game rules changed.

## Two histories of Stone clearing

Both runs place three stones at site **65**, center **(−3400, −600) cm**. The site number and position cannot identify the story. Keep the original run, site, construction event and fixed object together. A rebuild, a different run or a missing link cannot inherit support by proximity.

| Recorded profile | Sequence of events | Original builders at tick 56 | What happens next |
|---|---|---|---|
| [Village Life](../../../1e-2/trace.md) | Rain 191 at 20. Proposal 448 and willingness 491 at 48. Arrival 504 at 54. **Build 511 → object 104**. | Alder 6, Fern 11, Iris 14 | Alder completes visit 655 at 80. Fern declines at 96. Fern returns at 152. By 1800, Alder has 36 completed visits and Fern 35. |
| [Legacy Focus](../../../1d3/fixture.md) | Rain 176 at 20. Proposal 415 and willingness 441 at 48. Arrival 476 at 54. **Build 486 → object 105**. | Alder 6, Gale 12, Holly 13 | Alder attends through 80. Gale prays through 104. The cited continuation ends at 108. These visits never enter the Village Life count. |

**A village that never builds.** In [the other Village Life survey](../../../1e-2/audit-evidence/village/logs/village-repeat.log.gz), Rain falls at 29 and 42 (265, 430). Through tick 1800 there is no focus proposal, build or visit. The log cannot tell us what happens after that. In the **paper continuation** people keep helping in the fields and nobody asks for a roof, even if they later gather stones. For as long as that remains true, there is no shrine. Another shower, a full storehouse or unlimited time cannot supply the missing requests. The village has lost no path to power.

## Why someone returns

**Recorded.** The [current selector and visit checks](../../../../game/simulation/humans/sacred_focus.gd) use the founding account, a person's own evidence and eligibility, and one optional offer every 24 ticks when possible. A field task can take precedence. At 96 Fern gets offer 745 and declines in 788. Open [Fern's own decision 751](../../../1e-2/audit-evidence/logs/offer-96-write.log) to learn why. Conversation with Gale won. The later visits show why a refusal should carry no lasting penalty.

**Proposed.** Keep the offer optional. Let people who know the place consider a quiet return, tending the stones or joining someone there. Personal devotion may give someone a reason to pray. Someone else can visit for company or stay home. Keep worship eligibility separate from ordinary access. When several people are eligible for a single offer, prefer the one least recently offered a visit, with stable person ID for ties. Count an offer even when declined for this rotation only. This proposed change needs a separate comparison with the current first-eligible selection.

1. Offer a trip only when the person is free to consider it and a route and a place are available. Food, health, rest, conversation and existing work still compete. A person may choose none. Never replace a lost prayer with an automatic visit.
2. Require an actual choice, arrival and completed stay. A blocked approach, a meal interruption or walking past the stones contributes nothing. A later trip needs a fresh choice. Count one public completion per visit regardless of how many people look at it.
3. After a return, let the visitor judge whether cover would help from their own experience. Someone might remember turning back in rain or want shade while keeping a friend company. Only an explicit public request can advance a plan. No one speaks because a counter filled up.

### An offering can mean different things

**Paper example.** Imagine an optional ending to Alder's visit 1899 at tick 320. Alder can spend that moment clearing leaves, leave a flower or simply go home. In the flower variant only, assume Alder already owns one spare, nonfood flower **801** and offers it in thanks for the shower Briar described. Fern might see a kindness to the next visitor. Gale might still credit a cloud for the shower. Nothing has to settle the question.

- Ask once during the chosen visit. No separate errand, deduction from communal stores or standing order. If no real spare exists, the material choice is unavailable. Keep the current decorative flowers untouched.
- On voluntary placement at completion, one transfer **90101** moves the flower from Alder to the site. An interrupted trip leaves it with Alder. A repeated transfer cannot create another. Show it until tick **500** exclusive, then account for one wilted flower. No resale or pickup. These are proposed quantities and test IDs. The current game supplies no such transfer.
- Witnesses may remember the act. A later visitor who sees a flower can know only that it is there unless told more. A shower afterward can encourage repetition or skepticism. A dry day can make Alder reconsider. No automatic agreement, divine acknowledgment or penalty follows either outcome.

## How much support is enough

At review tick **T**, use only distinct public records for this exact site and plan in **(T − 360, T]**. Use completed simulation ticks. The following numbers are proposals.

| Requirement | Why |
|---|---|
| Two different people each completed at least two visits at least **96 ticks apart**, then each asked for cover. | Four 24-tick intervals separate a return from a quick repeat. Both visits must precede that person's request and still be recent. |
| At least **three** distinct current supporters, including those two. | A neighbor can support cover or shade without praying. A builder has no automatic vote. In the recorded route, requiring a third regular visitor would never even allow consideration. |
| Preserve objections and changes of mind. | Use the latest public position per speaker, ordered by tick then event ID. An objection or withdrawal removes that person's support. Silence never adds a vote. A changed site, cost or footprint requires fresh consent. |

The [spacing check](evidence/results.md) finds both regulars could first meet the visit requirement at **200, 248, 296 or 344** for gaps of 48, 96, 144 or 192. I recommend **96** for a first trial. It costs one more observed return round than 48 while leaving time within six minutes to discuss the idea. The 360-tick window lets an early rush fade. These observations come from one route under today's chooser. They do not predict how many villages will build.

In the [worked proposal](B-G.md), support first qualifies at **384**. Without new visits Fern's older qualifying visit drops out at **560**. Fern's statement of support still counts, but only one person now meets the repeat-use test. A withdrawal at 396 in a separate branch closes the proposal sooner. Record one change of status, never a fresh prompt every tick. Recheck before new commitments. If support lapses, require fresh public backing and current evidence to reopen. Keep any existing work and its history.

## Public history and private meaning

| A player opens… | Suitable content | Boundary |
|---|---|---|
| Stone clearing | Named builders and chronology, completed visits by name and tick, visible items and publicly witnessed placements, explicit requests and objections, the current plan, verified progress or reason for a pause. | A visit can be quiet. No inferred prayer, private motive, village faith score, generic event ancestry or hidden task ranking. Keep the [existing history links](../../../../game/presentation/read_models/village_book.gd) scoped to the selected record. |
| One person's account | In the recorded Village Life view at 56, Briar 7 saw rain and was unsure. Alder 6 heard Briar's account. Fern 11 considered the keeper. Gale 12 saw a passing cloud. Person 39 had no account. | Open one perspective deliberately. Preserve firsthand versus retold information. If a reason is absent, say “Reason unknown.” Looking at a person never teaches another villager what that person knows. |
| The same place later | Briar's spoken objection can remain in the history even if the village finishes a roof. The newest position determines current support. | Construction does not rewrite anyone's memory. Only new experience or a report actually received can inform that person's next judgment. |

**Economy.** Attendance, a gift, a roof request and construction each give **zero** divine power, belief, devotion or gratitude credit. Only independently chosen worship could qualify under the [R1 proposal](../R1/README.md). An open canopy provides no household beds and cannot close the [R2 shelter prayer](../R2/README.md). Matthew's affordability target stays **180 advancing ticks at 1×** from empty while saving for Rain, including a village with no believers or sacred site. No shrine or temple follows automatically.

## Reproduce the review

From the lane root with Python 3 and assertions enabled, run `python -B notes/parallel/belief/R3/check_shrine.py`. To verify the budget against the full [first-home fixture](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/first-home.json), append `--home PATH`. Without it the same arithmetic uses the printed inputs in the checker. Both modes compare with [the reviewed table](evidence/results.md).

The checker reads the [single-Rain survey](../../../1e-2/audit-evidence/village/logs/village-rain.log.gz), the repeat survey and the [legacy construction record](../../../1e-2/audit-evidence/candidate/d1-port/sacred_focus.log) at game pin `7156d5c8ac0216bc169156a94a5b321b247c61db`. It measures archived completions and positions, then tests supplied examples. It cannot evaluate future choices, prove a route safe, verify persistence or establish how the design feels to play.
