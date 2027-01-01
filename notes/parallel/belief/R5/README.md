# R5 · When the player runs out of power

[All five checkpoints](evidence/results.md) · [Exploit tests and proposed implementation](review.md) · [Checks](check_economy.py)

**Recommend the mixed reserve for a limited playtest, with gratitude kept in the story.** Keep five starting units, existing prices and cooldowns. Give every player a way back to Rain within **180 advancing ticks at 1×** while saving. Let freely chosen worship shorten that wait. A villager can sincerely thank the keeper, disagree about a shower or object to a temple without needing a price attached to that opinion.

The most consequential choice appears when the first unit comes back. After 90 seconds without worship, a player can spend it on a Sign or save another 90 seconds for Rain. In a one-hour pressure test, always trying both yielded **40 Signs and no Rain**. Saving for Rain instead funded **20 Rains**. Show that tradeoff before the player spends.

> **Rain in 90 seconds if you save.**
>
> A Sign now moves the estimate to 180 seconds. More worship may shorten the wait.

This example begins at one whole unit, with no recent prayers. Show a separate reason if a target is invalid or a cooldown remains. Keep the decision with the player. Never reserve the next two units or stop a legal cast on the player's behalf.

## The three candidates

One unit is 360 integer points. At each advancing tick, accrue, clamp at 1,800 and discard excess, then consider the bid. Only committed casts spend. A prayer completed at tick *p* can contribute starting at *p + 1*. The examples use a single god and settlement. All three candidates replace current inflow. None is active in the game.

| Trial | Rules | What the player gains and gives up |
|---|---|---|
| **Mixed · recommended** | Four points per tick to two units, then one. Limit the fast part to the remaining gap. Add two per distinct active devotee up to three. | Recovers to two quickly, then rewards saving or sustained worship. One person can refresh a window but cannot stack copies. |
| Flat | Four points per tick to the five-unit cap. No worship income. | A dependable fallback that needs no religious evidence. Saving from empty fills the reserve at 450 ticks. Personal worship cannot affect the pace. |
| Pulse | Four points per tick up to two units. One full unit for the first qualifying prayer after a global 120-tick lockout. A payment lost at cap still uses that opportunity. | A visible jump. Two units are the unaided ceiling from empty. Above two, already held funds remain available. A crowd praying together earns one pulse. Spacing the same prayers can triple the number of pulses. |

**What changed since [R1](../R1/README.md).** Passive at three points took 240 ticks to Rain. The original prayer floor at two points took 360. Both miss Matthew's three-minute limit. These alternatives raise the floor to four and align prayer credit to the next tick. Mixed keeps the R1 rates. I recommend withholding the proposed [R2](../R2/README.md) spendable gratitude bonus after testing repeated and overlapping claims. The [existing game](../../../../game/simulation/humans/sacred_focus.gd) has a different lifetime limit of three awards. It can stay at zero indefinitely.

### What counts as worship

- Require a completed, independently chosen devotional act by a living person with the relevant devotion. Check that person's own eligibility. A private opinion never appears on the public site page.
- In Mixed, count the latest qualifying completion per person from ticks *t − 180* through *t − 1*. Drop people who no longer qualify. Apply one cap across every site and outdoor act for this god. A prayer at 720 contributes through 900 and expires before 901.
- A request for help, a cast, a report, spontaneous thanks, a gift, a vote and ordinary attendance each add **zero**. Keep them meaningful to the people involved. A later independent decision to pray may count. The same act cannot be relabeled on the next tick.
- Keep the [R3 cairn](../R3/README.md) and [R4 hall](../R4/README.md) optional. A hosted occasion gives people a time and place to meet. Count each actual prayer once. Preserve the proposed 360-tick invitation spacing across the settlement. No credit for an empty room or a missed invitation.

## One hour under pressure

These are **purchasing-power tests**. Except where identified, they start empty, try Rain every advancing tick and assume a valid target. The figures measure what the reserve can fund. Real fields can saturate and a drought can end. No weather, decisions or devotion were generated. The [full tables](evidence/results.md) compare all 13 histories under each rule.

| Mixed history | 1 min | 5 min | 15 min | 30 min | 60 min |
|---|---:|---:|---:|---:|---:|
| All doubters | 0 | 1 | 5 | 10 | **20** |
| Food first, then one occasional worshipper | 0 | 1 | 5 | 12 | **25** |
| Sacred site lost | 0 | 3 | 9 | 14 | **24** |
| Maintained hall with three prayers per occasion | 0 | 3 | 9 | 17 | **35** |
| Three continuously active devotees | 0 | 4 | 12 | 25 | **50** |

**The balance risk is the ceiling.** With three continuously active devotees the wait from empty falls to 72 ticks. That buys 2.5 times as many Rains as the skeptical case. Six praying together buy no more. Keep the current cap for a controlled comparison, and check whether players can afford to ignore the costs of miracles at the high end. These sustained histories assume unusually reliable voluntary participation.

**Why Mixed over Pulse.** In Hall and Stagger the same three people each pray ten times. Pulse funds 25 versus 35 Rains solely from changing the timing. Mixed funds 35 versus 34. At the cutoff Stagger holds 600 points and its last prayer has 60 ticks left, worth another 120 gross points. An individual praying every 120 ticks can sustain 35 Rains in Pulse, compared with 30 in Mixed. Pulse makes splitting the group especially valuable.

**Where Mixed still rewards timing.** With the three-person cap, six people praying together ten times fund 35 Rains. Spread the same 60 acts evenly, and they fund 49. Keeping worship voluntary and denying the player a way to schedule or split the group matters. A two-person cap lowers the peak to 40 but also makes staggering three people better than meeting together, 34 versus 30. Test three first and watch for reliable ways to steer the timing.

**Why Mixed over Flat.** Both preserve unaided recovery. With no worship, Mixed fills from zero at tick 1260. Flat fills at 450. Flat pays no attention to a thriving village or a lost place. It remains the simpler control if the game cannot yet prove an independent act of worship.

## People and inputs behind the tables

All times below are advancing simulation ticks. Zero means the boundary immediately before the first measured tick. Opening at zero represents a depleted reserve, never a change to the new game's five units.

| History | Fixed inputs and consequences |
|---|---|
| Quiet / Save | No casts and no worship. Quiet begins full, Save empty. At cap the player can watch the village without losing held power or banking overflow. |
| Cheap | Start full. Try a valid Sign every tick. Also check Move, Growth and a rotating sequence against synthetic legal targets. One unit spent cannot create a replacement through its own spectacle. |
| Doubters / Split | No worship. Doubters tries Rain. Split tries Rain on odd ticks and Sign on even ticks. A refusal spends nothing. The early Sign is what postpones Rain. |
| Reports | Start full. Rain at 20 helps Fern's row in the supplied R2 example. Fern gives thanks. Another person can favor a cloud or know nothing. The physical outcome stands, private views stay separate and no testimony changes the balance. A qualifying thank-you at 21 would have paid 90 points at 22 in R2. |
| Shortage | Essential work and meals come first. No worship through the first 900 accruals. Fern then chooses outdoor worship at 900 and every 240 ticks. No hall is required. The shortage itself earns nothing. In the separate starter budget a home uses all six timber. |
| Lost site | Same first three occasions as Hall. The site becomes unavailable at 780. Preserve real prayers already completed. No new gathering occurs. People can still pray elsewhere. One such act at 960 would raise the hour total from 24 to 25 in this case. |
| Too late | Use R2's crop plea at 18, deadline 37. Try Rain through 36 starting empty. The request expires once. Later affordability cannot reverse the loss or pay for an answer. The player keeps the reserve for another decision. |
| Full | Start full with continuous worship as in Ceiling. Six valid Sign attempts at 301, 305, 309, 313, 317 and 321 fund only five. Earlier overflow stays discarded. Active prayers continue only for their remaining duration. |
| Hall / Stagger | A supplied, inspected hall hosts three distinct participants at 0, 360, …, 3240. Assume maintenance is funded separately. Stagger rotates the same people outdoors every 120 ticks, starting at 0. |
| Ceiling | Three people each freely pray every 180 ticks from 0. This deliberately tests the highest sustained income without inventing extra gatherings at the hall. |

**Limits.** The R2–R4 stories supply the reasons and examples. The budget takes the listed choices as inputs. Agreement with a table cannot establish that people in the real village would make those choices. The [review brief](review.md) specifies what to test before changing any rules.
