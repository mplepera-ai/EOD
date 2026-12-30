# V4 · Forty villagers, six full days

[Watch 32 seconds at West Ridge](days.mp4) · [Quiet timeline](quiet.svg) · [Rain timeline](rain.svg) · [All 40 villagers](people.csv) · [Reproduction and handoff](../HANDOFF.md)

**Follow Briar and Alder.** At tick 246, Briar finishes setting an extra place. Alder finishes the walls at 250 and uses that place to eat. The meal completes at 261. At 267 the two head out to talk. Their first visit finishes at 278, with one shared task already in their history. Nobody gave up a meal to make that visit possible.

![Alder using the place prepared by Briar](meal.jpg)

## Play the schedule

Open `game/project.godot` in Godot 4.7.2. Select [people_demo.tscn](../../../../game/prototypes/eod_agents/people_demo.tscn) and press **F6**. The [Days button](entry.jpg) or **D** opens the inspector for the selected person. F5 still launches the benchmark.

- Choose one of four households. Click a villager on the map or in the list, or use **↑ / ↓**. The card shows their trade, second skill, household duty, current activity, reason and totals up to the current tick.
- Click or drag the activity strip. **← / →** step through activities. **Space** pauses or resumes. Change speed between 1×, 4× and 16×. **R** returns to the beginning. Day buttons change the date.
- Use **Find next visit** or **V** to step through this person’s meetings, wrapping to the first after the last. The visit count advances only after both participants finish. Select the partner to follow their day.
- Switch **Quiet / Rain** at the same tick with the same villager. Close with **D** or **Esc** to return to the paused village. The 1,800-tick projection always begins from the original roster, even when opened midway through the walking scene.

The clock uses 288 ticks per day. Each run covers six full days and 72 ticks of day seven. The [daily rows](calendar.csv) split time at day boundaries and credit completions to the interval that ended. The map and clock are an independent replay. A day’s activity strip shows the whole schedule. The card, site, deliveries and relationships show progress only up to the cursor.

## Three different first days

The three live in the same household. The numbers count elapsed ticks on Quiet. Travel includes loaded walks. Labor includes loading and work at the destination. Eating, resting, sleeping, visiting and waiting account for the remaining time.

| Villager | Day 1 | Travel | Labor | Visits |
|---|---|---:|---:|---:|
| Alder · worker | Sharpens tools, sleeps early for the evening watch, fells the second tree, carries water and puts up the walls. Meets Juniper and later Briar. | 106 | 38 | 2 |
| Briar · caregiver | Prepares three table places, airs two sets of bedding and mills grain. Meets Holly before the early sleep period and Alder after preparing the extra place. | 67 | 55 | 2 |
| Dara · hauler | Rests before meeting Elio. Carries water twice, moves linen and helps with harvesting and tools. The first load reaches the crops at 77. | 135 | 35 | 1 |

[Watch Dara at work](water.jpg) · [Dara and Elio](visit.jpg) · [Finished home projection](home.jpg) · [Rain on the small display](rain-small.jpg) · [A returning visitor](social-small.jpg) · [Cutoff](finish.jpg)

![All 40 first-day schedules on Quiet, grouped by household](quiet.svg)

## What changed decisions

The same starting Village Life roster supplies names, IDs, households, traits, needs, positions and walking pace. The [roster and task inputs](../../../../game/prototypes/eod_agents/day_yard.gd) add two skills, a named duty, a familiar neighbor and a small work area around each commons. These assignments are test inputs. The [planner](../../../../game/prototypes/eod_agents/day_run.gd) chooses from available requests as time advances.

- **Skills and duties.** For seven ticks most new chores give the lead and specialists first call. Water and the home sequence are open immediately. Completed water deliveries release tending jobs. When a prepared place is used, the schedule remembers who provided it. Each home has two ordinary seats per service and space for one prepared extra. Preparing again refreshes the available place. It cannot accumulate unlimited seats.
- **Cover.** A free worker may fill another person’s job. The ranking considers age of request, skill, duty, travel, time since work and recent repetition. Three neighbors rotate onto the late watch each day and sleep earlier. The plan allows short work already underway to finish, and limits the forecast overrun past a need threshold to one 12-tick cadence when accepting work.
- **Company.** [Visits](../../../../game/prototypes/eod_agents/day_visits.gd) require two willing, available people. The pair must have enough time for both approaches, any wait and the whole conversation before either needs food, rest or sleep. The planner uses sociability, prior help, familiar neighbors, previous visits, new encounters and time since the last opportunity. Consecutive meetings with the same person are excluded. A pair waits at least 96 ticks after finishing before meeting again. Relationships develop within the ten-person household and reset for each replay.
- **Care.** The existing daily rules supply the 12-tick drift, 1,000 hunger and 800 fatigue thresholds and relief amounts. Reservations use expected arrival and prior release, so a person can start walking as the previous guest finishes. Rest and food take precedence over work and company. A meal can split sleep at home. Full seats and travel still take time.

The [matched controls](controls.csv) reran each household from the same inputs while removing one influence at a time. Jobs matching the preferred trade rose from **337 to 757** on Quiet and **343 to 755** on Rain with skill preferences. Assignments completed by the named lead rose from **287 to 422** and **309 to 432** with duty preference. Removing only the effect of earned rapport changed the ordered meetings in **five of eight** household runs. The other three kept the same sequence.

## What the two replays show

| Observed over 1,800 ticks | Quiet | Rain |
|---|---:|---:|
| Distinct ordered work sequences across 240 complete person-days | 240 | 240 |
| Meals completed | 1,168 | 1,165 |
| Rests at mats, excluding sleep at home | 705 | 704 |
| People with sleep on all six complete days | 40 | 40 |
| Completed meetings, counted once per pair | 166 | 168 |
| Distinct partners per person | 4–8 | 4–8 |
| Visits crossing an essential threshold | 0 | 0 |
| Jobs finished / requested | 1,318 / 1,338 | 1,278 / 1,296 |
| Water delivered / requested | 152 / 153 | 110 / 111 |
| Longest completed water request | 33 ticks | 32 ticks |
| Home examples through six logs and four work units | 4 / 4 | 4 / 4 |
| Unsuccessful bids at contested work points | 350 | 337 |
| Time in travel, including loaded walks | 37.2% | 36.4% |
| Time loading or working at a station | 15.9% | 15.6% |
| Contiguous waits of at least 24 ticks | 29 | 26 |

All 40 people changed work categories, did at least one of their assigned duties and covered another villager. The 240-sequence check compares only ordered completed job types, ignoring names, partner IDs and timing. Each route passed separately. It does not imply that future schedules will always be unique.

### Work by preferred trade

Eight villagers per group. Each cell gives Quiet / Rain. Each row includes the work people performed outside their specialty. Time percentages are shares of the group’s 14,400 ticks.

| Trade | Finished jobs | Water loads | Home tasks | Travel | Labor |
|---|---:|---:|---:|---:|---:|
| Worker | 261 / 260 | 21 / 19 | 10 / 6 | 36.2 / 35.9% | 16.2 / 16.2% |
| Caregiver | 276 / 278 | 20 / 18 | 5 / 8 | 34.2 / 33.7% | 16.3 / 16.4% |
| Farmer | 279 / 262 | 28 / 19 | 5 / 4 | 37.8 / 36.8% | 18.4 / 17.6% |
| Hauler | 219 / 207 | 53 / 39 | 11 / 12 | 41.8 / 40.6% | 11.4 / 10.9% |
| Builder | 283 / 271 | 30 / 15 | 9 / 10 | 36.2 / 34.8% | 17.5 / 17.0% |

Haulers spend the largest share walking. Counting the carrying leg as station work would obscure that difference. [Role totals](roles.csv) include both participants in a visit, while [pair records](visits.csv) count each completed meeting once. [Per-person totals](people.csv) use `walk` for empty-handed travel and `carry` for loaded travel. The percentage combines both.

### Waiting, care and unfinished work

[Every long wait](waits.csv) includes the person, boundaries and cause breakdown. We used two maintenance intervals, 24 ticks, and joined adjacent stationary waits even when the reason changed. This includes waiting for replies and partners. Sleeping, service, walking and productive work are separate.

- On Quiet, Holly waited 35 ticks at 1,453–1,488. Nine were reserved for leads or specialists, 21 had no open task or mutual visit, three were lost to other workers and two protected time for care.
- On Rain, Maple waited 36 ticks at 732–768. Four went to the first-call period, 16 protected time for a meal or rest and 16 were off shift with too little time for another sleep.
- [Long service delays](access_delays.csv) measure the separate interval from need to relief. Reed’s longest meal delay on Rain took 39 ticks, including 14 waiting for a table, 15 walking, six resting and four eating. The longest completed rest delay was 36 ticks on Quiet. No optional visit took place during those pending needs.

The [cutoff list](unfinished.csv) has 20 Quiet requests and 18 Rain requests still open, including 18 and 15 in progress respectively. The last water request was posted at tick 1,798 on both routes. The assigned villager was walking at 1,800. Neither delivery received credit. At the cutoff 14 Quiet and 17 Rain villagers had at least one due need, the oldest dating to 1,788. The checks establish priority, not instantaneous access.

## Scope and evidence

[Household results](yards.csv) show separate measures of contention, place use and the water rounds supplied by rain. Synthetic rain covers 42 irrigation rounds between ticks 20 and 979. [Home milestones](homes.csv) use four isolated copies of the shared first-home example and fixed supplier responses after the assigned worker reaches the work point and performs service. The final stage name comes from the fixture. No live home, inventory, occupancy or shelter credit is created. The map uses straight walks between abstract work points. It does not test collision avoidance or routing through production buildings.

[Full traces](days.jsonl.gz) contain eight JSON lines, one per household and route. The `people` array includes intervals, reasons, pressures, service receipts and movement legs. Each leg is [phase, start, end, from, to] in ticks and local centimetres. The `orders` array records posting, lead, worker, source order, service and planned end. Only an end in 1–1,800 counts as complete. The `ties` rows give tick, two IDs, cause, joint visits and joint help. The `conflicts` rows give tick, losing worker, request, winning worker and losing score. IDs and times are scoped to the replay. A lost bid can be followed by another choice on the same tick.

[Replay log](replay.txt) · [Independent audit](audit.txt) · [Development findings](attempts.txt) · [Proof files](SHA256SUMS) · [Known inherited launcher failure](suite.txt)
