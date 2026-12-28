# Island playtest · Recognition and daily life

## Owner observations

The owner noticed villagers responding to divine intervention and considering the possibility of a caretaker of the valley. After a single miracle the villagers seemed unsure whether a divine presence or coincidence explained what happened. The owner also noticed that many villagers appeared to be doing nothing.

This is a paraphrase of two observations. The exact play build, miracle, time, device and whether the session was blind were not reported. These observations do not constitute phase acceptance.

## What to preserve

The uncertainty came through in play. The [interpretation rules](https://github.com/mplepera-ai/EOD/blob/e9fa6552f42b059f3483ce630908e9f852abb69b/game/simulation/humans/local_readings.gd#L51-L72) allow an ordinary explanation, uncertainty and, when the evidence supports it, a possible keeper. A villager can see a change and still be unsure about its cause. Keep that distinction in the inspection history. A single miracle is one observation here, not a universal threshold.

## What I measured separately

I ran a headless probe against a reconstructed Touch and Discovery project using Godot 4.8.stable.official.6b1d9928d. PR #14 at `e9fa6552f42b059f3483ce630908e9f852abb69b` has the same game files as the prior reviewed port. These are controlled examples, not a replay of the owner's session. I sampled every simulated second for the first 120 seconds at 1×. The two scenarios differed by one Rain cast on West Ridge at tick 20. I compared horizontal scene positions to the previous sample with a 0.01 world-unit tolerance and computed the inspection activity label separately.

| Measure out of 40 villagers | Rain | No intervention |
|---|---:|---:|
| No sampled change in horizontal position | 23 | 25 |
| Of those, showed a conversation on the card | 10 | 10 |
| Of those stationary villagers, only home or idle labels | 12 | 14 |
| Average number labelled At home · idle per sample | 26.71 | 27.62 |
| Eligible for the household meal and rest routine | 12 | 12 |

At tick 20 all 40 cards returned “At home · idle” in both runs. Position samples do not capture gestures, thoughts or movement between samples. Activity labels describe a current task or recent event. They do not measure everything a person experienced. The original port already has [short conversation cues](https://github.com/mplepera-ai/EOD/blob/e9fa6552f42b059f3483ce630908e9f852abb69b/game/preview/stories_travel.gd) and a [restricted household routine](https://github.com/mplepera-ai/EOD/blob/e9fa6552f42b059f3483ce630908e9f852abb69b/game/simulation/humans/settlement_routine.gd#L26-L74). The lane restriction applies to meals and rest. Other work, stories and visits have their own eligibility rules.

[Scene probe](play-1e1/activity.gd) · [Summary script](play-1e1/summarize.py) · [Results](play-1e1/results.txt)

To reproduce, use a disposable profile, the candidate game and an absolute path to the probe. From a scratch copy of the probe directory run

```sh
godot --headless --path "$CANDIDATE/game" --script "$PWD/activity.gd" --quit-after 120 > activity.log 2>&1
grep -x ACTIVITY_OK activity.log
python3 summarize.py
```

## Recommendation for the next design review

1. Watch the village with cards closed. Check whether people turn toward a speaker, carry water, tend a plot or visibly rest when a corresponding action actually occurs. Compare the existing cues at the normal opening zoom. Respect reduced motion.
2. In 1E.2 show what a villager saw, what someone told them and what they inferred. When someone has no task, distinguish waiting for a place, a failed attempt and free time only when supported by their records.
3. Separately review how to give more households real work. Test staggered access to meals and rest, local chores and drought responses. Keep conversation and quiet time possible. Avoid random walking or invented tasks. A change to eligibility, schedules or resources affects simulation history and requires its own deterministic checks.
4. Repeat both scenarios. Track long inactive stretches per villager, participation across households and whether a player can identify activity without opening a card.

This record does not start development or authorize merging. Use the reviewed port on PR #14 as the reference for future work. The old #10 prototype is superseded.
