# Village Life · Handoff to independent review

[Draft #15](https://github.com/mplepera-ai/EOD/pull/15) at `76e07b073d5c47e57dbcc759085ce8253df879a3` on `gameplay/1e1b-village-life` is open against #14 at `e9fa6552f42b059f3483ce630908e9f852abb69b`. The delivery reports game tree `7ebca052deb3835f34657608954c08f0b967d248`. [Assignment](Codex_1E_1b_Village_Life.md) · [Play guide](https://github.com/mplepera-ai/EOD/blob/76e07b073d5c47e57dbcc759085ce8253df879a3/notes/1e-1b/PLAY.md) · [Verification record](https://github.com/mplepera-ai/EOD/blob/76e07b073d5c47e57dbcc759085ce8253df879a3/notes/1e-1b/verification.md).

## Independent audit disposition

**Ready for owner play and read-only [1E.2](Codex_1E_2_Village_Why.md).** Claude's 28 December 2026 audit of `76e07b073d5c47e57dbcc759085ce8253df879a3` found no blocking defect. Keep #15 open as a draft. This disposition does not approve integration or certify device performance.

- The independent auditor reported 258 Village Life checks, 1,367 focused regressions and 5,179 historical gameplay checks passing. The one launcher failure belongs to the separate benchmark configuration. All 26 writer and reader comparisons plus continuations matched. Fresh Linux tests, an idle-host 294 ms maximum draw gap and a loaded-host 1.02 s gap do not establish Windows or phone performance.
- The auditor tested adjacent writes. Quiet last saved at 2123 and first refused at 2124 (35 minutes 24 seconds at 1×). West Ridge Rain at 20 last saved at 2063 and first refused at 2064 (34 minutes 24 seconds). The old 2160 value was a sampled refusal only. The previous generations and live session survived. Keep history growth and long-session recovery on the 1E.3 agenda.
- [DailyLife.offer](https://github.com/mplepera-ai/EOD/blob/76e07b073d5c47e57dbcc759085ce8253df879a3/game/simulation/humans/daily_life.gd#L17-L83) ranks household opportunities before the individual decision and resets current denials. The audit found no quiet-route choice between two non-idle actions. 1E.2 may explain the recorded offer, action and effect. It cannot reconstruct why someone outranked someone else.
- Opening activity improved. On the quiet route roughly 35% of villager time was travel and 16% was conversation. The audit counted the arrival second as travel. Use consistent counting when comparing future revisions.

### Design follow-up for owner play

Watch the first five minutes with no intervention at 1×. Follow one table setter and one water carrier. Note whether they look rushed, how often groups depart together, and whether visits look like the same conversation repeating. Test the second run with rain. Keep judgments of enjoyment separate from automated activity totals.

For a separate gameplay decision, prioritize distance-aware travel and staggered departures, then genuine competing offers where resources permit and a wider pool of locally reachable partners. Measure material results and need satisfaction separately from time spent travelling. Preserve service fairness and the 42/43 starvation regression. Avoid changing simulation behavior inside an inspection feature.

Retain two visual reproductions for a separate geometry correction. With stone 66 moved to (−1260, −40) cm at tick 2, check the carrier paths at 26–30 and 40–41. Check villager 6's table corner at tick 4 and extend path tests to the tabletop. Any change to timing, eligibility, movement or allocation requires rechecking historical explanations and save compatibility.

The findings above summarize the owner's supplied independent report. The following sections preserve the original pre-audit handoff and its narrower evidence scope.

## Chief review of the submitted records

I checked the GitHub head and base, inspected the inspection code and reviewed the reported results. In the archived [silence writer](https://github.com/mplepera-ai/EOD/blob/76e07b073d5c47e57dbcc759085ce8253df879a3/notes/1e-1b/evidence/logs/silence-write.log) and [reader](https://github.com/mplepera-ai/EOD/blob/76e07b073d5c47e57dbcc759085ce8253df879a3/notes/1e-1b/evidence/logs/silence-read.log), and the [rain writer](https://github.com/mplepera-ai/EOD/blob/76e07b073d5c47e57dbcc759085ce8253df879a3/notes/1e-1b/evidence/logs/rain-write.log) and [reader](https://github.com/mplepera-ai/EOD/blob/76e07b073d5c47e57dbcc759085ce8253df879a3/notes/1e-1b/evidence/logs/rain-read.log), I compared the complete HASH and CONTINUE lines. Both sets matched at 0, 2, 5, 7, 20, 24, 28, 33, 56, 108, 300, 600 and 1800. All four logs have their completion markers and exit zero. These are checks on the submitted evidence. Fresh execution, independent audit and owner play of Village Life remain open.

- Opening participation improved markedly. In silence 2,423 of 2,976 engaged person-seconds were travel or conversation, about 81%. That is a reason to watch how purposeful those trips feel. Leave the 60% tuning goal flexible. The half-hour quiet average was 59.64%.
- [Silence](https://github.com/mplepera-ai/EOD/blob/76e07b073d5c47e57dbcc759085ce8253df879a3/notes/1e-1b/evidence/logs/silence-limit.log) and [Rain](https://github.com/mplepera-ai/EOD/blob/76e07b073d5c47e57dbcc759085ce8253df879a3/notes/1e-1b/evidence/logs/rain-limit.log) were below 16 MiB decoded at 2040 and refused a save at 2160. That initial sample left the exact first refusal open. The subsequent audit above resolves it.
- The live desktop trace reported a 4.66 s maximum draw gap. The comparison video used injected time. Review responsiveness in actual play separately. No phone conclusions.
- The next design opportunity is a concrete story. A villager can set a place that helps someone else eat. A witness can remain unsure while the listener considers a keeper possible. Make both stories discoverable directly from the island. Avoid more persisted history in 1E.2. Resolve the save horizon before promising long-running Resume in 1E.3.

## Dispatch to Claude

```text
Independently audit mplepera-ai/EOD draft #15 at 76e07b073d5c47e57dbcc759085ce8253df879a3.
Fetch origin. Read and execute notes/1e-1b/Claude_Audit.md at that pin, including the reproduction plan. Use disposable checkouts and isolated user data. Review only. No branch, PR, fixture or gameplay changes.
Read this handoff after planning your independent probes. Test whether the village still appears purposeful with cards closed, distinguish travel from service and ordinary visits from real reports, and verify table-setting consumption and the longer-run behavior of villagers 42/43. Measure the last successful save and first refusal on quiet and Rain routes using a size scan plus actual adjacent writes. Verify backup bytes, fresh-process recovery and continuation. Distinguish genuine frame gaps from the offline comparison video.
Report exact pins, fresh versus inherited evidence, reproducible defects, the seven gates, and whether any problem requires a correction before a read-only 1E.2 build. Keep owner play separate. No merge, hardware run, optimization or 1E.2 implementation.
```

[Full independent assignment](https://github.com/mplepera-ai/EOD/blob/76e07b073d5c47e57dbcc759085ce8253df879a3/notes/1e-1b/Claude_Audit.md) · [Next proposed Codex assignment](Codex_1E_2_Village_Why.md)
