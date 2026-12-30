# R4 · A temple worth building

[Construction, art and worker examples](B-G-V.md) · [Balance results](evidence/results.md) · [Reproduce the checks](check_temple.py)

> “I came to sing with Fern. By the time I got to the stones, Fern was gone.”
>
> — Iris, in the proposed story

**Recommend a six-person timber hall across from Stone clearing.** Someone can lead a prayer, someone else can bear witness, and a neighbor can keep walking to the cairn alone. What the village gains is a chance to be together and to remember an occasion in public. Everyone can still pray outside. There is no build button for the player.

The proposed hall costs **12 timber and eight units of site work**, as much as two starter homes. That is a substantial choice even for a village that wants it. Everything after the archived history is a proposal for review. The numbers have been checked on paper. No production rules changed.

## Three villages, the same timber

Each example starts with 12 loose timber, eight potential units of site labor, the same recent visits and the same proposed building. Assume a future site review succeeds. Volunteers, hauling and maintenance are separate requirements. The [public record](B-G-V.md) gives each speaker a reason.

| Village | What actually changes the outcome | What the player sees |
|---|---|---|
| **Thriving** | Six supporters and one objection. Meals and homes are secure. Volunteers carry six loads and finish eight units of work. The hall opens with **no spare wood**. | “The hall is open. Fern has invited the village to sing. The path to the stones is open too.” |
| **Hungry** | The same six back it. A food shortage takes priority. After food is secured, one household still needs shelter. A home uses six timber and four work, leaving **6 and 4**. | “The crew is helping with food.” Then “A family has a home. The hall still needs six more timber and four more work.” |
| **Divided** | Six support it and four object. Food, wood and willing hands are available. A narrow majority cannot commit the common store. The proposed gathering is postponed. **All 12 timber remain free.** | “Six want a hall. Four want to wait. Fern and Iris can still visit the stones.” |

These are matched examples, independent of the [starter household](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/first-home.json). In that original budget the two marked trees supply exactly enough for one home. The control tree stays standing. Nothing at the sacred site supplies a bed or answers the [household's prayer](../R2/README.md).

## When the village considers a temple

**Starting point.** The [R3 records](../R3/README.md) include 71 completed returns by two people in half an hour. There are no public requests for a temple in that archive. Even an approved little roof would settle only the question of cover. Keep the cairn, its original builders and any existing roof. Use a separate plot and quote for gathering together. A plan for the hall needs its own consent whether the smaller roof exists or is still under discussion.

**Proposed first trial.** Residents can publicly invite others to worship on a particular occasion, then visit in turn. Nobody needs a temple for the first two occasions. At a fresh discussion, check the following.

1. **Sustained use.** In the last 720 advancing ticks, require two distinct, publicly announced occasions with at least three different people each. At least 180 ticks must separate the last completion of the first from the first completion of the second. Count only actual returns that participants chose to acknowledge publicly as part of that occasion. Never infer worship from a visit. The occasions are named before the visits, so a burst cannot be sliced into convenient groups afterward.
2. **A reason to build.** At least two people present on both occasions must ask for a place to meet together. Require at least six current supporters in total, one per proposed place. A practical supporter can be a skeptic. Require at least twice as many supporters as declared opponents. At six to three a proposal can proceed. At six to four it waits. Silence has no weight.
3. **Current agreement.** Count the latest public position per person after the second occasion, ordered by completed tick then event ID. Evidence windows exclude the lower endpoint and include the review tick. Withdrawals, replacements and expiry can change the result. A different plot or price needs fresh consent. An objection getting old cannot itself call a meeting or start work.
4. **Real ability to build.** Food, essential shelter, safe access, available timber and people willing to take the work all matter. The proposal creates no stock, claims, jobs, devotion or construction. Only a later authorized B process can commit a project. A material shortage, unsafe route or unmet urgent need pauses new commitments. Record what happened to existing cargo and work.

### The meal break that changed the rule

The [trial schedule](evidence/results.md) starts at tick 840. Fourteen successful delivery and work receipts at 24 ticks each put inspection at 1176. A single missed opportunity puts it at **1200**, exactly when the earliest use record leaves the 720-tick window. Requiring the village to demonstrate that original need again at every step would penalize a worker for stopping to eat.

**Keep the founding evidence with the accepted plan.** Before acceptance it can expire. During work, recheck current backing, safety, household needs, remaining supply and the next person's choice. In the example, without renewed backing the first endorsement expires at 1500 and only five remain. Stop new work if the count fails. Keep installed progress, permit a fresh decision and never finish a paused frame by timeout. Completion settles the construction vote. Later dissent remains part of the story.

## What worship is worth

A volunteer may invite a group of up to six, including the host. Each invitation names one shared prayer time. Space those times at least **360 advancing ticks apart across the settlement**. Even a declined invitation uses its time. A second hall, reopening or restoring a view cannot reset the interval. No queued ceremonies after a closure. Those actually present may listen, pray, leave or stay silent. Only freely completed prayers at that common moment belong to the group. A late arrival can still pray independently. A firsthand account belongs to a participant. A neighbor repeating it must identify it as a report. The invitation, architecture and attendance earn zero points.

Keep [R1's proposed mixed recovery](../R1/README.md). Each distinct living devotee who freely completes a prayer contributes two points per tick for the next 180 ticks, capped globally at three people. A repeat refreshes one person's window. A simultaneous outdoor prayer competes for the same cap. [R2 gratitude](../R2/README.md) remains separate. Count no new benefit for a gift or a second telling.

| Voluntary prayers completed together just before saving from zero | First unit at 1× | Rain at 1× |
|---|---:|---:|
| None, including an empty or abandoned hall | 90 s | **180 s** |
| One | 60 s | 120 s |
| Two | 45 s | 90 s |
| Three to six | 36 s | **72 s** |

These are best-timed examples with no other income or spending. Later prayer can help less. The approved **three-minute Rain** target is about affordability. Target legality and cooldown still apply. The building never changes cost, capacity, range, base recovery or recognition.

**Why six minutes between invitations?** With three simultaneous prayers each time, intervals of 180, 360 and 540 ticks contribute at most six, three and two gross points per tick on average over complete cycles. The middle setting leaves a full 180-tick gap between waves of group contributions. Ordinary worship can still fill that time. At the five-unit cap excess is lost. Even below cap, a single group adds only 756 held points after 360 ticks compared with saving alone, because the faster base ends sooner. That is 2.1 units. The same three prayers outside are worth exactly as much.

## When people stop tending the hall

Measure age from opening or the last completed service. Keep the historical identity of the building and the stones in every condition. An actual hazard closes the unsafe area immediately.

| Age in advancing ticks | Use and consequence |
|---|---|
| 0–899 | Open. No worker or prayer is guaranteed. |
| 900–1259 | Service due. Suspend hosted gatherings. Safe individual visits may continue. The proposed service takes one replacement timber and one work unit. |
| 1260–1799 | Closed to visitors. Keep a safe route to the cairn. The same service can still reopen the hall. |
| 1800 onward | Abandoned. Keep the standing frame, history and named objections. Reopening needs renewed public backing, a safe inspection and two timber plus two work. No automatic demolition, refund or loss of faith. |

At 1×, service every 15 minutes costs **four timber and four work through one hour** including the service due at the hour. Ten-minute and twenty-minute intervals would cost six and three of each. Try the middle interval so upkeep competes with one home's labor over an hour. It is a real cost. With no new wood the thriving village gets at most three early invitations before hosting stops. No one is compelled to maintain a building they have stopped using.

Each replacement retires an equal amount of worn timber as a documented loss. Service resets age only after actual completion. Reopening grants no power or fresh invitation clock. If the building is left behind, its story can still be told and the player can still afford Rain.

## Reproduce and review

From the lane root run `python -B notes/parallel/belief/R4/check_temple.py` with Python 3.10+ and assertions. Append `--home PATH` for the [exact shared fixture](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/first-home.json). The default uses the R3 excerpt. Both compare against [the reviewed results](evidence/results.md). The [layout check](layout.py) reads pinned inputs from game revision `7156d5c8ac0216bc169156a94a5b321b247c61db` and the R3 archives. No network, engine or random choices are involved.

The [master design](https://github.com/mplepera-ai/EOD/blob/c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3/docs/design/Echoes_of_Divinity_Master_Game_Design_Document.docx) distinguishes personal devotion, sacred places and local presence. This trial explores voluntary use and the costs of a shared place. Geographic miracle bonuses, actual pathfinding, save continuity, human comprehension and whether the hall feels worth two homes remain untested.
