# Echoes of Divinity | Pre-integration completion review

**Recommendation — hold integration.** All 19 requested milestone deliveries are present. Three branches are ready for independent review within their prototype or design scope. B4 has a reproducible cancellation problem in an internal command path. Resolve it before extending that policy to B5. Production integration, a full human playtest, and device qualification are separate.

[Independent Claude assignment](Claude_G5_V5_B4_R5.md) · [Session 6 brief](06-miracles.md) · [Six-session schedule](README.md)

## Evidence boundary

| Session | Branch | Review head | Tested source or calculation |
|---|---|---|---|
| G | [prototype/visual-upgrade](https://github.com/mplepera-ai/EOD/blob/a6b572268b086b66fc91b65cf66ed0f44bd17e63/notes/parallel/graphics/HANDOFF.md) | `a6b572268b086b66fc91b65cf66ed0f44bd17e63` | `0794958f06a615293008110e5837a96c6fb299c3` |
| V | [prototype/living-village-ai](https://github.com/mplepera-ai/EOD/blob/5c7e46ba949e79049acea17599ab001ff9c2f716/notes/parallel/villagers/HANDOFF.md) | `5c7e46ba949e79049acea17599ab001ff9c2f716` | `19d94fece295d2b8470a777f132fb940a70c0191` |
| B | [prototype/resources-construction](https://github.com/mplepera-ai/EOD/blob/f4ff93549fee8f40b0959ac3173e25bae7d7870f/notes/parallel/building/HANDOFF.md) | `f4ff93549fee8f40b0959ac3173e25bae7d7870f` | `b040932f254cc71837b5727a2545d2b0f24652a3` |
| R | [design/divine-economy](https://github.com/mplepera-ai/EOD/blob/d42823504fb9f0737d4942b4e7d57dc3818b40cd/notes/parallel/belief/HANDOFF.md) | `d42823504fb9f0737d4942b4e7d57dc3818b40cd` | `a096ef1ab613e94ee4a60a845a3d7e40ac93c35c` |

Compared each with `develop` at `7156d5c8ac0216bc169156a94a5b321b247c61db`. All four descend from this base. The source-to-delivery comparisons contain no game edits. Rebuilt Git trees for the three prototype folders from downloaded files and matched the developer handoffs exactly.

| Folder under game/prototypes | Git tree |
|---|---|
| eod_visual | `6cc47cf869afa87732ce1f4f904d1ba383a8913d` |
| eod_agents | `e7fe2089859d96607767d289f1e23f2ec3442210` |
| eod_build | `7e74ee336460193df7dd84461250bb95e972b1e1` |

The original roadmap at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21` and all three copies of first-home.json have SHA-256 `f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff` for that fixture. The GitHub base comparison for G reaches the 300-file display cap. This review verifies the prototype subtree and checks selected evidence. The full repository diff still needs an uncapped Git comparison.

**Fresh work.** Reviewed source, claims, retained data and selected images. Used a disposable reconstructed game directory with all three separate prototype folders present, without production wiring. Used available `4.8.stable.official.6b1d9928d` headless for supplemental checks. Did not modify the version guards. This is not an exact engine reproduction. Used Python with assertions for archived evidence reconstruction and balance validation. The prototype folders match their original trees, but the surrounding game copy is not certified as a complete branch checkout. Archived renders and performance CSVs are the source for visual observations. No new graphical or device run, no formal independent acceptance and no changes to implementation branches.

The separate inherited benchmark-configuration attempt on the reconstructed 4.8 project reported the expected engine mismatch and timed out after 160 seconds (status 124) before a summary. I count neither that attempt nor the full production regression suite as passed. The independent audit must rerun both configurations on the pinned engine.

## Milestone findings

| ID | What I checked | Disposition |
|---|---|---|
| G1 | Both design alternatives and revision materials. Headless check 1,164. | Present. Retain the combined miniature and painted direction. |
| G2 | Ten actions and 501 samples each. 76,085 checks including grip and contact. Inspected porter and portrait captures. | Present. Link loads to committed receipts before production. |
| G3 | 24,955 checks, 2,065 frames in the scripted progression. Same first-home fixture. | Present. The art sequence predates the B4 supplier. |
| G4 | 26,114 checks. 1,393 of 6,280 wide selection samples have multiple candidates, up to four at tick 28. | Present. Test selection and cycling with the newer V5 trace on a small viewport. Ambiguity alone is not a failed tap. |
| G5 + revision | 7,486 sanctuary and 4,685 atelier checks. Compared separate temple and outdoor stones to R4. | Ready for visual review. No production adoption or GPU approval. |
| V1 | The pinned-engine assertion rejected 4.8 even though the process exited zero. Recomputed all five CSV reports from archived positions, trips and source logs. 1,108 records and 480 interval groups matched. | Archived results supported. Fresh 4.7.2 rerun pending. |
| V2 | 40 choices and 30,003 sensitivity inputs, both legacy 1,800-tick digests and social comparison. 766 quiet and 708 Rain proposed alternative pairs at the decision level. | Present. These alternatives are experiments. No retroactive claim of new production choices. |
| V3 | Crew and priority probes plus receipt reconstruction. Applied care vetoes protect 1,421 potentially displaced services. | Present. Responses are fixed examples. |
| V4 | Fresh day probe and reconstruction, 144,000 person-ticks across quiet and Rain. No visit crossed a need threshold or double-booked a service. | Present. Still a sandbox. |
| V5 | Replayed eight cases, normal and reversed incoming bids. Matching raw bytes. Reconstructed 576,000 person-ticks and six negative controls. Headless inspector passed. | Ready for independent review. Simulated supplier and interrupted work require a joint contract. |
| B1 | 427 checks. First delivery moved two pieces and left one loose, with two trees untouched. | Present. |
| B2 | 1,992 checks. Contention, rerouting, interruption and custody. | Present. Scripted examples. |
| B3 | 1,213 checks including cottage progression. | Present. Occupancy belongs to the construction system. |
| B4 | 5,654 checks. Rebuilt five histories and restart JSON byte for byte, 169 restores and 3,113 continuation ticks. Reconstructed materials and labor and reran the 40-boundary sweep. | **Hold for B-CANCEL-01.** All supplied checks passed, with an uncovered case below. |
| R1 | Reproduced the initial power calculations, 12 input blobs and 60 curves. | Present as design. |
| R2 | Nine stories and nine control groups, first relief and attribution limits. | Keep story acknowledgments separate from spendable credits. |
| R3 | Rebuilt archived shrine calculations with separate Village Life and Legacy Focus evidence. | Example proposals remain hypothetical. |
| R4 | Checked the separate hall plan, pricing, dissent and G anchor correspondence. | Proposal only. No actual hall has been constructed by B. |
| R5 | Reproduced Python evidence with the pinned home input and independently calculated bounded Mixed cases. | Ready for a design decision about an isolated Mixed versus Flat trial. No production economy. |

### Graphics tradeoff

The six headless suites total **140,489**. In the supplied revised images the lighter faces, prominent headwear, colored roofs and warm paths make the close and village views distinct. Keep the hall beside the exposed cairn. The rendered carrier is visual evidence only. The G4 study uses an older movement trace, not V5's Combined history.

Recomputed the conventional median of 240 archived intervals per view. Differences of hundredths from the published table reflect how the middle sample was chosen.

| 1280×720 software-rendered capture | Wide ms | Close ms |
|---|---:|---:|
| Previous | 58.69 | 37.40 |
| Revised | 60.93 | 44.28 |
| Revised at 75% world scale | 48.18 | 37.04 |

The revision costs more at full resolution. Offer 75% as a comparison for owner play. A device default remains undecided.

### People and materials

V1 reduces median moving speed from 3.00 m/s to 1.26 quiet and 1.25 Rain and peak departures from 16/15 to five. With old deadlines, 69 quiet and 71 Rain arrivals are late. Another 5 and 9 arrive exactly at expiry. New motion cannot be substituted without updated reservation timing.

V5 produced 9,342 meals, 5,641 mat rests, 3,079 sleep segments, 1,302 mutual visits and 24 completed crop calls. The 2,604 person-level visit entries include both parties. Longest assigned wait was 88 ticks. The two independent raw stress traces have SHA-256 `9768df7b0c3d877dc4ff514fbabe16858c3da947c1bcc910b0d96277b68ca42e`. Shortage correctly leaves four homes held after the frame. The stress test uses four copies of the exercise, not a shared island economy. One V5 work handoff carries five ticks of prior effort into seven remaining ticks. B4 pays whole installments. Decide how suspended effort is represented, and who commits it once.

B4's four suites total **9,286** checks. Six available logs lead to one home. Five available and one incoming lead to a three-log shed and three stored. Five histories account for 164 committed events. During the original 40-boundary cancellation sweep, 13 accepted, 20 refused during hauling and seven refused away from site. These are independent simulations. Detached same-engine packet restoration does not prove durable game saves.

### B-CANCEL-01 | Medium | Canceling an unreserved proposal stalls the worker policy

[Worker policy](https://github.com/mplepera-ai/EOD/blob/f4ff93549fee8f40b0959ac3173e25bae7d7870f/game/prototypes/eod_build/building_workers.gd#L13) and [transaction guard](https://github.com/mplepera-ai/EOD/blob/f4ff93549fee8f40b0959ac3173e25bae7d7870f/game/prototypes/eod_build/building_run.gd#L102). Reproduced on 4.8. Confirm independently on 4.7.2. This requires a command inserted between the fixed demonstration steps. No ordinary playback input or production-save loss was established.

1. Begin the six-log scenario. Execute the first policy command for the home, or the first three for the shed. Cancel the proposed project before reserve.
2. Cancellation succeeds. The proposal retains index −1 and is marked canceled. The worker checks the negative index first and requests reserve again. The transaction correctly refuses with `existing_site`.
3. The next policy call repeats the same rejected command at revision 2 for home 501 or revision 4 for shed 502. The fingerprint stays unchanged. A detached restored copy reproduces both results. Canceling after reservation allowed the other project to proceed in the control.
4. Require either a valid next action for another project or an explicit terminal hold. Preserve withdrawal, no resurrection, release, no duplicate work and exact inventory. Check both pre-reservation gaps, post-reservation controls, repeated input, restore and all existing boundaries. Also test the delayed supplier when its original destination has been withdrawn.

**Minimal probe.** Save outside the game tree as precancel.gd. Run from the B4 checkout with `godot --headless --path game --script /absolute/path/precancel.gd` under an empty user profile. Inspect output and assert expected progression independently.

```gdscript
extends SceneTree
const Crew = preload("res://prototypes/eod_build/building_workers.gd")
const Run = Crew.Run
func _initialize():
 var src = Run.Source.new()
 for site in [Run.Plans.HOME,Run.Plans.SHED]:
  var r = Crew.start(src,"six")
  for i in (1 if site==Run.Plans.HOME else 3):
   assert(r.step(Crew.order(r.view(),"six")).ok)
  assert(r.step(Run.command(r.view(),"cancel",site)).ok)
  var fresh = Crew.start(src,"six")
  assert(fresh.restore(r.snapshot(),r.fingerprint()))
  for probe in [r,fresh]:
   var f = probe.fingerprint()
   for i in 2:
    var req = Crew.order(probe.view(),"six")
    print("site ",site," ",req," -> ",probe.step(req)," unchanged=",probe.fingerprint()==f)
 quit()
```

### B4 correction experiment and handoff

In a disposable copy only, I inserted `if s.projects[site].cancelled: continue` inside `Crew.order` immediately before the negative-index check. I left the transaction guard intact. For each site I tested immediate and delayed supply, cancellation just before and just after reservation, and live and restored state. All eight pre-reservation paths on the submitted code stalled. The eight post-reservation controls succeeded. With the experimental change the other project completed in **16/16** runs, each withdrawn project used zero logs and each restored run matched its live counterpart. The four supplied B suites still passed all 9,286 checks on 4.8. The first draft of my extended probe assumed the second project always existed. The version below checks for its presence before measuring completion.

<details>
<summary>Extended comparison probe, run separately on each tree</summary>

```gdscript
extends SceneTree
const Crew = preload("res://prototypes/eod_build/building_workers.gd")
const Run = Crew.Run
func _initialize():
 var src = Run.Source.new()
 for scenario in ["six","late"]:
  for site in [Run.Plans.HOME,Run.Plans.SHED]:
   for more in [0,1]:
    var r = Crew.start(src,scenario)
    for i in ((1 if site==Run.Plans.HOME else 3)+more):
     assert(r.step(Crew.order(r.view(),scenario)).ok)
    assert(r.step(Run.command(r.view(),"cancel",site)).ok)
    var fresh = Crew.start(src,scenario)
    assert(fresh.restore(r.snapshot(),r.fingerprint()))
    for probe in [r,fresh]:
     for i in 250:
      var req = Crew.order(probe.view(),scenario)
      if req.is_empty(): break
      var out=probe.step(req)
      if not out.ok:
       print("REJECT ",req, " ",out)
       break
     var v = probe.view()
     print(scenario," site=",site," afterReserve=",more," t=",v.tick," next=",Crew.order(v,scenario)," yard=",v.yard.size()," stored=",v.stored.size()," incoming=",v.incoming.size()," used=",v.projects[site].used.size()," canceled=",v.projects[site].cancelled," other=",(v.projects.has(1003-site) and Crew.Tasks.complete(v.projects[1003-site])))
    assert(fresh.fingerprint()==r.fingerprint())
 print("DONE")
 quit()
```

Read the actual outcomes. On the proposed correction require 16 rows with other=true, canceled=true, used=0 and empty next, zero REJECT, zero errors and an explicit DONE. The final marker alone is insufficient.

</details>

**Copy to the existing Session 4 only after independent confirmation**

```text
EOD B4a. Resume prototype/resources-construction at f4ff93549fee8f40b0959ac3173e25bae7d7870f. Check for new work before editing. Reproduce B-CANCEL-01 in Godot 4.7.2, then make the worker skip withdrawn proposals before attempting to reserve. Keep the transaction rejection for explicit attempts to reserve them. Add permanent failing-before, passing-after tests with both sites, both supply profiles, both reservation boundaries and both live and restored runs. Include both sites withdrawn, stale and duplicate input, delayed unload, stable termination, unchanged custody totals, no duplicate receipt and no resurrection. Re-run B1 through B4, compare all five histories, verify the 169 restart pairs and rerun the cancellation sweep. Preserve historical evidence. Record exact pins and report first divergence. No B5, game integration, merge or sibling edits. Stop for review.
```

### Temple and power decisions

R4 and G agree on the separate 7.6 × 4.8 m roof, an open aisle and six example positions. Keep site 65 and object 104 accessible. V5's spare **three timber and two work** are for a small shrine. R4's **12 timber and eight work** describe a different hall. The B4 exercise begins with six pieces and no temple. Do not pool these economies or infer that a shrine automatically becomes a hall.

At 360 points per reserve unit and 720 per Rain, independent one-hour calculations for a saving player starting empty produced the following upper funding counts with valid targets and continuous support. These are model results, not actual useful rainstorms.

| Sustained active contributors | First affordable Rain at 1× | Funded Rains in 3,600 ticks |
|---|---:|---:|
| 0 | 180 seconds | 20 |
| 1 | 120 seconds | 30 |
| 2 | 90 seconds | 40 |
| 3 or 4, cap three | 72 seconds | 50 |

An alternating Rain/Sign spender with zero support can buy 40 Signs and no Rain. Show the tradeoff before spending. Sign must never manufacture eligible worship. The R5 report already identifies duplicate-episode and rotating-power problems in earlier pricing examples. Keep gratitude narrative only and require a separately chosen, verified voluntary action before considering paid worship. Compare Mixed with Flat in isolation before choosing a rule.

## Decisions and limitations

- **Review now** — G5 revision, V5, R5 and the full B4 evidence. Hold B5 implementation until the cancellation issue is confirmed or cleared. Keep drafts #17 and #18 unmerged.
- **Safe parallel work** — M1 can use a labeled, isolated transfer fixture. No direct integration. For a future B5 trial, obtain an explicit independent stock source and safe delivery path. Before an integrated home, resolve claim expiration, site coordinates, partial work, and fresh-process persistence.
- **Gates** — prototype logic has a B4 hold. Compatibility and endurance have scoped evidence only. Meaning and experience require owner play. Scope appears confined subject to full Git verification. Explainability has strong receipts, with real supplier authority still pending. No production acceptance or phase advancement.
- **Not independently qualified here** — complete 4.7.2 matrix, fresh rendering, every archived checksum, application lifecycle, native Windows, mobile, owner play and cross-branch runtime integration. The exact engine and full checkout requirements belong to the independent audit.
