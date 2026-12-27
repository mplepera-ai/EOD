# Echoes of Divinity · PRs #1–9 · Preliminary software review

**Recommendation — hold the nine drafts.** These findings are independent of deferring phones. Do not merge the A6 branch chain to obtain the gameplay features. The latest gameplay candidate descends from main through preview/first-miracle. An approved stack would still need an explicit integration path to main.

Read [the audit assignment](EOD_Claude_Audit_PRs_1-9.md) for the frozen review set. This is a preliminary review of ancestry, selected source paths and reproduced tests. It is not the requested independent Claude verdict. No game, PR or device changes were made.

## Evidence limits

The available executable was Godot 4.8.stable.official.6b1d9928d. Repeat on 4.7.2.stable.official.ed1daf0bf. The local gameplay copy was reconstructed from the preview and GitHub objects. 145 checked paths matched the #9 Git blob IDs, including the scripts, scenes and fixtures under test. This was not a fresh release export. The local #1 and #2 candidates matched all 89 and 96 entries of their respective source manifests. No device, full historical rerun, independent visual playthrough or platform build is claimed.

The eleven targeted #9 suites finished with exit zero, explicit zero failures and no logged script or engine errors. Totals were 26 preview, 115 rain, 32 decisions, 372 powers, 9 input, 149 witness, 91 story, 157 settlement, 160 drought, 134 boundary and 122 sacred focus checks. **1,367 checks passed.** The [referenced CI run](https://github.com/mplepera-ai/EOD/actions/runs/52160439269) lists four successful jobs. The comparison from the reported tested commit to #9 contains review evidence and removal of a temporary workflow only. Reproduce independently.

## Reproduction method

Use a disposable copy at the indicated SHA, an isolated writable user-data directory and a fresh process for each probe. Copy each fenced GDScript block to a file **outside** the project. Run `godot --headless --path game --script /absolute/path/to/probe.gd` from the repository root. Use the normal editor/debug executable for these probes because some rely on debug assertions. Enforce an external timeout, capture stdout and stderr and inspect the printed results. The scripts report observations. A zero exit alone is not proof. Never point them at player data.

## A · Release initialization · high priority

On #9 see [starting_island.gd lines 9–38](https://github.com/mplepera-ai/EOD/blob/71b7832bd48e8c072a1bbeeb8b7012a705fe6078/game/app/gameplay/starting_island.gd#L9-L38). Registration of the island, presences, stones and additional sites happens inside assert expressions. The [GDScript reference](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_basics.html#assert-keyword) explains that release exports skip their evaluation. Main already uses this pattern. PRs #7–9 extend it to new sites. Separately inspect the standalone fallback in game/preview/fields.gd at line 23.

On a second disposable copy only, replace the assert calls in StartingIsland.create with pass, preserving enclosing loops and conditional clauses. Remove the continuation of the multiline assertion at lines 30–31. Leave ordinary calls intact. Run this probe on both copies. This isolates the effect of skipped expressions. It does not reproduce all release-build behavior.

#### init_check.gd

```gdscript
extends SceneTree
const Island = preload("res://app/gameplay/starting_island.gd")
func _initialize() -> void:
	var s := Island.create(true,true,true,true,true)
	var data: Dictionary=s.snapshot().world.spatial
	print("island=",data.island!=null," sites=",data.sites.size()," presences=",data.presences.size()," objects=",data.objects.size()," awaken=",s.awaken("focus"))
	quit()
```

Observed on the unmodified candidate — island present, 18 sites, 43 presences, 3 objects, awakening succeeds. On the assertion-suppressed copy — no island, zero sites, presences and objects, awakening fails. Move all required calls outside assertions and handle failed registration explicitly. Require an export-safe startup check.

## B · Continuous save growth · high priority

The focus route uses seed 910003, rain at tick 20 and then no commands. The script advances in batches through 1,800 simulation ticks, not 30 minutes of real-time device play. It produced 5,741 ledger events and a **7,678,250-byte successful save**, above Document 70’s 5 MB hard limit. The generic [save service](https://github.com/mplepera-ai/EOD/blob/71b7832bd48e8c072a1bbeeb8b7012a705fe6078/game/persistence/save_service.gd#L106-L139) permits 10,000,000 bytes. That generic ceiling predates the continuous profile. The raw column below is JSON.stringify of the snapshot, distinct from the saved envelope. Determine the first failing checkpoint on the pinned engine and compare silence, #8 and #9. Preserve history and compatibility. Do not solve this by raising the limit or simply refusing valid saves.

#### save_probe.gd

```gdscript
extends "res://tests/witness_restart.gd"
func _initialize() -> void:
	var s := Island.create(true,true,true,true,true)
	var disk := Saves.new()
	assert(s.awaken("focus"))
	assert(s.advance_time(20))
	assert(s.cast_power(s.preview_power("rain",0)).ok)
	for t in [56,108,300,600,1080,1800]:
		var ok: bool = s.advance_time(t - s.snapshot().world.tick)
		if not ok:
			print("advance rejected ",t)
			quit(1)
			return
		var snap: Dictionary=s.snapshot()
		var bytes=JSON.stringify(snap).to_utf8_buffer().size()
		print("tick ",t," events ",snap.ledger.events.size()," raw ",bytes," focus ",snap.world.spell.sacred.object)
		if t<=108 or bytes>5000000:
			print("save ", disk.save_snapshot("testprobe", snap))
	print("done")
	quit()
```

```text
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org

tick 56 events 486 raw 574316 focus 105
save { "ok": true, "path": "user://profiles/test/testprobe.json", "bytes": 750035 }
tick 108 events 765 raw 851600 focus 105
save { "ok": true, "path": "user://profiles/test/testprobe.json", "bytes": 1103783 }
tick 300 events 1411 raw 1495108 focus 105
tick 600 events 2354 raw 2406183 focus 105
tick 1080 events 3718 raw 3815966 focus 105
tick 1800 events 5741 raw 5927297 focus 105
save { "ok": true, "path": "user://profiles/test/testprobe.json", "bytes": 7678250 }
done
```

## C · Identity allocation · internal API integrity

[WorldSession.allocate_entity](https://github.com/mplepera-ai/EOD/blob/71b7832bd48e8c072a1bbeeb8b7012a705fe6078/game/app/bootstrap/world_session.gd#L75-L76) returns a fresh identity even when the profile’s validator requires an exact allocator position. Compare spell_validation.gd line 26 and witness_validation.gd line 45. A previously valid session then fails save, advance and restore. This is an API-level reproduction. No ordinary player gesture has been shown to trigger it. Check all callers and distinguish unsupported usage from permitted production behavior. Reject invalid allocation without mutation or support it consistently while preserving ordinary sessions.

#### boundary.gd

```gdscript
extends "res://tests/witness_restart.gd"
func _initialize() -> void:
	for profile in ["rain","powers","witnesses","stories","settlement","drought","focus"]:
		var s := Island.create(profile!="rain",profile in ["stories","settlement","drought","focus"],profile in ["settlement","drought","focus"],profile in ["drought","focus"],profile=="focus")
		if not s.awaken(profile):
			print("unknown ",profile)
			continue
		var before: Dictionary = s.snapshot()
		var disk := Saves.new()
		var good: bool = disk.save_snapshot("good"+profile,before).ok
		var id: int=s.allocate_entity()
		var data: Dictionary =s.snapshot()
		print(profile," before=",good," allocated=",id," next=",data.world.entity_next, " save=",disk.save_snapshot("after"+profile,data), " advance=",s.advance_time(1)," restore=",s.restore_candidate(data))
	quit()
```

```text
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org

rain before=true allocated=56 next=57 save={ "ok": false, "error": "Invalid slot or snapshot" } advance=false restore=false
powers before=true allocated=56 next=57 save={ "ok": false, "error": "Invalid slot or snapshot" } advance=false restore=false
witnesses before=true allocated=57 next=58 save={ "ok": false, "error": "Invalid slot or snapshot" } advance=false restore=false
stories before=true allocated=57 next=58 save={ "ok": false, "error": "Invalid slot or snapshot" } advance=false restore=false
settlement before=true allocated=65 next=66 save={ "ok": false, "error": "Invalid slot or snapshot" } advance=false restore=false
drought before=true allocated=70 next=71 save={ "ok": false, "error": "Invalid slot or snapshot" } advance=false restore=false
focus before=true allocated=70 next=71 save={ "ok": false, "error": "Invalid slot or snapshot" } advance=false restore=false
```

## D · Mobile validation · separate from gameplay

On #1 the repository's docs/pass-a6/numeric_types.gd reported 2 of 10 failures, both for latest cause at tick 192 and atomic rejection. The A6.1 correction copy passed all ten. On #2 use the following diagnostic against the A6.2 tests. Deliberately substituting stale or empty intent for actor 6 passed validation and committed despite decision 87 selecting eat. By tick 156 the next ID was 128 instead of 127. This is an injected inconsistent transaction. The gameplay branch’s decision regression passed. Do not infer that its patch is present on #2.

#### mobile_intent.gd

```gdscript
extends "res://tests/phase1a42a_passa62.gd"
func run() -> void:
	for attack in ["control","stale","null"]:
		var s := session_at(132)
		assert(s.set_action_context(6,FOOD))
		var t:= stage(s,1)
		var v=t.world.humans._maintenance_villager(6)
		var prior=s._world.humans._maintenance_villager(6)
		var e=t.ledger._tail[1]
		print(attack," actor=",e.actors," choice=", e.facts.selected_action," decision id=",e.event_id)
		if attack=="stale": v.current_intent=prior.current_intent
		if attack=="null": v.current_intent=null
		print("valid=",valid(s,t)," commit=",s._commit_tick(s._world,t.world,t.ledger))
		print("intent=",s.read_human("villagers",6).current_intent," full=",Validation.valid_snapshot(s.snapshot()))
		assert(s.advance_time(12))
		print("next_id=",s._ledger.next_id(), " digest=",digest(s.snapshot()))
	quit()
```

```text
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org

control actor=[6] choice=eat decision id=87
valid=true commit=true
intent={ "action_key": "eat", "target_id": 0, "decision_event_id": 87, "start_tick": 144, "planned_end_tick": 156, "status": "active" } full=true
next_id=127 digest=c9a255deaae586e628b8681d7d7cef91daff2de36875ee8c6a238dbabd07ee42
stale actor=[6] choice=eat decision id=87
valid=true commit=true
intent={ "action_key": "idle", "target_id": 0, "decision_event_id": 46, "start_tick": 12, "planned_end_tick": 24, "status": "active" } full=true
next_id=128 digest=26f1b87fee1e19c6f982500bfebf12b63dad177c403d2bdd5fbc48ff7c35c4bf
null actor=[6] choice=eat decision id=87
valid=true commit=true
intent=<null> full=true
next_id=128 digest=1e43b90758e2ed941abd0661f844efcfd118931bdffed153d9a4874cebce8f03
```

## Review boundaries

Independently derive tests before using these examples. Preserve the original evidence, record counterexamples and correct any conclusion the pinned runtime disproves. Keep device work and optimization deferred.
