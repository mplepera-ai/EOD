# Review notes and temporary drivers

## First unexpected results

[Development log](development.txt) keeps the initial GDScript failures and the failed geometry check. On the first test load Godot could not infer the types of `land` and `altered`. A later pass that added the mesh check repeated that parse error. The first scene load also failed to infer `z` in the hall mesh. Explicit dictionary and float types resolved these. The log excerpts the leading errors from that scene load.

The first geometry check found **18 parts outside the intended envelope**. The first member extended to −4.5 m from the center. After trimming and reorienting the offending pieces, the same limits passed across the nine levels. The intermediate run had 8,470 checks. The [final run](test-temple.txt) includes the playback tests. No divergence remained between the two final histories or against any archived B1–B4a control. The two full benchmark logs retain the existing P1A3 failure.

Early review frames had overlapping counters, a cropped cottage and controls reachable through inspection. The final camera includes the cottage and work stand, the strip fits both test sizes and opening the inspection card isolates its controls. Check the [small frame](small-open.png), [home](home.png) and [cutaway](history.png). A finished roof can obscure the worker behind it. The cutaway lets the reader check the stock and path. This is a fixed camera, scripted movement and a geometric test of access. No visitor AI or human comprehension test ran.

The [inspection log](inspection.txt) starts at the engine banner for each size. The [capture log](capture.txt) omits the temporary directory. The display utility warned that it could not enumerate network interfaces. Godot also warned that the 48 kHz mix rate does not divide evenly by 14 fps. The video has no audio stream. The recorded frames, decode and exit checks are separate from timing or physical device testing.

Run the following temporary drivers with the [reproduction commands](reproduce.md). They live outside the game. They rely on debug assertions.

## B4a control

This separate local probe ran against the untouched handoff before editing and then against B5. It visits 502 before 501 at every boundary, follows each accepted cancellation live and restored, checks the original six identities, and counts 68 alternatives excluding the normal scripted choice. The diverted move and on-load refusal are a separate control. See [results](control.txt) and the [full withdrawal matrix](../B4a/combined.txt). This does not record an external reviewer verdict.

```gdscript
extends SceneTree
const Crew = preload("res://prototypes/eod_build/building_workers.gd")
const Run = Crew.Run
var src := Run.Source.new()
var branches := 0

func _check_end(a: Run, example: String) -> void:
	var b := Crew.start(src, example)
	assert(b.restore(a.snapshot(), a.fingerprint()))
	for i in 301:
		var cmd := Crew.order(a.view(), example)
		assert(cmd == Crew.order(b.view(), example))
		if cmd.is_empty(): break
		assert(i < 300 and a.step(cmd).ok and b.step(cmd).ok)
		var s := a.view()
		var ids: Array = s.cargo + s.incoming + s.yard + s.stored + s.lost
		for p in s.projects.values(): ids += p.stock + p.used
		ids.sort()
		assert(ids == src.after.delivered)
	assert(a.history() == b.history() and a.fingerprint() == b.fingerprint())
	assert(a.history().events.size() == a.view().tick)
	assert(a.view().paused or (a.view().job.is_empty() and a.view().incoming.is_empty() and not Crew.Tasks.choice(a.view())))

func _initialize() -> void:
	assert(OS.is_debug_build())
	for example in Crew.SCENARIOS:
		var a := Crew.start(src, example)
		while true:
			var s := a.view()
			var normal := Crew.order(s, example)
			for site in [502,501]:
				var b := Crew.start(src, example)
				assert(b.restore(a.snapshot(), a.fingerprint()))
				var c := Run.command(s, "cancel", site)
				if b.step(c).ok:
					assert(b.step(c).replay)
					assert(b.step(Run.command(b.view(), "reserve", site)).reason == "existing_site")
					if c != normal: branches += 1
					_check_end(b, example)
					if example in ["six","late"] and s.tick in ([1,2] if site == 501 else [3,4]):
						assert(b.view().cards[1003-site].units > 0 and b.view().cards[site].used.is_empty())
						print(example, " withdrew=",site," at=",s.tick," other=",b.view().cards[1003-site].stage," yard=",b.view().yard.size())
				else: assert(a.fingerprint() == b.fingerprint())
			if normal.is_empty(): break
			assert(a.step(normal).ok)
	assert(branches == 68)
	var c := Crew.start(src, "cancel")
	for i in 17:
		var cmd := Run.command(c.view(), "move", 501) if i == 11 else Crew.order(c.view(), "cancel")
		assert(c.step(cmd).ok)
	assert(c.view().cargo.size() == 2 and c.step(Run.command(c.view(), "cancel", 501)).reason == "finish_carry")
	assert(Crew.order(c.view(), "cancel").kind == "deliver")
	_check_end(c, "cancel")
	assert(c.view().balance.shelter == 1 and c.view().tick == 28)
	print("PASS prior control branches=",branches," script end=",c.fingerprint())
	quit()
```

## Scene inspection

The driver advances the actual scene at order boundaries. It sends clicks through the viewport to the visible targets at two sizes, checks that pause and inspection hold the simulation, exercises replay and all case buttons, and captures sixteen frames per size. The movie uses ordinary, uninterrupted scene playback without this driver.

```gdscript
extends SceneTree
var show: Node
var folder: String

func _initialize() -> void:
	folder = OS.get_cmdline_user_args()[0]
	call_deferred("_play")

func _frame(name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image.save_png(folder.path_join(name+".png")) == OK)
	print(name, " ",image.get_size()," tick=",show.state.tick," profile=",show.profile," digest=",show.run.fingerprint())

func _click(action: String) -> void:
	var center: Vector2 = show.strip.targets[action].get_center()
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.position = center
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event,true)

func _advance(tick := 150) -> void:
	for i in 150:
		if show.order.is_empty() or show.state.tick >= tick: break
		show._process(show._duration()-show.elapsed+0.000001)

func _play() -> void:
	var scene := preload("res://prototypes/eod_build/worksite.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	show = scene.get_node("Temple")
	show.set_process(false)
	_advance(5)
	await _frame("claim")
	_click("pause")
	var first: String = show.run.fingerprint()
	show._process(20)
	assert(show.paused and show.run.fingerprint() == first)
	_click("pause")
	_advance(9)
	await _frame("carry")
	_advance(40)
	await _frame("frame")
	_advance()
	assert(show.state.balance.gathering == 6)
	await _frame("open")
	var digest: String = show.run.fingerprint()
	_click("cairn")
	await _frame("history")
	assert(show.inspect)
	_click("close")
	await RenderingServer.frame_post_draw
	for i in 8:
		_click("inspect")
		await RenderingServer.frame_post_draw
		assert(show.inspect)
		show._process(20.0)
		_click("close")
		await RenderingServer.frame_post_draw
	assert(show.run.fingerprint() == digest)
	_click("reset")
	assert(show.state.tick == 0)
	_click("skeptical")
	_advance()
	assert(show.profile == "skeptical" and show.state.projects.is_empty())
	await _frame("skeptical")
	_click("home")
	_advance(2)
	await _frame("food")
	_advance()
	assert(show.state.balance.shelter == 1)
	await _frame("home")
	for profile: String in ["divided","shortage","declined","blocked","interrupted","withdrawn","inspection","quiet"]:
		_click("menu")
		await RenderingServer.frame_post_draw
		assert(show.menu)
		_click(profile)
		assert(show.profile == profile and not show.menu)
		_advance()
		await _frame(profile)
	print("VIEWPORT_OK")
	quit()
```

## Ledger controls

The [audit](audit.py) reads only the archived public events, JSON lines and report. Run the [five negative cases](reject.txt) on temporary copies from the repository root. Each mutation must trip an assertion. The clean inputs must first pass the positive audit in the reproduction guide.

```bash
python3 - notes/parallel/building/B5 <<'PY'
import json, shutil, subprocess, sys, tempfile
from pathlib import Path

ev = Path(sys.argv[1])
with tempfile.TemporaryDirectory() as tmp:
    trial = Path(tmp)
    for file in [*ev.glob('*.jsonl'),ev/'restart.json']:
        shutil.copy(file,trial)
    for step, field, value in [(6,'logs',['store-01','store-01']),
                               (13,'decision',0), (14,'event_id',13),
                               (14,'delivery_receipts',[]), (81,'exits_checked',1)]:
        rows = [json.loads(r) for r in (ev/'hall.jsonl').read_text().splitlines()]
        event = rows[step-1]
        target = event if field == 'event_id' else event['facts']
        assert target[field] != value
        target[field] = value
        (trial/'hall.jsonl').write_text(''.join(json.dumps(r)+'\n' for r in rows))
        result = subprocess.run([sys.executable,ev/'audit.py',trial],capture_output=True,text=True)
        assert result.returncode == 1 and 'AssertionError' in result.stderr, result.stderr
        print('REJECT hall receipt',step,field,'=',value)
PY
```

## Keyboard and touch

These input events run in the 640×360 viewport. The [results](inspection.txt) cover number keys, pause, inspection, the case menu, replay, simulated touch in all eleven stories and the cairn overlay. Each selected case must start and end at the corresponding [recorded fingerprints](restart.json). Physical device behavior is untested.

```gdscript
extends SceneTree
var show: Node
var report: Dictionary

func _initialize() -> void:
	assert(OS.is_debug_build())
	report = JSON.parse_string(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0])).runs
	call_deferred("_test")

func _key(code: int) -> void:
	for pressed in [true,false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.pressed = pressed
		root.push_input(e,true)

func _tap(name: String) -> void:
	var rect: Rect2 = show.strip.targets[name]
	assert(root.get_visible_rect().encloses(rect))
	for pressed in [true,false]:
		var e := InputEventScreenTouch.new()
		e.pressed = pressed
		e.position = rect.get_center()
		root.push_input(e,true)

func _match(example: String) -> void:
	assert(show.profile == example and not show.menu and not show.inspect)
	assert(show.run.fingerprint() == report[example].fingerprints[0])
	show._process(60)
	assert(show.run.fingerprint() == report[example].fingerprints.back())
	assert(show.order.is_empty())

func _test() -> void:
	var scene := preload("res://prototypes/eod_build/worksite.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	show = scene.get_node("Temple")
	show.set_process(false)
	var cases := ["hall","skeptical","home","divided","shortage","declined","blocked","interrupted","withdrawn","inspection","quiet"]
	for i in 9:
		_key(KEY_1 + i)
		_match(cases[i])
	_key(KEY_1)
	show._process(5)
	var fingerprint: String = show.run.fingerprint()
	for code in [KEY_SPACE,KEY_I,KEY_M]:
		_key(code)
		show._process(55)
		assert(show.run.fingerprint() == fingerprint)
		_key(KEY_SPACE if code == KEY_SPACE else KEY_ESCAPE)
		assert(not show.paused and not show.inspect and not show.menu)
	_key(KEY_R)
	assert(show.state.tick == 0)
	print("KEYS_OK 1-9 Space I M Escape R")
	for i in cases.size():
		await RenderingServer.frame_post_draw
		if i >= 3:
			_tap("menu")
			await RenderingServer.frame_post_draw
			assert(show.menu)
		_tap(cases[i])
		_match(cases[i])
	await RenderingServer.frame_post_draw
	_tap("cairn")
	await RenderingServer.frame_post_draw
	assert(show.inspect and show.strip.targets.keys() == ["close"])
	_tap("close")
	assert(not show.inspect)
	print("TOUCH_OK ",root.get_visible_rect().size," 11 stories, cairn, close, matches restart.json")
	quit()
```
