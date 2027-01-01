# R2 · Prayer checks

[Worked stories](../README.md) · [Standalone calculation](../check_prayers.py)

Synthetic alternatives. Times are simulation ticks. Each starts with room for a credit, a fresh repetition history and no lockout. Points are provisional gratitude only, separate from the cost and base recovery. 360 points make one reserve unit.

| Case | Asked | Relief or expiry | Example result | Cause class | Stated reading | Cost | Points |
|---|---:|---:|---|---|---|---:|---:|
| C1 | 18 | 20 | row lifts | assisted | direct thanks | 2 | 90 at 22 |
| C2 | 18 | 37 | row still dry | unmet at expiry | silent | 0 | 0 |
| C3 | 18 | 34 | delivered water | independent | credits carrier | 0 | 0 |
| I1 | 3 | 10 | steadier | assisted | unsure | 2 | 0 |
| I2 | 3 | 63 | urgency persists | unmet at expiry | silent | 0 | 0 |
| I3 | 3 | 36 | ordinary care | independent | direct thanks | 0 | 0 |
| H1 | 240 | 288 | place assigned | assisted | direct thanks | 1 | 90 at 290 |
| H2 | 240 | 336 | load blocked | unmet at expiry | silent | 0 | 0 |
| H3 | 240 | 312 | detour then occupancy | independent | credits crew | 0 | 0 |

## Boundary checks

| Challenge | Expected and observed |
|---|---|
| Three needs × three branches | Only C1 and H1 qualify in separate fresh histories. |
| Carrier delivers before same-tick Rain | Two units spent on Rain. No gratitude credit for the row. |
| Partial, late or unproven relief | No credit for a stone alone, occupancy at expiry or an unknown cause. |
| Attribution and timing | Public direct thanks through relief +24 qualifies. Private belief or hearsay does not. |
| Someone else's evidence | Two partial accounts cannot be combined into one direct witness. |
| Duplicate, shared outcome or shared cast | One receipt even with reversed input and different request labels. |
| R1 repeat and global limits | Same power gives 90, 45, 0 and 90 after a 300-tick gap. A second power inside 60 gives zero. |
| 3,600 feedback events | One request until a real clearance and fresh onset. Retries and expired timers cannot rearm it. |
| Hidden cause and another person's belief changed | Fern receives the same allowed cue and her own memory in both examples. |

The archived Drought log records water event 263 for three beds, and one delivery when Rain occurs at tick 34. Only the inherited water facts are historical. Actors' proposed prayers, causal links and readings are supplied examples. These checks cannot establish NPC behavior, save continuity or player comprehension.
