# EOD · Shared review after IV-01–04 and G5a

**30 December 2026 · Hold the merge.** Both corrections passed the independent targeted checks. The next action is one integration review on the required engine, not six new assignments. This note replaces the pins and correction status in the [original audit](../audit-2026-12-30/EOD-merge-review.md); that record is preserved. No game or planning branch was changed.

## Use the same snapshot

Each session should remain paused. Use the [read-only checker](EOD-check-pins.py) from the root of a full clone with the required objects available: `python /path/to/EOD-check-pins.py`. It checks origin, ancestry, tested game trees and the five fixture copies, not acceptance. Reconcile any discrepancy before continuing. The six tracks share one parent, not one implemented simulation.

| Role | Branch | Published revision |
|---|---|---|
| Base | `develop` | `7156d5c8ac0216bc169156a94a5b321b247c61db` |
| Planning only | `docs/1b-gameplay-prompts` | `1527d5742a5d2b94761619826c233612c98bac5c` |
| 1 · Foundation | `fix/1e2a-villager-explanations` | `340fc72723a1998ed83f7101782ff086976d102b` |
| 2 · Graphics | `prototype/visual-upgrade` | `b1e9c5fb647ae9b36b3e533a51a72889b45c1a01` |
| 3 · Villagers | `prototype/living-village-ai` | `6aac170f87b72d141ebd61ed99a39e4f45848502` |
| 4 · Construction | `prototype/resources-construction` | `adecbcff1a30cb2ae6173cb767bed275b6385053` |
| 5 · Economy (design only) | `design/divine-economy` | `d42823504fb9f0737d4942b4e7d57dc3818b40cd` |
| 6 · Miracles | `prototype/divine-powers` | `e1e153f2490752aff02026a1befeeaa60ff80b59` |
| Main (unchanged) | `main` | `c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3` |

Only Foundation and Graphics moved. Foundation tested source `f7600d3dd3d25ce100b10fa9632949a0543f7e28` has game tree `fd10bb8486f052cfbd3868e63f1f4c4b68dea23f`. Graphics tested source `1d7590e78f6c741045ac554a90b42e0bb97c3a5c` has game tree `2bdcc71a94c0833950ee19162123c64d1aa068ba`. Each published game tree matches its tested source. The [working agreement](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/contracts.md), [first-home contract](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/first-home-contract.md) and [integration requirements](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/integration.md) remain pinned. Fixture SHA-256: `f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff`.

## Independent results

A detached local merge of the six heads in session order had no conflicts and no tracked changes afterward. The combined repository tree was `955ffecf65e90bfac3361eb253880168be1ffb25` and the game tree was `30280eb2e8e5a1b90e79a47b48f539a3fba61aa7`. These are comparison fingerprints, not published commits. Only the Village Book changed outside the prototypes under game. All 2,109 entries across 24 delivery manifests matched at their respective source commits. All 12 scene launches completed. Fresh tests used Godot **4.8.stable.official.6b1d9928d headless** with separate profiles. This is not the acceptance engine.

- **Foundation [#19](https://github.com/mplepera-ai/EOD/pull/19):** The current defensive probe failed 58/109 checks before correction and 0/109 on both the corrected lane and the combined tree. The archived verification and 16 supplemental corruption controls passed. Fresh Quiet (5,464) and Rain (5,510) decision rows and event IDs matched the prior runs and archive byte for byte through tick 1,800. The [original full regression record](https://github.com/mplepera-ai/EOD/blob/340fc72723a1998ed83f7101782ff086976d102b/notes/1e-2a/README.md) predates the IV changes.
- **[G5a](https://github.com/mplepera-ai/EOD/blob/b1e9c5fb647ae9b36b3e533a51a72889b45c1a01/notes/parallel/graphics/G5a/README.md):** The [prior selection probe](../audit-2026-12-30/EOD-G5a-probe.gd) went from two failing sizes to none. The combined run passed 140,796 checks including 307 selection checks. At both render scales the cycle was 38 → 36 → 39 → 37 → 38. The published Vulkan logs and screenshots show four nearby on all 30 clicks; these are archived results, not a fresh native input run. The overlay counts the original tap group, not the recentered query in the old probe.
- **Villagers [#17](https://github.com/mplepera-ai/EOD/pull/17):** V2 choices, V3 custody, V4 day audit and V5a inspector passed. Normal and reversed V5 runs matched the archived history over 576,000 person-ticks each.
- **Construction [#18](https://github.com/mplepera-ai/EOD/pull/18):** 271 feedback checks, 230 receipts, 241 restores and 7,443 continuation ticks verified. The shed claimed three before the sixth log arrived and opened at tick 39. The withdrawn proposal remained closed. A fresh proposal with new evidence and consent is a separate first-home requirement, not part of B4a.
- **Economy:** R1–R5 calculations passed. Only the 180-tick Rain target is settled; the three-person cap remains a proposal. No runtime economy changes.
- **Miracles:** M2 replay passed with 235 boundaries and 4,501 continuation steps. Two M3 runs matched the archived trace, routes and exposure files. The replay driver requires explicit write/read arguments; the initial argument-free invocation did not run a test.

## One reviewer, then one merge decision

1. Keep #17, #18 and #19 in draft. Use a disposable full clone with **Godot 4.7.2.stable.official.ed1daf0bf**, assertions enabled, Mobile/Vulkan, a display and fresh profiles. Run each lane's checks on its pinned tree first, including the [Foundation independent assignment](https://github.com/mplepera-ai/EOD/blob/340fc72723a1998ed83f7101782ff086976d102b/notes/1e-2a/Claude_Audit.md), G5a rendered clicks, B5a touch and mouse input, V5a inspection and M1–M3 controls. Some lane scripts require their own exact game tree and will reject a combined checkout.
2. Rehearse on a separate integration branch from the exact base, preserving history, and compare the combined tree. On this host the inherited suite passed **5,177/5,179**. The failures were the engine pin and the known P1A3 check against the Android benchmark launcher. B4a and B5 each failed the version assertion only. B5a input needed a display. None of these results qualifies as an acceptance pass.
3. Run the full I3 suite on the combined candidate, including the historical gameplay configuration, 1,367 focused checks, 112 deterministic comparisons, 26 save/load pairs, D1/V1, the 30-minute desktop session, Fast and adjacent save-limit checks. Keep the documented launcher exception confined to the separate benchmark. Record seven review judgments, exact evidence and any omissions. Stop on drift or unexplained failures.
4. Return one review package for owner playtest and approval, with R5 assessed as design only. If accepted, use one history-preserving integration PR to `develop`, not separate merges of the same changes. Keep planning and `main` separate. Record the new common SHA and require all six sessions to acknowledge it before new work. The next joint goal is one autonomous home, not another parallel round.
